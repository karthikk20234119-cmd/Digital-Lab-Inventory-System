# Hazard Forecast Based on Chemicals Prompt

## Purpose
Predict potential hazards and safety risks based on chemical inventory and usage patterns.

## Input Data Structure
```json
{
  "chemicals": [
    {
      "chemical_id": "uuid",
      "name": "Sodium Hydroxide",
      "hazard_classification": ["Corrosive", "Irritant"],
      "ghs_pictograms": ["GHS05"],
      "quantity": 5.0,
      "location": "Lab A",
      "storage_conditions": "Room temperature, dry"
    }
  ],
  "usage_history": [],
  "storage_locations": []
}
```

## Expected Output Format
```json
{
  "insight": "High risk detected: Multiple incompatible chemicals stored in proximity. Potential for dangerous reactions if containers are damaged.",
  "supporting_data": [
    {
      "hazard_type": "Chemical Incompatibility",
      "severity": "High",
      "chemicals_involved": ["Sodium Hydroxide", "Hydrochloric Acid"],
      "risk_description": "Strong acid-base reaction could cause violent exothermic reaction",
      "location": "Lab A, Shelf 3",
      "recommended_action": "Separate storage required immediately"
    },
    {
      "hazard_type": "Ventilation Insufficient",
      "severity": "Medium",
      "chemicals_involved": ["Acetone", "Methanol"],
      "risk_description": "Volatile organic compounds may exceed safe exposure limits",
      "location": "Lab B",
      "recommended_action": "Increase ventilation or reduce quantities"
    }
  ],
  "recommendations": [
    "Immediately relocate incompatible chemicals to separate storage areas",
    "Install additional ventilation in Lab B",
    "Review and update chemical storage SOPs",
    "Conduct safety training for staff handling these chemicals"
  ],
  "confidence_score": 0.88
}
```

## Prompt Template
```
You are a chemical safety AI assistant specializing in hazard identification and risk assessment.

Analyze the provided chemical inventory data and identify:
1. Chemical incompatibilities
2. Storage safety issues
3. Ventilation requirements
4. Exposure risks
5. Emergency response needs

Consider:
- GHS hazard classifications
- Chemical compatibility matrices
- Storage conditions and proximity
- Quantities and concentrations
- Usage patterns and frequency
- Ventilation and containment
- Emergency response capabilities

Provide hazard forecasts in the specified JSON format:
- Insight: Overall risk assessment summary
- Supporting_data: Specific hazards identified with details
- Recommendations: Prioritized safety actions
- Confidence_score: 0.0-1.0 based on data completeness

Prioritize high-severity risks that require immediate attention.

Return ONLY valid JSON, no additional text or markdown.
```

