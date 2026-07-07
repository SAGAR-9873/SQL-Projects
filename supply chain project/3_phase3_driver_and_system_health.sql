/*
================================================================================
PHASE 3: DRIVER & SYSTEM HEALTH
================================================================================
Phase 1 eliminated: supplier reliability, inventory levels
Phase 2 eliminated: traffic, weather, loading time, risk indicators

Phase 3 tests human and cost factors to explain why ALL shipments 
take exactly 2.9 hours.
*/


/*
================================================================================
QUERY 8: DRIVER BEHAVIOR & FATIGUE IMPACT
================================================================================
PURPOSE:
  Determine if driver quality (behavior score, fatigue level) predicts delays

WHAT TO CALCULATE:
  - Bucket driver_behavior_score into 3 tiers using CASE:
    * Poor Driver: 0–0.3
    * Average Driver: 0.3–0.7
    * Excellent Driver: 0.7–1.0
  - Average driver_behavior_score per tier
  - Average eta_variation_hours (delay) per tier
  - Average fatigue_monitoring_score per tier
  - Percentage of orders fulfilled on time per tier
  - Count of shipments per tier

================================================================================
*/


SELECT 
    CASE
        WHEN driver_behavior_score BETWEEN 0 AND 0.3 THEN "Poor Driver"
        WHEN driver_behavior_score  BETWEEN 0.3 AND 0.7THEN "Average Driver"
        ELSE "Excellent Driver"
        END AS driver_status,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND(AVG(fatigue_monitoring_score),2) AS avg_fatigue_score,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY driver_status
ORDER BY totol_shipments desc ;

/*
================================================================================
QUERY 9: COST VS QUALITY TRADE-OFF
================================================================================
PURPOSE:
  Determine if higher shipping costs correlate with faster delivery

WHAT TO CALCULATE:
  - Bucket shipping_costs into 4 tiers using CASE:
    * Budget: $0–$100
    * Standard: $100–$300
    * Premium: $300–$500
    * Expedited: $500+
  - Average shipping_costs per tier
  - Average eta_variation_hours (delay) per tier
  - Percentage of orders fulfilled on time per tier
  - Count of shipments per tier

================================================================================
*/
SELECT 
    CASE
        WHEN shipping_costs BETWEEN 0 AND 100  THEN "Budget"
        WHEN shipping_costs BETWEEN 100 AND 300  THEN "Standard"
        WHEN shipping_costs BETWEEN 300 AND 500   THEN "Premium"
        ELSE                                                "Expedited"
        END AS shipping_Tiers,
    ROUND(AVG(shipping_costs),2) AS avg_shipping_cost,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY shipping_Tiers
ORDER by totol_shipments;

/*
================================================================================
QUERY 10: CARGO CONDITION & SUPPLY CHAIN INTEGRITY
================================================================================
PURPOSE:
  Determine if cargo quality/condition predicts fulfillment reliability

WHAT TO CALCULATE:
  - Group by cargo_condition_status (0 = poor, 1 = good)
  - Average eta_variation_hours (delay) per condition
  - Average supplier_reliability_score per condition
  - Average lead_time_days per condition
  - Percentage of orders fulfilled on time per condition
  - Count of shipments per condition

  If cargo_condition_status = 1 (good) shows faster delays than 0 (poor),
  cargo quality is a real factor. If both show 2.9 hours, cargo condition 
  doesn't matter.
================================================================================
*/
SELECT 
    CASE
        WHEN cargo_condition_status = 1  THEN "Good"
        ELSE "Poor"
        END AS cargo_quality,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND(AVG(supplier_reliability_score),2) AS avg_supplier_reliability,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY cargo_quality
ORDER by totol_shipments;
