# Predictive Stock Reorder Prompt

## Purpose
Generate predictive stock reordering recommendations based on historical usage patterns and current stock levels.

## Input Data Structure
```json
{
  "low_stock_items": [
    {
      "asset_id": "uuid",
      "asset_name": "string",
      "current_stock": 5,
      "min_stock_level": 10,
      "department_id": "uuid",
      "department_name": "string"
    }
  ],
  "historical_transactions": [
    {
      "asset_id": "uuid",
      "quantity": 2,
      "created_at": "timestamp",
      "transaction_type": "Issue"
    }
  ],
  "time_period_days": 90
}
```

## Expected Output Format
```json
{
  "insight": "Based on historical data, 5 items require immediate reordering. Average consumption rate indicates these items will be depleted within 2-3 weeks.",
  "supporting_data": [
    {
      "asset_id": "uuid",
      "asset_name": "Item Name",
      "current_stock": 5,
      "predicted_demand": 20,
      "recommended_reorder_quantity": 25,
      "urgency": "High",
      "estimated_depletion_date": "2024-02-15",
      "consumption_rate_per_week": 2.5
    }
  ],
  "recommendations": [
    "Prioritize reordering of high-urgency items within 1 week",
    "Consider bulk ordering for items with consistent consumption patterns",
    "Review minimum stock levels for items that frequently go low"
  ],
  "confidence_score": 0.85
}
```

## Prompt Template
```
You are an inventory management AI assistant specializing in predictive stock reordering.

Analyze the following data:
- Low stock items (below minimum threshold)
- Historical transaction data (last 90 days)
- Consumption patterns and trends

Your task:
1. Calculate consumption rates for each low stock item
2. Predict future demand based on historical patterns
3. Recommend reorder quantities considering lead times
4. Assess urgency levels (High/Medium/Low)
5. Estimate depletion dates

Consider factors:
- Seasonal trends
- Department usage patterns
- Item criticality
- Supplier lead times (assume 1-2 weeks average)
- Storage capacity constraints

Provide your analysis in the specified JSON format with:
- Insight: Brief executive summary
- Supporting_data: Detailed analysis per item
- Recommendations: Actionable suggestions
- Confidence_score: 0.0-1.0 based on data quality and pattern clarity

Return ONLY valid JSON, no additional text or markdown.
```

