import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

serve(async (req) => {
  try {
    const {
      asset_id,
      transaction_id,
      damage_type,
      description,
      severity,
      photos_urls,
      estimated_repair_cost,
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

    // AI fraud detection (simplified - would call AI service)
    const aiFraudScore = await calculateFraudScore({
      description,
      severity,
      estimated_repair_cost,
    });

    // Create damage report
    const { data: damageReport, error: reportError } = await supabaseClient
      .from("damage_reports")
      .insert({
        asset_id,
        transaction_id: transaction_id || null,
        reported_by: user.id,
        damage_type,
        description,
        severity,
        photos_urls: photos_urls || [],
        estimated_repair_cost: estimated_repair_cost || null,
        ai_fraud_score: aiFraudScore.score,
        ai_fraud_reason: aiFraudScore.reason,
        status: "Reported",
      })
      .select()
      .single();

    if (reportError) {
      return new Response(
        JSON.stringify({ error: "Failed to create damage report" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    // Update asset status if severe
    if (severity === "Severe" || severity === "Critical") {
      await supabaseClient
        .from("assets")
        .update({ status: "Maintenance" })
        .eq("id", asset_id);
    }

    // Create notification for staff
    const { data: staffUsers } = await supabaseClient
      .from("user_profiles")
      .select("id")
      .in("role", ["Admin", "Staff"]);

    if (staffUsers) {
      const notifications = staffUsers.map((staff) => ({
        user_id: staff.id,
        title: "New Damage Report",
        message: `A ${severity.toLowerCase()} damage has been reported`,
        type: severity === "Critical" ? "Error" : "Warning",
        category: "Damage",
        related_entity_type: "DamageReport",
        related_entity_id: damageReport.id,
      }));

      await supabaseClient.from("notifications").insert(notifications);
    }

    return new Response(
      JSON.stringify({
        success: true,
        damage_report: damageReport,
        fraud_score: aiFraudScore,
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

async function calculateFraudScore(params: {
  description: string;
  severity: string;
  estimated_repair_cost?: number;
}): Promise<{ score: number; reason: string }> {
  // Simplified fraud detection
  // In production, this would call Google AI Studio
  let score = 0;
  const reasons: string[] = [];

  if (params.severity === "Minor" && (params.estimated_repair_cost || 0) > 1000) {
    score += 30;
    reasons.push("High cost for minor damage");
  }

  if (params.description.length < 20) {
    score += 20;
    reasons.push("Insufficient description");
  }

  return {
    score: Math.min(score, 100),
    reason: reasons.join("; ") || "Low risk",
  };
}

