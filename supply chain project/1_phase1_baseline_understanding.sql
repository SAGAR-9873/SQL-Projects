-- Active: 1779611691175@@127.0.0.1@3306@scm_project
SELECT *
FROM cleaned_data ;

alter table sample_cleaned rename cleaned_data ;

/*PURPOSE: 
  Establish monthly delay trends and on-time fulfillment rates

WHAT TO CALCULATE:
  - Extract year and month from timestamp
  - Average eta_variation_hours (delay in hours) per month
  - Percentage of orders fulfilled on time (order_fulfillment_status = 1)
  - Total count of shipments per month
*/

SELECT
    EXTRACT(YEAR FROM timestamp) AS year,
    EXTRACT(MONTH FROM timestamp) AS month,
    round(AVG(eta_variation_hours),2) AS monthly_eta_variation,
    round((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(order_fulfillment_status) AS monthly_order_summary
FROM cleaned_data
GROUP BY
    EXTRACT(YEAR FROM timestamp),
    EXTRACT(MONTH FROM timestamp)
ORDER BY year,
         month;

/*
PURPOSE:
  Determine if supplier quality (reliability score) predicts delivery delays

WHAT TO CALCULATE:
  - Bucket supplier_reliability_score into 5 tiers using CASE:
    * Very Low: 0.0–0.2
    * Low: 0.2–0.4
    * Medium: 0.4–0.6
    * High: 0.6–0.8
    * Very High: 0.8–1.0
  - Average supplier_reliability_score per tier
  - Average eta_variation_hours (delay) per tier
  - Count of shipments per tier
 */
        
SELECT 
    CASE 
        WHEN supplier_reliability_score < 0.2 THEN 'Very Low (0.0-0.2)'
        WHEN supplier_reliability_score < 0.4 THEN 'Low (0.2-0.4)'
        WHEN supplier_reliability_score < 0.6 THEN 'Medium (0.4-0.6)'
        WHEN supplier_reliability_score < 0.8 THEN 'High (0.6-0.8)'
        ELSE 'Very High (0.8-1.0)'
    END AS supplier_tier,
    ROUND(AVG(supplier_reliability_score), 2) AS avg_reliability,
    ROUND(AVG(eta_variation_hours), 2) AS avg_delay,
    COUNT(*) AS shipment_count
FROM cleaned_data
GROUP BY supplier_tier
ORDER BY supplier_tier;  

/*
PURPOSE:
  Determine if warehouse inventory levels constrain fulfillment speed

WHAT TO CALCULATE:
  - Bucket warehouse_inventory_level into 4 tiers using CASE:
    * Critical Stock: 0–100 units
    * Low Stock: 101–500 units
    * Normal: 501–800 units
    * High Stock: 800+ units
  - Count of shipments per inventory tier
  - Percentage of orders fulfilled on time per tier
  - Average eta_variation_hours (delay) per tier

*/

SELECT 
CASE 
        WHEN warehouse_inventory_level BETWEEN 0 AND 100 THEN 'Critical Stock'
        WHEN warehouse_inventory_level BETWEEN 101 AND 500 THEN 'Low Stock'
        WHEN warehouse_inventory_level BETWEEN 501 AND 800 THEN 'Normal'
        ELSE 'High Stock'
        END AS Stock_Status,
        COUNT(*) AS shipment_count,
        round((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
        ROUND(AVG(eta_variation_hours), 2) AS avg_delay
FROM cleaned_data
GROUP by Stock_Status
order by shipment_count ;

