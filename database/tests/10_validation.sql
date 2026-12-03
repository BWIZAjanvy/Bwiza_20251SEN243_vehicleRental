/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/tests/10_validation.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
*/

SET DEFINE OFF
SET LINESIZE 160
SET PAGESIZE 100

SHOW CON_NAME;

-- 1. Row counts across all 7 normalized tables + staging
PROMPT === 1. ROW COUNTS ===
SELECT 'STG_VEHICLE_RENTALS_RAW' AS table_name, COUNT(*) AS row_count FROM janviere_admin.stg_vehicle_rentals_raw
UNION ALL
SELECT 'VEHICLE_CATEGORIES', COUNT(*) FROM janviere_admin.vehicle_categories
UNION ALL
SELECT 'VEHICLES', COUNT(*) FROM janviere_admin.vehicles
UNION ALL
SELECT 'CUSTOMERS', COUNT(*) FROM janviere_admin.customers
UNION ALL
SELECT 'ADDONS', COUNT(*) FROM janviere_admin.addons
UNION ALL
SELECT 'RENTALS', COUNT(*) FROM janviere_admin.rentals
UNION ALL
SELECT 'PAYMENTS', COUNT(*) FROM janviere_admin.payments
UNION ALL
SELECT 'RENTAL_ADDONS', COUNT(*) FROM janviere_admin.rental_addons;

-- 2. Duplicate business-key checks (each should return 0)
PROMPT === 2. DUPLICATE BUSINESS KEY CHECKS ===
SELECT 'DUP_CATEGORY_NAME' AS check_name, COUNT(*) AS violation_count
FROM (
    SELECT UPPER(TRIM(REPLACE(category_name, CHR(13), '')))
    FROM janviere_admin.vehicle_categories
    GROUP BY UPPER(TRIM(REPLACE(category_name, CHR(13), '')))
    HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'DUP_VEHICLE_SOURCE_CODE', COUNT(*)
FROM (
    SELECT source_code
    FROM janviere_admin.vehicles
    GROUP BY source_code
    HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'DUP_VEHICLE_PLATE', COUNT(*)
FROM (
    SELECT plate_number
    FROM janviere_admin.vehicles
    GROUP BY plate_number
    HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'DUP_VEHICLE_VIN', COUNT(*)
FROM (
    SELECT vin
    FROM janviere_admin.vehicles
    GROUP BY vin
    HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'DUP_CUSTOMER_CODE', COUNT(*)
FROM (
    SELECT customer_code
    FROM janviere_admin.customers
    GROUP BY customer_code
    HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'DUP_RENTAL_CODE', COUNT(*)
FROM (
    SELECT rental_code
    FROM janviere_admin.rentals
    GROUP BY rental_code
    HAVING COUNT(*) > 1
)
UNION ALL
SELECT 'DUP_ADDON_NAME', COUNT(*)
FROM (
    SELECT UPPER(addon_name)
    FROM janviere_admin.addons
    GROUP BY UPPER(addon_name)
    HAVING COUNT(*) > 1
);

-- 3. Orphan / referential integrity checks (each should return 0)
PROMPT === 3. REFERENTIAL INTEGRITY / ORPHAN CHECKS ===
SELECT 'ORPHAN_RENTALS_CUSTOMER' AS check_name, COUNT(*) AS violation_count
FROM janviere_admin.rentals r
WHERE NOT EXISTS (
    SELECT 1 FROM janviere_admin.customers c WHERE c.customer_id = r.customer_id
)
UNION ALL
SELECT 'ORPHAN_RENTALS_VEHICLE', COUNT(*)
FROM janviere_admin.rentals r
WHERE NOT EXISTS (
    SELECT 1 FROM janviere_admin.vehicles v WHERE v.vehicle_id = r.vehicle_id
)
UNION ALL
SELECT 'ORPHAN_PAYMENTS_RENTAL', COUNT(*)
FROM janviere_admin.payments p
WHERE NOT EXISTS (
    SELECT 1 FROM janviere_admin.rentals r WHERE r.rental_id = p.rental_id
)
UNION ALL
SELECT 'ORPHAN_RENTAL_ADDONS_RENTAL', COUNT(*)
FROM janviere_admin.rental_addons ra
WHERE NOT EXISTS (
    SELECT 1 FROM janviere_admin.rentals r WHERE r.rental_id = ra.rental_id
)
UNION ALL
SELECT 'ORPHAN_RENTAL_ADDONS_ADDON', COUNT(*)
FROM janviere_admin.rental_addons ra
WHERE NOT EXISTS (
    SELECT 1 FROM janviere_admin.addons a WHERE a.addon_id = ra.addon_id
);

-- 4. Domain & business-rule checks (each should return 0)
PROMPT === 4. DOMAIN & BUSINESS RULE CHECKS ===
SELECT 'INVALID_RENTAL_DATES' AS check_name, COUNT(*) AS violation_count
FROM janviere_admin.rentals
WHERE expected_return_date <= pickup_date
   OR (actual_return_date IS NOT NULL AND actual_return_date < pickup_date)
UNION ALL
SELECT 'NON_POSITIVE_AMOUNTS', COUNT(*)
FROM janviere_admin.rentals
WHERE daily_rate_applied <= 0
   OR total_amount <= 0
UNION ALL
SELECT 'INVALID_PAYMENT_AMOUNTS', COUNT(*)
FROM janviere_admin.payments
WHERE amount_paid <= 0
UNION ALL
SELECT 'INVALID_ADDON_SUBTOTALS', COUNT(*)
FROM janviere_admin.rental_addons
WHERE quantity <= 0
   OR addon_subtotal <= 0;

-- 5. View row-count check
PROMPT === 5. VIEW ROW COUNTS ===
SELECT 'VW_FLEET_AVAILABILITY' AS view_name, COUNT(*) AS row_count FROM janviere_admin.vw_fleet_availability
UNION ALL
SELECT 'VW_RENTAL_SUMMARY', COUNT(*) FROM janviere_admin.vw_rental_summary
UNION ALL
SELECT 'VW_DISTRICT_REVENUE_SUMMARY', COUNT(*) FROM janviere_admin.vw_district_revenue_summary;