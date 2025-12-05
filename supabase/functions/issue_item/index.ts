import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const { borrow_request_id, qr_data, qr_signature } = await req.json();
    const authHeader = req.headers.get("Authorization");

    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: "Authorization header required" }),
        { status: 401, headers: { "Content-Type": "application/json" } }
      );
    }

    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      {
        global: {
          headers: { Authorization: authHeader },
        },
      }
    );

    // Get current user
    const {
      data: { user },
    } = await supabaseClient.auth.getUser();

    if (!user) {
      return new Response(
        JSON.stringify({ error: "Unauthorized" }),
        { status: 401, headers: { "Content-Type": "application/json" } }
      );
    }

    // Get borrow request
    const { data: borrowRequest, error: requestError } = await supabaseClient
      .from("borrow_requests")
      .select("*, assets(*)")
      .eq("id", borrow_request_id)
      .single();

    if (requestError || !borrowRequest) {
      return new Response(
        JSON.stringify({ error: "Borrow request not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } }
      );
    }

    if (borrowRequest.status !== "Approved") {
      return new Response(
        JSON.stringify({ error: "Borrow request is not approved" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Validate QR code if provided
    if (qr_data && qr_signature) {
      const { data: qrValidation } = await supabaseClient.functions.invoke(
        "validate_qr",
        {
          body: { qr_data, signature: qr_signature },
        }
      );

      if (!qrValidation?.valid) {
        return new Response(
          JSON.stringify({ error: "Invalid QR code" }),
          { status: 400, headers: { "Content-Type": "application/json" } }
        );
      }
    }

    // Create transaction
    const { data: transaction, error: transactionError } = await supabaseClient
      .from("transactions")
      .insert({
        asset_id: borrowRequest.asset_id,
        borrow_request_id: borrow_request_id,
        issued_to: borrowRequest.requested_by,
        issued_by: user.id,
        transaction_type: "Issue",
        expected_return_date: borrowRequest.expected_return_date,
        qr_code_used: qr_data || null,
      })
      .select()
      .single();

    if (transactionError) {
      return new Response(
        JSON.stringify({ error: "Failed to create transaction" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    // Update asset status
    await supabaseClient
      .from("assets")
      .update({ status: "Issued" })
      .eq("id", borrowRequest.asset_id);

    // Update borrow request status
    await supabaseClient
      .from("borrow_requests")
      .update({ status: "Issued" })
      .eq("id", borrow_request_id);

    // Create notification
    await supabaseClient.from("notifications").insert({
      user_id: borrowRequest.requested_by,
      title: "Item Issued",
      message: `Your requested item has been issued successfully`,
      type: "Success",
      category: "Borrow",
      related_entity_type: "Transaction",
      related_entity_id: transaction.id,
    });

    return new Response(
      JSON.stringify({ success: true, transaction }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

