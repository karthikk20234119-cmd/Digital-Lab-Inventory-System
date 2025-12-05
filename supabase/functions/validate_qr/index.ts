import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const QR_SECRET = Deno.env.get("QR_CODE_SECRET") || "";
const QR_EXPIRY_HOURS = 24;

serve(async (req) => {
  try {
    const { qr_data, signature } = await req.json();

    if (!qr_data || !signature) {
      return new Response(
        JSON.stringify({ error: "qr_data and signature are required" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Verify signature
    const isValid = await verifySignature(qr_data, signature);

    if (!isValid) {
      return new Response(
        JSON.stringify({
          valid: false,
          error: "Invalid QR code signature",
        }),
        { headers: { "Content-Type": "application/json" } }
      );
    }

    // Parse QR data
    const qrData = JSON.parse(qr_data);
    const timestamp = qrData.timestamp;
    const now = Date.now();
    const expiryTime = timestamp + QR_EXPIRY_HOURS * 60 * 60 * 1000;

    // Check expiry
    if (now > expiryTime) {
      return new Response(
        JSON.stringify({
          valid: false,
          error: "QR code has expired",
        }),
        { headers: { "Content-Type": "application/json" } }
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

    // Verify asset exists and is available
    const { data: asset, error: assetError } = await supabaseClient
      .from("assets")
      .select("*")
      .eq("id", qrData.asset_id)
      .single();

    if (assetError || !asset) {
      return new Response(
        JSON.stringify({
          valid: false,
          error: "Asset not found",
        }),
        { headers: { "Content-Type": "application/json" } }
      );
    }

    // Log QR scan
    await supabaseClient.from("qr_scans").insert({
      asset_id: qrData.asset_id,
      qr_data: qr_data,
      signature_valid: true,
      scan_type: "validation",
    });

    return new Response(
      JSON.stringify({
        valid: true,
        asset: asset,
      }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({
        valid: false,
        error: error.message,
      }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

async function verifySignature(data: string, signature: string): Promise<boolean> {
  try {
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

    const expectedSignature = await crypto.subtle.sign("HMAC", hashBuffer, message);
    const expectedHex = Array.from(new Uint8Array(expectedSignature))
      .map((b) => b.toString(16).padStart(2, "0"))
      .join("");

    return expectedHex === signature;
  } catch (error) {
    return false;
  }
}

