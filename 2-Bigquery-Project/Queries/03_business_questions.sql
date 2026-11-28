-- ============================================================================
-- THEME 1: ROUTE & CORRIDOR PROFITABILITY (QUESTIONS 1 - 3)
-- ============================================================================

-- Q1: Top 10 & Bottom 10 Freight Corridors by Net Trip Margin
WITH route_summary AS (
    SELECT
        route_id,
        route_lane,
        COUNT(trip_id) AS total_trips,
        ROUND(AVG(actual_distance_miles), 0) AS avg_miles,
        ROUND(SUM(total_load_revenue), 2) AS total_revenue,
        ROUND(SUM(total_fuel_cost), 2) AS total_fuel_cost,
        ROUND(SUM(net_trip_margin), 2) AS total_net_margin,
        ROUND(AVG(net_margin_pct), 2) AS avg_margin_pct,
        ROUND(AVG(revenue_per_mile), 2) AS avg_rev_per_mile,
        DENSE_RANK() OVER (ORDER BY SUM(net_trip_margin) DESC) AS profit_rank_desc,
        DENSE_RANK() OVER (ORDER BY SUM(net_trip_margin) ASC) AS profit_rank_asc
    FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
    GROUP BY route_id, route_lane
)
SELECT
    CASE WHEN profit_rank_desc <= 10 THEN 'Top 10 Most Profitable' ELSE 'Bottom 10 Least Profitable' END AS performance_tier,
    profit_rank_desc AS overall_rank,
    route_id,
    route_lane,
    total_trips,
    avg_miles,
    total_revenue,
    total_fuel_cost,
    total_net_margin,
    avg_margin_pct,
    avg_rev_per_mile
FROM route_summary
WHERE profit_rank_desc <= 10 OR profit_rank_asc <= 10
ORDER BY overall_rank ASC;


-- Q2: Contract vs. Spot Market Economics & Surcharge Recovery
SELECT
    booking_type,
    COUNT(trip_id) AS total_trips,
    ROUND(COUNT(trip_id) * 100.0 / SUM(COUNT(trip_id)) OVER (), 2) AS trip_share_pct,
    ROUND(AVG(base_revenue), 2) AS avg_base_revenue,
    ROUND(AVG(fuel_surcharge), 2) AS avg_fuel_surcharge,
    ROUND(AVG(total_fuel_cost), 2) AS avg_fuel_cost,
    ROUND(SAFE_DIVIDE(SUM(fuel_surcharge), SUM(total_fuel_cost)) * 100, 2) AS fuel_surcharge_recovery_pct,
    ROUND(AVG(net_trip_margin), 2) AS avg_net_margin_per_trip,
    ROUND(AVG(net_margin_pct), 2) AS avg_net_margin_pct,
    ROUND(AVG(revenue_per_mile), 2) AS avg_rev_per_mile
FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
GROUP BY booking_type
ORDER BY total_trips DESC;


-- Q3: Freight Load Type Profitability & Fuel Cost Ratio
SELECT
    load_type,
    COUNT(trip_id) AS total_trips,
    ROUND(AVG(weight_lbs), 0) AS avg_weight_lbs,
    ROUND(SUM(total_load_revenue), 2) AS total_revenue,
    ROUND(SUM(total_fuel_cost), 2) AS total_fuel_cost,
    ROUND(SUM(net_trip_margin), 2) AS total_net_margin,
    ROUND(AVG(net_trip_margin), 2) AS avg_margin_per_trip,
    ROUND(AVG(net_margin_pct), 2) AS avg_margin_pct,
    ROUND(SAFE_DIVIDE(SUM(total_fuel_cost), SUM(total_load_revenue)) * 100, 2) AS fuel_to_revenue_ratio_pct,
    ROUND(AVG(average_mpg), 2) AS avg_mpg
FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
GROUP BY load_type
ORDER BY total_net_margin DESC;



-- ============================================================================
-- THEME 2: DELIVERY SLA & OPERATIONAL BOTTLENECKS (QUESTIONS 4 - 5)
-- ============================================================================

-- Q4: Worst 10 Routes by On-Time Delivery (OTD) Rate & Detention Impact
SELECT
    route_id,
    route_lane,
    COUNT(trip_id) AS total_trips,
    ROUND(AVG(CASE WHEN is_delivery_on_time THEN 1.0 ELSE 0.0 END) * 100, 2) AS on_time_delivery_pct,
    ROUND(AVG(total_detention_minutes), 1) AS avg_detention_mins,
    ROUND(AVG(delivery_variance_minutes), 1) AS avg_delivery_delay_mins,
    ROUND(AVG(CASE WHEN NOT is_delivery_on_time THEN total_detention_minutes END), 1) AS avg_detention_late_trips,
    ROUND(AVG(CASE WHEN is_delivery_on_time THEN total_detention_minutes END), 1) AS avg_detention_ontime_trips
FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
GROUP BY route_id, route_lane
ORDER BY on_time_delivery_pct ASC
LIMIT 10;


-- Q5: Top 15 Facility Bottlenecks by Detention & Schedule Delays (Pickup vs. Delivery)
SELECT
    facility_id,
    location_city,
    location_state,
    event_type,
    COUNT(event_id) AS total_events,
    ROUND(AVG(CASE WHEN on_time_flag THEN 1.0 ELSE 0.0 END) * 100, 2) AS on_time_pct,
    ROUND(AVG(detention_minutes), 1) AS avg_detention_mins,
    SUM(detention_minutes) AS total_detention_mins,
    ROUND(AVG(schedule_variance_minutes), 1) AS avg_schedule_variance_mins
FROM `sql-project-515802.logistic_clean_dataset.stg_delivery_events`
GROUP BY facility_id, location_city, location_state, event_type
ORDER BY avg_detention_mins DESC
LIMIT 15;




-- THEME 3: FLEET EFFICIENCY & FUEL COST LEAKAGE (QUESTION 6)
-- ============================================================================

-- Q6: Route Distance Variance & Idle Fuel Cost Leakage (Top 10 Worst Variance Routes)
SELECT
    route_id,
    route_lane,
    COUNT(trip_id) AS total_trips,
    ROUND(AVG(typical_distance_miles), 0) AS planned_miles,
    ROUND(AVG(actual_distance_miles), 0) AS actual_miles,
    ROUND(AVG(distance_variance_miles), 1) AS avg_excess_miles,
    ROUND(AVG(idle_time_hours), 2) AS avg_idle_hours,
    ROUND(SUM(idle_time_hours), 0) AS total_idle_hours,
    -- Industry benchmark: ~0.8 gallons burned per idle hour * avg fuel price
    ROUND(SUM(idle_time_hours) * 0.8 * SAFE_DIVIDE(SUM(total_fuel_cost), SUM(fuel_gallons_used)), 2) AS est_idle_fuel_cost_usd,
    ROUND(AVG(average_mpg), 2) AS avg_mpg
FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
GROUP BY route_id, route_lane
ORDER BY avg_excess_miles DESC
LIMIT 10;




-- Q7: State-Level Fuel Price Arbitrage (Top 10 Most Expensive vs. Top 10 Cheapest States)
WITH state_fuel AS (
    SELECT
        location_state,
        COUNT(fuel_purchase_id) AS fuel_transactions,
        ROUND(SUM(gallons), 0) AS total_gallons,
        ROUND(SUM(total_cost), 2) AS total_spend,
        ROUND(AVG(price_per_gallon), 3) AS avg_price_per_gallon,
        DENSE_RANK() OVER (ORDER BY AVG(price_per_gallon) DESC) AS price_rank_desc,
        DENSE_RANK() OVER (ORDER BY AVG(price_per_gallon) ASC) AS price_rank_asc
    FROM `sql-project-515802.logistic_clean_dataset.stg_fuel_purchases`
    GROUP BY location_state
)
SELECT
    CASE WHEN price_rank_desc <= 10 THEN 'Top 10 Most Expensive' ELSE 'Top 10 Cheapest' END AS cost_tier,
    price_rank_desc AS overall_price_rank,
    location_state,
    fuel_transactions,
    total_gallons,
    total_spend,
    avg_price_per_gallon
FROM state_fuel
WHERE price_rank_desc <= 10 OR price_rank_asc <= 10
ORDER BY overall_price_rank ASC;




-- THEME 4: DRIVER PERFORMANCE & WORKFORCE RETENTION (QUESTIONS 8 - 9)
-- ============================================================================

-- Q8: Active Driver Performance Leaderboard (Top 10 & Bottom 10 by Net Margin & Efficiency)
WITH driver_stats AS (
    SELECT
        driver_id,
        driver_name,
        home_terminal,
        years_experience,
        COUNT(trip_id) AS total_trips,
        ROUND(SUM(actual_distance_miles), 0) AS total_miles,
        ROUND(SUM(net_trip_margin), 2) AS total_net_margin,
        ROUND(AVG(net_trip_margin), 2) AS avg_margin_per_trip,
        ROUND(AVG(average_mpg), 2) AS avg_mpg,
        ROUND(AVG(CASE WHEN is_delivery_on_time THEN 1.0 ELSE 0.0 END) * 100, 2) AS on_time_delivery_pct,
        DENSE_RANK() OVER (ORDER BY SUM(net_trip_margin) DESC) AS rank_desc,
        DENSE_RANK() OVER (ORDER BY SUM(net_trip_margin) ASC) AS rank_asc
    FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
    WHERE driver_id != 'UNASSIGNED'
      AND is_driver_active = TRUE
    GROUP BY driver_id, driver_name, home_terminal, years_experience
)
SELECT
    CASE WHEN rank_desc <= 10 THEN 'Top 10 Drivers' ELSE 'Bottom 10 Drivers' END AS driver_tier,
    rank_desc AS overall_rank,
    driver_id,
    driver_name,
    home_terminal,
    years_experience,
    total_trips,
    total_miles,
    total_net_margin,
    avg_margin_per_trip,
    avg_mpg,
    on_time_delivery_pct
FROM driver_stats
WHERE rank_desc <= 10 OR rank_asc <= 10
ORDER BY overall_rank ASC;


-- Q9: Monthly Revenue Trends (MoM % Growth & 3-Month Rolling Avg) + Driver Attribution Breakdown
WITH monthly_kpis AS (
    SELECT
        dispatch_month,
        COUNT(trip_id) AS total_trips,
        COUNTIF(driver_id = 'UNASSIGNED') AS unassigned_driver_trips,
        COUNTIF(driver_id != 'UNASSIGNED' AND is_driver_active = FALSE) AS terminated_driver_trips,
        ROUND(SUM(total_load_revenue), 2) AS monthly_revenue,
        ROUND(SUM(total_fuel_cost), 2) AS monthly_fuel_cost,
        ROUND(SUM(net_trip_margin), 2) AS monthly_net_margin,
        ROUND(AVG(CASE WHEN is_delivery_on_time THEN 1.0 ELSE 0.0 END) * 100, 2) AS monthly_otd_pct
    FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`
    GROUP BY dispatch_month
)
SELECT
    dispatch_month,
    total_trips,
    ROUND(unassigned_driver_trips * 100.0 / total_trips, 2) AS unassigned_trip_pct,
    ROUND(terminated_driver_trips * 100.0 / total_trips, 2) AS terminated_driver_trip_pct,
    monthly_revenue,
    monthly_fuel_cost,
    monthly_net_margin,
    ROUND(
        SAFE_DIVIDE(
            monthly_net_margin - LAG(monthly_net_margin) OVER (ORDER BY dispatch_month),
            LAG(monthly_net_margin) OVER (ORDER BY dispatch_month)
        ) * 100,
        2
    ) AS mom_margin_growth_pct,
    ROUND(
        AVG(monthly_net_margin) OVER (
            ORDER BY dispatch_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_3m_avg_margin,
    monthly_otd_pct
FROM monthly_kpis
ORDER BY dispatch_month ASC;

