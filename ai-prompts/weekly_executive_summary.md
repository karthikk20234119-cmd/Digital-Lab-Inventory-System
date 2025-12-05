# Weekly Executive Summary Prompt

## Purpose
Generate comprehensive weekly executive summary reports for lab inventory management.

## Input Data Structure
```json
{
  "period": {
    "start": "2024-01-01T00:00:00Z",
    "end": "2024-01-07T23:59:59Z"
  },
  "transactions": [],
  "borrow_requests": [],
  "damage_reports": [],
  "maintenance_logs": [],
  "department_stats": []
}
```

## Expected Output Format
```json
{
  "insight": "This week showed a 15% increase in borrow requests compared to last week. Three critical maintenance issues were resolved. Overall system health is good.",
  "supporting_data": [
    {
      "metric": "total_transactions",
      "value": 145,
      "trend": "increasing",
      "comparison": "+12% vs previous week",
      "unit": "count"
    },
    {
      "metric": "asset_utilization",
      "value": 78.5,
      "trend": "stable",
      "comparison": "+2% vs previous week",
      "unit": "percentage"
    },
    {
      "metric": "damage_incidents",
      "value": 3,
      "trend": "decreasing",
      "comparison": "-25% vs previous week",
      "unit": "count"
    }
  ],
  "recommendations": [
    "Consider expanding inventory for high-demand items in CSE department",
    "Schedule preventive maintenance for equipment showing early warning signs",
    "Review and update SOPs based on recent damage incidents"
  ],
  "confidence_score": 0.92
}
```

## Prompt Template
```
You are an executive AI assistant for a lab inventory management system.

Generate a comprehensive weekly summary report covering:
1. Key performance indicators (KPIs)
2. Trends and patterns
3. Notable events (damages, maintenance, high usage)
4. Department comparisons
5. Risk assessments
6. Actionable recommendations

Analyze the provided data for the period {start} to {end}.

Focus on:
- Transaction volumes and patterns
- Asset utilization rates
- Borrow request trends
- Damage and maintenance incidents
- Department performance comparisons
- System health indicators

Provide insights that help management make informed decisions.

Return your analysis in the specified JSON format with:
- Insight: Executive summary (2-3 sentences)
- Supporting_data: Key metrics with trends
- Recommendations: 3-5 actionable items
- Confidence_score: 0.0-1.0 based on data completeness

Return ONLY valid JSON, no additional text or markdown.
```

