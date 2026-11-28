-- ============================================================================
-- PHASE 2: DATA QUALITY AUDIT & PROFILING (RAW LAYER: sql-dataset)
-- ============================================================================


-- 1. TABLE ROW COUNTS & PRIMARY KEY UNIQUENESS CHECK
SELECT 'Loads' AS table_name, COUNT(*) AS total_rows, COUNT(DISTINCT load_id) AS unique_pks, COUNT(*) - COUNT(DISTINCT load_id) AS duplicate_pks
FROM `sql-project-515802.SQL_Dataset.Loads`
UNION ALL
SELECT 'Trips', COUNT(*), COUNT(DISTINCT trip_id), COUNT(*) - COUNT(DISTINCT trip_id)
FROM `sql-project-515802.SQL_Dataset.Trips`
UNION ALL
SELECT 'Delivery_Events', COUNT(*), COUNT(DISTINCT event_id), COUNT(*) - COUNT(DISTINCT event_id)
FROM `sql-project-515802.SQL_Dataset.Delivery_Events`
UNION ALL
SELECT 'Fuel_Purchase', COUNT(*), COUNT(DISTINCT fuel_purchase_id), COUNT(*) - COUNT(DISTINCT fuel_purchase_id)
FROM `sql-project-515802.SQL_Dataset.Fuel_Purchase`
UNION ALL
SELECT 'Routes', COUNT(*), COUNT(DISTINCT route_id), COUNT(*) - COUNT(DISTINCT route_id)
FROM `sql-project-515802.SQL_Dataset.Routes`
UNION ALL
SELECT 'Drivers', COUNT(*), COUNT(DISTINCT driver_id), COUNT(*) - COUNT(DISTINCT driver_id)
FROM `sql-project-515802.SQL_Dataset.Drivers`;



-- 2. LOADS AUDIT: NULLs, Negative Financials/Weights, & Status Values
SELECT
    COUNTIF(customer_id IS NULL) AS null_customer_id,
    COUNTIF(route_id IS NULL) AS null_route_id,
    COUNTIF(load_date IS NULL) AS null_load_date,
    COUNTIF(revenue <= 0 OR revenue IS NULL) AS invalid_revenue,
    COUNTIF(fuel_surcharge < 0 OR accessorial_charges < 0) AS negative_extras,
    COUNTIF(weight_lbs <= 0 OR pieces <= 0) AS invalid_weight_or_pieces
FROM `sql-project-515802.SQL_Dataset.Loads`;



-- 3. TRIPS AUDIT: NULL Foreign Keys (Unassigned Drivers/Trucks) & Impossible Metrics
SELECT
    COUNTIF(load_id IS NULL) AS null_load_id,
    COUNTIF(driver_id IS NULL) AS null_driver_id,
    COUNTIF(truck_id IS NULL) AS null_truck_id,
    COUNTIF(trailer_id IS NULL) AS null_trailer_id,
    COUNTIF(actual_distance_miles <= 0 OR actual_duration_hours <= 0) AS invalid_distance_or_hours,
    COUNTIF(fuel_gallons_used < 0 OR average_mpg <= 0 OR idle_time_hours < 0) AS invalid_fuel_or_mpg
FROM `sql-project-515802.SQL_Dataset.Trips`;



-- 4. DELIVERY EVENTS AUDIT: NULLs, Negative Detention, & Timestamp Anomalies
SELECT
    COUNTIF(load_id IS NULL) AS null_load_id,
    COUNTIF(trip_id IS NULL) AS null_trip_id,
    COUNTIF(facility_id IS NULL) AS null_facility_id,
    COUNTIF(scheduled_datetime IS NULL OR actual_datetime IS NULL) AS null_timestamps,
    COUNTIF(detention_minutes < 0) AS negative_detention,
    COUNTIF(on_time_flag IS NULL) AS null_on_time_flag
FROM `sql-project-515802.SQL_Dataset.Delivery_Events`;



-- 5. FUEL PURCHASE AUDIT: NULLs, Negative Costs/Gallons, & Math Mismatches
SELECT
    COUNTIF(trip_id IS NULL) AS null_trip_id,
    COUNTIF(driver_id IS NULL) AS null_driver_id,
    COUNTIF(gallons <= 0 OR price_per_gallon <= 0 OR total_cost <= 0) AS invalid_fuel_amounts,
    COUNTIF(ABS((gallons * price_per_gallon) - total_cost) > 0.05) AS total_cost_math_mismatch
FROM `sql-project-515802.SQL_Dataset.Fuel_Purchase`;



-- 6. ROUTES AUDIT: Missing Attributes & Impossible Metrics
SELECT
    COUNTIF(origin_city IS NULL OR destination_city IS NULL) AS null_route_cities,
    COUNTIF(typical_distance_miles <= 0 OR base_rate_per_mile <= 0 OR typical_transit_days <= 0) AS invalid_route_metrics
FROM `sql-project-515802.SQL_Dataset.Routes`;



-- 7. DRIVERS AUDIT: Missing Attributes & Date Anomalies
SELECT
    COUNTIF(hire_date IS NULL) AS null_hire_date,
    COUNTIF(termination_date IS NOT NULL AND termination_date < hire_date) AS termination_before_hire,
    COUNTIF(years_experience < 0 OR years_experience IS NULL) AS invalid_experience
FROM `sql-project-515802.SQL_Dataset.Drivers`;






-- ============================================================================
-- PHASE 3: CLEAN STAGING LAYER CREATION (logistic_clean_dataset)
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS `sql-project-515802.logistic_clean_dataset`;

-- 1. CLEAN LOADS
CREATE OR REPLACE TABLE `sql-project-515802.logistic_clean_dataset.stg_loads` AS
SELECT
    TRIM(load_id) AS load_id,
    TRIM(customer_id) AS customer_id,
    TRIM(route_id) AS route_id,
    load_date,
    TRIM(UPPER(load_type)) AS load_type,
    weight_lbs,
    pieces,
    ROUND(revenue, 2) AS revenue,
    ROUND(fuel_surcharge, 2) AS fuel_surcharge,
    CAST(accessorial_charges AS FLOAT64) AS accessorial_charges,
    ROUND(revenue + fuel_surcharge + CAST(accessorial_charges AS FLOAT64), 2) AS total_load_revenue,
    TRIM(UPPER(load_status)) AS load_status,
    TRIM(UPPER(booking_type)) AS booking_type
FROM `sql-project-515802.SQL_Dataset.Loads`;


-- 2. CLEAN TRIPS (Fixes 1,714 NULL driver_ids, 1,672 truck_ids, 1,680 trailer_ids)
CREATE OR REPLACE TABLE `sql-project-515802.logistic_clean_dataset.stg_trips` AS
SELECT
    TRIM(trip_id) AS trip_id,
    TRIM(load_id) AS load_id,
    COALESCE(NULLIF(TRIM(driver_id), ''), 'UNASSIGNED') AS driver_id,
    COALESCE(NULLIF(TRIM(truck_id), ''), 'UNASSIGNED') AS truck_id,
    COALESCE(NULLIF(TRIM(trailer_id), ''), 'UNASSIGNED') AS trailer_id,
    dispatch_date,
    actual_distance_miles,
    ROUND(actual_duration_hours, 2) AS actual_duration_hours,
    ROUND(fuel_gallons_used, 2) AS fuel_gallons_used,
    ROUND(average_mpg, 2) AS average_mpg,
    ROUND(idle_time_hours, 2) AS idle_time_hours,
    TRIM(UPPER(trip_status)) AS trip_status
FROM `sql-project-515802.SQL_Dataset.Trips`;


-- 3. CLEAN DELIVERY EVENTS (Adds schedule_variance_minutes for SLA delay analysis)
CREATE OR REPLACE TABLE `sql-project-515802.logistic_clean_dataset.stg_delivery_events` AS
SELECT
    TRIM(event_id) AS event_id,
    TRIM(load_id) AS load_id,
    TRIM(trip_id) AS trip_id,
    TRIM(UPPER(event_type)) AS event_type,
    TRIM(facility_id) AS facility_id,
    scheduled_datetime,
    actual_datetime,
    TIMESTAMP_DIFF(actual_datetime, scheduled_datetime, MINUTE) AS schedule_variance_minutes,
    detention_minutes,
    on_time_flag,
    TRIM(INITCAP(location_city)) AS location_city,
    TRIM(UPPER(location_state)) AS location_state
FROM `sql-project-515802.SQL_Dataset.Delivery_Events`;


-- 4. CLEAN FUEL PURCHASES (Fixes 3,988 NULL driver_ids)
CREATE OR REPLACE TABLE `sql-project-515802.logistic_clean_dataset.stg_fuel_purchases` AS
SELECT
    TRIM(fuel_purchase_id) AS fuel_purchase_id,
    TRIM(trip_id) AS trip_id,
    TRIM(truck_id) AS truck_id,
    COALESCE(NULLIF(TRIM(driver_id), ''), 'UNASSIGNED') AS driver_id,
    purchase_date,
    TRIM(INITCAP(location_city)) AS location_city,
    TRIM(UPPER(location_state)) AS location_state,
    ROUND(gallons, 2) AS gallons,
    ROUND(price_per_gallon, 3) AS price_per_gallon,
    ROUND(total_cost, 2) AS total_cost,
    TRIM(fuel_card_number) AS fuel_card_number
FROM `sql-project-515802.SQL_Dataset.Fuel_Purchase`;


-- 5. CLEAN ROUTES (Adds formatted route_lane label)
CREATE OR REPLACE TABLE `sql-project-515802.logistic_clean_dataset.stg_routes` AS
SELECT
    TRIM(route_id) AS route_id,
    TRIM(INITCAP(origin_city)) AS origin_city,
    TRIM(UPPER(origin_state)) AS origin_state,
    TRIM(INITCAP(destination_city)) AS destination_city,
    TRIM(UPPER(destination_state)) AS destination_state,
    CONCAT(TRIM(INITCAP(origin_city)), ', ', TRIM(UPPER(origin_state)), ' -> ', TRIM(INITCAP(destination_city)), ', ', TRIM(UPPER(destination_state))) AS route_lane,
    typical_distance_miles,
    ROUND(base_rate_per_mile, 2) AS base_rate_per_mile,
    ROUND(fuel_surcharge_rate, 3) AS fuel_surcharge_rate,
    typical_transit_days
FROM `sql-project-515802.SQL_Dataset.Routes`;


-- 6. CLEAN DRIVERS (Adds full_name, is_active flag, and tenure_months)
CREATE OR REPLACE TABLE `sql-project-515802.logistic_clean_dataset.stg_drivers` AS
SELECT
    TRIM(driver_id) AS driver_id,
    TRIM(INITCAP(first_name)) AS first_name,
    TRIM(INITCAP(last_name)) AS last_name,
    CONCAT(TRIM(INITCAP(first_name)), ' ', TRIM(INITCAP(last_name))) AS full_name,
    hire_date,
    termination_date,
    CASE WHEN termination_date IS NULL THEN TRUE ELSE FALSE END AS is_active,
    DATE_DIFF(COALESCE(termination_date, CURRENT_DATE()), hire_date, MONTH) AS tenure_months,
    TRIM(license_number) AS license_number,
    TRIM(UPPER(license_state)) AS license_state,
    date_of_birth,
    TRIM(INITCAP(home_terminal)) AS home_terminal,
    TRIM(UPPER(employment_status)) AS employment_status,
    TRIM(UPPER(cdl_class)) AS cdl_class,
    years_experience
FROM `sql-project-515802.SQL_Dataset.Drivers`;



