/*
================================================================================
PHASE 4: DELAY LOCALIZATION & CAPACITY ANALYSIS
================================================================================
Phase 1-3 eliminated all individual factors as delay causes.
Phase 4 identifies WHERE in the system the 2.9-hour delay actually exists.
*/


/*
================================================================================
QUERY 11: GEOGRAPHIC & ROUTE PERFORMANCE ANALYSIS
================================================================================
PURPOSE:
  Determine which geographic regions and routes have the worst delays

WHAT TO CALCULATE:
  - Create geographic regions using GPS coordinates:
    * North: latitude > 40
    * South: latitude <= 40
    * East: longitude > -85
    * West: longitude <= -85
  - Combine into 4 regions (NE, NW, SE, SW)
  - Average eta_variation_hours (delay) per region
  - Percentage of orders fulfilled on time per region
  - Count of shipments per region
  - Average route_risk_level per region (to identify high-risk geographic areas)


================================================================================
*/
SELECT
    CASE
        WHEN vehicle_gps_latitude > 40 AND vehicle_gps_longitude > -85 THEN 'NE'
        WHEN vehicle_gps_latitude> 40 AND vehicle_gps_longitude <= -85 THEN 'NW'
        WHEN vehicle_gps_latitude <= 40 AND vehicle_gps_longitude > -85 THEN 'SE'
        ELSE 'SW'
    END AS region,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments,
    ROUND(AVG(route_risk_level),2) AS avg_route_risk_level
FROM cleaned_data
GROUP BY region;


/*
================================================================================
QUERY 12: HOURLY THROUGHPUT & SYSTEM CAPACITY ANALYSIS
================================================================================
PURPOSE:
  Determine if delays are caused by system capacity constraints

WHAT TO CALCULATE:
  - Extract hour of day from timestamp (0-23)
  - Count shipments per hour (throughput)
  - Average eta_variation_hours (delay) per hour
  - Percentage of orders fulfilled on time per hour
  - Identify if certain hours have backlogs (more shipments = more delay?)

================================================================================
*/

SELECT 
    EXTRACT(HOUR FROM timestamp) AS hours,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments,
    (COUNT(order_fulfillment_status)-SUM(order_fulfillment_status = 1)) AS backlogs_per_hour
FROM cleaned_data
GROUP BY hours;

/*
================================================================================
QUERY 13: DELIVERY DISTANCE VS ACTUAL DELAY ANALYSIS
================================================================================
PURPOSE:
  Determine if delay scales with delivery complexity or is a fixed overhead

WHAT TO CALCULATE:
  - Create distance/complexity buckets using delivery_time_deviation as proxy:
    * Short/Simple: delivery_time_deviation < 2 hours
    * Medium/Moderate: delivery_time_deviation 2-5 hours
    * Long/Complex: delivery_time_deviation > 5 hours
  - Average eta_variation_hours (delay) per complexity tier
  - Average delivery_time_deviation per tier
  - Percentage of orders fulfilled on time per tier
  - Count of shipments per tier


================================================================================
*/
SELECT
    CASE
        WHEN delivery_time_deviation BETWEEN 0 AND 2 THEN 'Short/Simple'
        WHEN delivery_time_deviation BETWEEN 2 AND 5 THEN 'Medium/Moderate'
        ELSE 'Long/Complex'
    END AS delivery_time_complexity,
    ROUND(AVG(eta_variation_hours),2) AS avg_delay,
    ROUND(AVG(delivery_time_deviation),2) AS avg_delivery_time_deviation,
    ROUND((SUM(order_fulfillment_status = 1)/COUNT(order_fulfillment_status))*100,2) as pecentage_of_orders_fullfilled,
    COUNT(*) AS totol_shipments
FROM cleaned_data
GROUP BY delivery_time_complexity;