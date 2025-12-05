import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const {
      maintenance_log_id,
      status,
      completed_date,
      cost,
      parts_used,
      technician_notes,
    } = await req.json();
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

    // Get maintenance log
    const { data: maintenanceLog, error: logError } = await supabaseClient
      .from("maintenance_logs")
      .select("*, assets(*)")
      .eq("id", maintenance_log_id)
      .single();

    if (logError || !maintenanceLog) {
      return new Response(
        JSON.stringify({ error: "Maintenance log not found" }),
        { status: 404, headers: { "Content-Type": "application/json" } }
      );
    }

    // Update maintenance log
    const updateData: any = {
      status,
    };

    if (completed_date) {
      updateData.completed_date = completed_date;
    }
    if (cost !== undefined) {
      updateData.cost = cost;
    }
    if (parts_used) {
      updateData.parts_used = parts_used;
    }
    if (technician_notes) {
      updateData.technician_notes = technician_notes;
    }

    const { data: updatedLog, error: updateError } = await supabaseClient
      .from("maintenance_logs")
      .update(updateData)
      .eq("id", maintenance_log_id)
      .select()
      .single();

    if (updateError) {
      return new Response(
        JSON.stringify({ error: "Failed to update maintenance log" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    // Update asset status if completed
    if (status === "Completed") {
      await supabaseClient
        .from("assets")
        .update({ status: "Available" })
        .eq("id", maintenanceLog.asset_id);
    }

    return new Response(
      JSON.stringify({ success: true, maintenance_log: updatedLog }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});

