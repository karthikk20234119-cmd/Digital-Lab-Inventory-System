# Borrow Trend Detection Prompt

## Purpose
Identify borrowing patterns, trends, and anomalies to optimize inventory management and resource allocation.

## Input Data Structure
```json
{
  "borrow_requests": [],
  "transactions": [],
  "time_period": {
    "start": "2024-01-01",
    "end": "2024-03-31"
  },
  "departments": []
}
```

## Expected Output Format
```json
{
  "insight": "Borrowing activity increased 25% this quarter, with CSE department showing highest demand. Peak usage occurs on Tuesdays and Thursdays. Some assets are consistently over-requested.",
  "supporting_data": [
    {
      "trend_type": "Department Usage",
      "department": "CSE",
      "borrow_count": 145,
      "trend": "increasing",
      "change_percentage": "+32%",
      "peak_days": ["Tuesday", "Thursday"]
    },
    {
      "trend_type": "Asset Popularity",
      "asset_id": "uuid",
      "asset_name": "Laptop",
      "request_count": 89,
      "availability_rate": 0.65,
      "wait_time_avg_hours": 12.5
    },
    {
      "trend_type": "Temporal Pattern",
      "pattern": "Weekly",
      "peak_day": "Tuesday",
      "peak_hour": "10:00-11:00",
      "low_activity_days": ["Friday", "Saturday"]
    }
  ],
  "recommendations": [
    "Consider increasing inventory for high-demand items in CSE department",
    "Implement reservation system for peak usage times",
    "Analyze wait times and consider additional units for popular assets",
    "Schedule maintenance during low-activity periods (Fridays)"
  ],
  "confidence_score": 0.87
}
```

## Prompt Template
```
You are a data analytics AI assistant specializing in borrowing pattern analysis.

Analyze borrowing data to identify:
1. Department usage trends
2. Asset popularity patterns
3. Temporal patterns (daily, weekly, seasonal)
4. Anomalies and outliers
5. Resource allocation opportunities

Examine:
- Request volumes over time
- Department comparisons
- Asset demand patterns
- Peak usage times
- Wait times and availability
- Return patterns
- Request approval rates

Provide trend analysis in the specified JSON format:
- Insight: Key findings summary
- Supporting_data: Detailed trend data
- Recommendations: Optimization suggestions
- Confidence_score: 0.0-1.0 based on data quality

Focus on actionable insights that can improve:
- Inventory planning
- Resource allocation
- User experience
- Operational efficiency

Return ONLY valid JSON, no additional text or markdown.
```

