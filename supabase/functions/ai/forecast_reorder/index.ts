import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const GOOGLE_AI_API_KEY = Deno.env.get("GOOGLE_AI_API_KEY") || "";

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

    // Get historical usage data
    const { data: transactions } = await supabaseClient
      .from("transactions")
      .select("asset_id, quantity, created_at")
      .eq("transaction_type", "Issue")
      .gte("created_at", new Date(Date.now() - 90 * 24 * 60 * 60 * 1000).toISOString());

    // Prepare data for AI
    const prompt = createForecastPrompt(lowStockItems || [], transactions || []);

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

    // Parse AI response (should be JSON)
    let forecastResult;
    try {
      const responseText = aiData.candidates[0].content.parts[0].text;
      forecastResult = JSON.parse(responseText);
    } catch (e) {
      // Fallback if AI doesn't return JSON
      forecastResult = {
        insight: "Unable to generate forecast",
        supporting_data: [],
        recommendations: [],
        confidence_score: 0.0,
      };
    }

    return new Response(
      JSON.stringify({
        success: true,
        forecast: forecastResult,
        low_stock_items: lowStockItems,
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

function createForecastPrompt(lowStockItems: any[], transactions: any[]): string {
  return `You are an inventory management AI assistant. Analyze the following data and provide a predictive stock reorder forecast.

Low Stock Items:
${JSON.stringify(lowStockItems, null, 2)}

Historical Transaction Data (Last 90 days):
${JSON.stringify(transactions.slice(0, 100), null, 2)}

Provide your analysis in the following JSON format:
{
  "insight": "Brief summary of the forecast",
  "supporting_data": [
    {
      "asset_id": "uuid",
      "asset_name": "name",
      "current_stock": 5,
      "predicted_demand": 20,
      "recommended_reorder_quantity": 25,
      "urgency": "High|Medium|Low"
    }
  ],
  "recommendations": [
    "Recommendation 1",
    "Recommendation 2"
  ],
  "confidence_score": 0.85
}

Return ONLY valid JSON, no additional text.`;
}

