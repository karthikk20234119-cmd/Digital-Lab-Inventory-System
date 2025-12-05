import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { createHmac } from "https://deno.land/std@0.168.0/crypto/mod.ts";

const QR_SECRET = Deno.env.get("QR_CODE_SECRET") || "";

interface QRData {
  asset_id: string;
  timestamp: number;
  department_id: string;
}

serve(async (req) => {
  try {
    const { asset_id } = await req.json();

    if (!asset_id) {
      return new Response(
        JSON.stringify({ error: "asset_id is required" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Get Supabase client
    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
        },
      }
    );

    // Get asset details
    const { data: asset, error: assetError } = await supabaseClient
      .from("assets")
      .select("id, department_id, name, asset_code")
      .eq("id", asset_id)
      .single();

    if (assetError || !asset) {
      return new Response(
        JSON.stringify({ error: "Asset not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } }
      );
    }

    // Create QR data
    const qrData: QRData = {
      asset_id: asset.id,
      timestamp: Date.now(),
      department_id: asset.department_id,
    };

    // Create HMAC-SHA256 signature
    const qrString = JSON.stringify(qrData);
    const signature = await createHmacSignature(qrString);

    // Update asset with QR data
    const { error: updateError } = await supabaseClient
      .from("assets")
      .update({
        qr_code_data: qrString,
        qr_code_signature: signature,
        qr_generated_at: new Date().toISOString(),
      })
      .eq("id", asset_id);

    if (updateError) {
      return new Response(
        JSON.stringify({ error: "Failed to update asset" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    return new Response(
      JSON.stringify({
        qr_data: qrString,
        signature: signature,
        asset_code: asset.asset_code,
        asset_name: asset.name,
      }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

async function createHmacSignature(data: string): Promise<string> {
  const encoder = new TextEncoder();
  const key = encoder.encode(QR_SECRET);
  const message = encoder.encode(data);

  const hashBuffer = await crypto.subtle.importKey(
    "raw",
    key,
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signature = await crypto.subtle.sign("HMAC", hashBuffer, message);
  return Array.from(new Uint8Array(signature))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

