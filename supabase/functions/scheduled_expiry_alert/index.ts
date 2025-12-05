import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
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

    // Get expiring chemicals (next 30 days)
    const { data: expiringChemicals } = await supabaseClient.rpc(
      "get_expiring_chemicals",
      { p_days_ahead: 30 }
    );

    if (!expiringChemicals || expiringChemicals.length === 0) {
      return new Response(
        JSON.stringify({ success: true, message: "No expiring chemicals" }),
        { headers: { "Content-Type": "application/json" } }
      );
    }

    // Group by department
    const byDepartment = new Map();
    for (const chemical of expiringChemicals) {
      const deptId = chemical.department_id;
      if (!byDepartment.has(deptId)) {
        byDepartment.set(deptId, []);
      }
      byDepartment.get(deptId).push(chemical);
    }

    // Create notifications for each department's staff
    for (const [deptId, chemicals] of byDepartment.entries()) {
      const { data: staffUsers } = await supabaseClient
        .from("user_profiles")
        .select("id")
        .eq("department_id", deptId)
        .in("role", ["Admin", "Staff"]);

      if (staffUsers && staffUsers.length > 0) {
        const notifications = staffUsers.map((staff) => ({
          user_id: staff.id,
          title: "Chemical Expiry Alert",
          message: `${chemicals.length} chemical(s) expiring soon in your department`,
          type: "Warning",
          category: "Expiry",
          related_entity_type: "Chemical",
        }));

        await supabaseClient.from("notifications").insert(notifications);
      }
    }

    return new Response(
      JSON.stringify({
        success: true,
        expiring_count: expiringChemicals.length,
        notifications_sent: true,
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

