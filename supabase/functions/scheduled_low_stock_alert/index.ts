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

    // Get low stock items
    const { data: lowStockItems } = await supabaseClient.rpc("get_low_stock_items");

    if (!lowStockItems || lowStockItems.length === 0) {
      return new Response(
        JSON.stringify({ success: true, message: "No low stock items" }),
        { headers: { "Content-Type": "application/json" } }
      );
    }

    // Group by department
    const byDepartment = new Map();
    for (const item of lowStockItems) {
      const deptId = item.department_id;
      if (!byDepartment.has(deptId)) {
        byDepartment.set(deptId, []);
      }
      byDepartment.get(deptId).push(item);
    }

    // Create notifications for each department's staff
    for (const [deptId, items] of byDepartment.entries()) {
      const { data: staffUsers } = await supabaseClient
        .from("user_profiles")
        .select("id")
        .eq("department_id", deptId)
        .in("role", ["Admin", "Staff"]);

      if (staffUsers && staffUsers.length > 0) {
        const notifications = staffUsers.map((staff) => ({
          user_id: staff.id,
          title: "Low Stock Alert",
          message: `${items.length} item(s) below minimum stock level in your department`,
          type: "Warning",
          category: "LowStock",
          related_entity_type: "Asset",
        }));

        await supabaseClient.from("notifications").insert(notifications);
      }
    }

    return new Response(
      JSON.stringify({
        success: true,
        low_stock_count: lowStockItems.length,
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

