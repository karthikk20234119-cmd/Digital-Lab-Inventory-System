import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const { transaction_id, return_condition, return_notes, qr_data, qr_signature } =
      await req.json();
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

    // Get transaction
    const { data: transaction, error: transactionError } = await supabaseClient
      .from("transactions")
      .select("*, assets(*)")
      .eq("id", transaction_id)
      .single();

    if (transactionError || !transaction) {
      return new Response(
        JSON.stringify({ error: "Transaction not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } }
      );
    }

    if (transaction.transaction_type !== "Issue") {
      return new Response(
        JSON.stringify({ error: "Transaction is not an issue" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    if (transaction.actual_return_date) {
      return new Response(
        JSON.stringify({ error: "Item already returned" }),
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

    // Update transaction
    const { data: updatedTransaction, error: updateError } = await supabaseClient
      .from("transactions")
      .update({
        actual_return_date: new Date().toISOString(),
        return_condition: return_condition || "Good",
        return_notes: return_notes || null,
      })
      .eq("id", transaction_id)
      .select()
      .single();

    if (updateError) {
      return new Response(
        JSON.stringify({ error: "Failed to update transaction" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    // Update asset status
    await supabaseClient
      .from("assets")
      .update({ status: "Available" })
      .eq("id", transaction.asset_id);

    // Create notification
    await supabaseClient.from("notifications").insert({
      user_id: transaction.issued_to,
      title: "Item Returned",
      message: `Your item has been returned successfully`,
      type: "Success",
      category: "Borrow",
      related_entity_type: "Transaction",
      related_entity_id: transaction_id,
    });

    return new Response(
      JSON.stringify({ success: true, transaction: updatedTransaction }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

