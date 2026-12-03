/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/dml/06_clean.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
*/

-- Trim leading/trailing whitespace across staging text columns
UPDATE stg_vehicle_rentals_raw
SET
    rental_id            = TRIM(rental_id),
    customer_code        = TRIM(customer_code),
    customer_type        = TRIM(customer_type),
    vehicle_id           = TRIM(vehicle_id),
    vehicle_model        = TRIM(vehicle_model),
    vehicle_category     = TRIM(vehicle_category),
    pickup_district      = TRIM(pickup_district),
    pickup_date          = TRIM(pickup_date),
    expected_return_date = TRIM(expected_return_date),
    actual_return_date   = TRIM(actual_return_date),
    daily_rate           = TRIM(daily_rate),
    total_amount         = TRIM(total_amount),
    payment_method       = TRIM(payment_method),
    rental_status        = TRIM(rental_status),
    add_ons              = TRIM(add_ons);

-- Standardize district casing and collapse extra internal spaces
UPDATE stg_vehicle_rentals_raw
SET pickup_district = INITCAP(REGEXP_REPLACE(pickup_district, '\s+', ' '))
WHERE pickup_district IS NOT NULL;

COMMIT;

-- Staging audit summary
SELECT
    COUNT(*) AS total_staging_rows,
    COUNT(DISTINCT rental_id) AS distinct_rental_codes,
    COUNT(DISTINCT customer_code) AS distinct_customer_codes,
    COUNT(DISTINCT vehicle_id) AS distinct_vehicle_codes
FROM stg_vehicle_rentals_raw;