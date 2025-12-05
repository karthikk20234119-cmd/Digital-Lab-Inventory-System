import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const GOOGLE_AI_API_KEY = Deno.env.get("GOOGLE_AI_API_KEY") || "";

serve(async (req) => {
  try {
    const { start_date, end_date } = await req.json();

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

    const start = start_date || new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString();
    const end = end_date || new Date().toISOString();

    // Gather data for summary
    const [
      { data: transactions },
      { data: borrowRequests },
      { data: damageReports },
      { data: maintenanceLogs },
      { data: departmentStats },
    ] = await Promise.all([
      supabaseClient
        .from("transactions")
        .select("*")
        .gte("created_at", start)
        .lte("created_at", end),
      supabaseClient
        .from("borrow_requests")
        .select("*")
        .gte("created_at", start)
        .lte("created_at", end),
      supabaseClient
        .from("damage_reports")
        .select("*")
        .gte("created_at", start)
        .lte("created_at", end),
      supabaseClient
        .from("maintenance_logs")
        .select("*")
        .gte("created_at", start)
        .lte("created_at", end),
      supabaseClient.rpc("get_department_usage_stats", {
        p_start_date: start.split("T")[0],
        p_end_date: end.split("T")[0],
      }),
    ]);

    // Create prompt
    const prompt = createSummaryPrompt({
      transactions: transactions || [],
      borrowRequests: borrowRequests || [],
      damageReports: damageReports || [],
      maintenanceLogs: maintenanceLogs || [],
      departmentStats: departmentStats || [],
      period: { start, end },
    });

    // Call Google AI Studio
    const aiResponse = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=${GOOGLE_AI_API_KEY}`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                {
                  text: prompt,
                },
              ],
            },
          ],
        }),
      }
    );

    const aiData = await aiResponse.json();

    // Parse AI response
    let summaryResult;
    try {
      const responseText = aiData.candidates[0].content.parts[0].text;
      summaryResult = JSON.parse(responseText);
    } catch (e) {
      summaryResult = {
        insight: "Unable to generate summary",
        supporting_data: [],
        recommendations: [],
        confidence_score: 0.0,
      };
    }

    return new Response(
      JSON.stringify({
        success: true,
        summary: summaryResult,
        period: { start, end },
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

function createSummaryPrompt(data: any): string {
  return `You are an executive AI assistant for a lab inventory system. Generate a weekly executive summary report.

Period: ${data.period.start} to ${data.period.end}

Key Metrics:
- Total Transactions: ${data.transactions.length}
- Borrow Requests: ${data.borrowRequests.length}
- Damage Reports: ${data.damageReports.length}
- Maintenance Logs: ${data.maintenanceLogs.length}

Department Statistics:
${JSON.stringify(data.departmentStats, null, 2)}

Provide your analysis in the following JSON format:
{
  "insight": "Executive summary of the week",
  "supporting_data": [
    {
      "metric": "metric_name",
      "value": 123,
      "trend": "increasing|decreasing|stable",
      "comparison": "vs previous period"
    }
  ],
  "recommendations": [
    "Action item 1",
    "Action item 2"
  ],
  "confidence_score": 0.90
}

Return ONLY valid JSON, no additional text.`;
}

