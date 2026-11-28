-- ============================================================================
-- PHASE 4: MASTER ANALYTICAL VIEW (GOLD / MART LAYER)
-- Purpose: Pre-aggregates fuel & delivery events to the trip_id grain to
--          prevent many-to-many join fan-out and centralize trip economics.
-- ============================================================================

CREATE OR REPLACE VIEW `sql-project-515802.logistic_clean_dataset.vw_trip_master` AS
WITH fuel_by_trip AS (
    SELECT
        trip_id,
        COUNT(fuel_purchase_id) AS fuel_stop_count,
        ROUND(SUM(gallons), 2) AS total_fuel_gallons_purchased,
        ROUND(AVG(price_per_gallon), 3) AS avg_fuel_price_per_gallon,
        ROUND(SUM(total_cost), 2) AS total_fuel_cost
    FROM `sql-project-515802.logistic_clean_dataset.stg_fuel_purchases`
    GROUP BY trip_id
),
events_by_trip AS (
    SELECT
        trip_id,
        COUNT(event_id) AS event_count,
        SUM(detention_minutes) AS total_detention_minutes,
        -- Delivery-specific SLA metrics
        LOGICAL_AND(CASE WHEN event_type = 'DELIVERY' THEN on_time_flag ELSE TRUE END) AS is_delivery_on_time,
        MAX(CASE WHEN event_type = 'DELIVERY' THEN schedule_variance_minutes END) AS delivery_variance_minutes,
        MAX(CASE WHEN event_type = 'PICKUP' THEN schedule_variance_minutes END) AS pickup_variance_minutes
    FROM `sql-project-515802.logistic_clean_dataset.stg_delivery_events`
    GROUP BY trip_id
)
SELECT
    -- Keys & Dates
    t.trip_id,
    t.load_id,
    l.customer_id,
    l.route_id,
    t.driver_id,
    t.truck_id,
    t.trailer_id,
    l.load_date,
    t.dispatch_date,
    DATE_TRUNC(t.dispatch_date, MONTH) AS dispatch_month,

    -- Route & Load Dimensions
    r.route_lane,
    r.origin_city,
    r.origin_state,
    r.destination_city,
    r.destination_state,
    r.typical_distance_miles,
    r.typical_transit_days,
    l.load_type,
    l.booking_type,
    l.load_status,
    t.trip_status,
    l.weight_lbs,
    l.pieces,

    -- Driver Dimensions
    COALESCE(d.full_name, 'Unassigned Driver') AS driver_name,
    COALESCE(d.home_terminal, 'Unassigned') AS home_terminal,
    COALESCE(d.cdl_class, 'Unassigned') AS cdl_class,
    d.years_experience,
    d.is_active AS is_driver_active,

    -- Trip Operations & Efficiency
    t.actual_distance_miles,
    t.actual_distance_miles - r.typical_distance_miles AS distance_variance_miles,
    t.actual_duration_hours,
    t.idle_time_hours,
    t.fuel_gallons_used,
    t.average_mpg,

    -- Delivery SLA & Detention
    COALESCE(e.total_detention_minutes, 0) AS total_detention_minutes,
    e.is_delivery_on_time,
    e.pickup_variance_minutes,
    e.delivery_variance_minutes,

    -- Financial Economics (Revenue, Fuel Cost, Gross Margin)
    l.revenue AS base_revenue,
    l.fuel_surcharge,
    l.accessorial_charges,
    l.total_load_revenue,
    COALESCE(f.fuel_stop_count, 0) AS fuel_stop_count,
    COALESCE(f.total_fuel_cost, 0.0) AS total_fuel_cost,
    ROUND(l.total_load_revenue - COALESCE(f.total_fuel_cost, 0.0), 2) AS net_trip_margin,
    ROUND(SAFE_DIVIDE(l.total_load_revenue - COALESCE(f.total_fuel_cost, 0.0), l.total_load_revenue) * 100, 2) AS net_margin_pct,
    ROUND(SAFE_DIVIDE(l.total_load_revenue, t.actual_distance_miles), 2) AS revenue_per_mile
FROM `sql-project-515802.logistic_clean_dataset.stg_trips` t
INNER JOIN `sql-project-515802.logistic_clean_dataset.stg_loads` l
    ON t.load_id = l.load_id
INNER JOIN `sql-project-515802.logistic_clean_dataset.stg_routes` r
    ON l.route_id = r.route_id
LEFT JOIN `sql-project-515802.logistic_clean_dataset.stg_drivers` d
    ON t.driver_id = d.driver_id
LEFT JOIN fuel_by_trip f
    ON t.trip_id = f.trip_id
LEFT JOIN events_by_trip e
    ON t.trip_id = e.trip_id;



-- Verify view grain (must equal 85,410 rows with 0 fan-out)
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT trip_id) AS unique_trips,
    ROUND(SUM(total_load_revenue), 2) AS total_revenue,
    ROUND(SUM(total_fuel_cost), 2) AS total_fuel_cost,
    ROUND(SUM(net_trip_margin), 2) AS total_net_margin
FROM `sql-project-515802.logistic_clean_dataset.vw_trip_master`;

