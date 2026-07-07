/*
================================================================================
PHASE 2: ROOT CAUSE INVESTIGATION
================================================================================
Phase 1 eliminated supplier quality and inventory as causes.
Phase 2 tests operational and external factors.
*/


/*

PURPOSE:
  Determine if traffic congestion is the main driver of delays

WHAT TO CALCULATE:
  - Bucket traffic_congestion_level into 4 tiers using CASE:
    * Low Traffic: 0–2
    * Medium Traffic: 2–5
    * High Traffic: 5–8
    * Critical Traffic: 8–10
  - Average eta_variation_hours (delay) per traffic tier
  - Percentage of orders fulfilled on time per tier
  - Count of shipments per tier

================================================================================
*/

SELECT 
    CASE
        WHEN traffic_congestion_level BETWEEN 0 AND 2  THEN "Low Traffic"
        WHEN traffic_congestion_level BETWEEN 2 AND 5  THEN "Medium Traffic"
        WHEN traffic_congestion_level BETWEEN 5 AND 8  THEN "High Traffic"
        ELSE                                                "Critical Traffic"
        END AS Traffic_Tiers,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY Traffic_Tiers
ORDER by totol_shipments;


/*
PURPOSE:
  Determine if severe weather explains delivery delays

WHAT TO CALCULATE:
  - Bucket weather_condition_severity into 3 tiers using CASE:
    * Clear: 0–0.3
    * Moderate: 0.3–0.6
    * Severe: 0.6–1.0
  - Average eta_variation_hours (delay) per weather tier
  - Percentage of orders fulfilled on time per tier
  - Average iot_temperature per tier (to confirm weather conditions)
  - Count of shipments per tier

*/

SELECT 
    CASE
        WHEN weather_condition_severity BETWEEN 0 AND 0.3 THEN "Clear"
        WHEN  weather_condition_severity BETWEEN 0.3 AND 0.6 THEN "Moderate"
        ELSE "Severe"
        END AS weather_condition_status ,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY weather_condition_status;




/*
================================================================================
QUERY 6: LOADING TIME & EQUIPMENT AVAILABILITY IMPACT
================================================================================
PURPOSE:
  Determine if slow loading operations constrain fulfillment speed

WHAT TO CALCULATE:
  - Bucket loading_unloading_time into 3 tiers using CASE:
    * Quick Load: 0–1 hour
    * Standard Load: 1–3 hours
    * Slow Load: 3+ hours
  - Average eta_variation_hours (delay) per loading tier
  - Percentage of orders fulfilled on time per tier
  - Average handling_equipment_availability per tier (0=unavailable, 1=available)
  - Count of shipments per tier
\
================================================================================
*/



SELECT 
    CASE
        WHEN loading_unloading_time BETWEEN 0 AND 1 THEN "Quick Load"
        WHEN loading_unloading_time  BETWEEN 1 AND 3 THEN "Standard Load"
        ELSE "Slow Load"
        END AS loading_effiency,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY loading_effiency;



/*
================================================================================
QUERY 7: RISK INDICATORS & EARLY WARNING SYSTEM
================================================================================
PURPOSE:
  Determine which early warning indicators predict actual delays

WHAT TO CALCULATE:
  - Bucket disruption_likelihood_score into 3 tiers using CASE:
    * Low Risk: 0–0.3
    * Medium Risk: 0.3–0.7
    * High Risk: 0.7–1.0
  - Average eta_variation_hours (actual delay) per risk tier
  - Percentage of orders fulfilled on time per tier
  - Average delay_probability per tier (what the model predicted)
  - Count of shipments per tier


================================================================================
*/

SELECT 
    CASE
        WHEN disruption_likelihood_score BETWEEN 0 AND 0.3 THEN "Low Risk"
        WHEN disruption_likelihood_score  BETWEEN 0.3 AND 0.7THEN "Medium Risk"
        ELSE "High Risk"
        END AS risk_status,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY risk_status
ORDER BY totol_shipments desc ;