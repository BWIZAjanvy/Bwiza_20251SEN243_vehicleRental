/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/queries/01_joins_aggregations.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
*/

SET DEFINE OFF
SET LINESIZE 160
SET PAGESIZE 100

COLUMN pickup_district FORMAT A18
COLUMN vehicle_name    FORMAT A28
COLUMN customer_code   FORMAT A14
COLUMN full_name       FORMAT A24
COLUMN addon_name      FORMAT A22

-- 1. Revenue and rental volume by pickup district and rental status
PROMPT === 1. REVENUE & RENTALS BY DISTRICT AND STATUS ===
SELECT
    r.pickup_district,
    r.rental_status,
    COUNT(r.rental_id) AS rental_count,
    SUM(r.total_amount) AS gross_rental_total,
    COALESCE(SUM(CASE WHEN p.payment_status = 'COMPLETED' THEN p.amount_paid END), 0) AS collected_amount,
    ROUND(AVG(r.total_amount), 2) AS avg_rental_amount
FROM janviere_admin.rentals r
LEFT JOIN janviere_admin.payments p
    ON r.rental_id = p.rental_id
GROUP BY
    r.pickup_district,
    r.rental_status
ORDER BY
    r.pickup_district,
    gross_rental_total DESC;

-- 2. Fleet utilization and total earnings per vehicle and category
PROMPT === 2. FLEET UTILIZATION & EARNINGS BY VEHICLE ===
SELECT
    v.source_code AS vehicle_code,
    v.plate_number,
    vc.category_name,
    v.make || ' ' || v.model AS vehicle_name,
    v.status AS fleet_status,
    COUNT(r.rental_id) AS total_rentals,
    COALESCE(SUM(r.total_amount), 0) AS total_rental_revenue
FROM janviere_admin.vehicles v
JOIN janviere_admin.vehicle_categories vc
    ON v.category_id = vc.category_id
LEFT JOIN janviere_admin.rentals r
    ON v.vehicle_id = r.vehicle_id
GROUP BY
    v.source_code,
    v.plate_number,
    vc.category_name,
    v.make,
    v.model,
    v.status
ORDER BY
    total_rental_revenue DESC,
    v.source_code;

-- 3. Top spending customers by customer type (with HAVING filter)
PROMPT === 3. TOP CUSTOMERS BY SPEND ===
SELECT
    c.customer_code,
    c.full_name,
    c.customer_type,
    COUNT(DISTINCT r.rental_id) AS rentals_count,
    COALESCE(SUM(p.amount_paid), 0) AS total_paid
FROM janviere_admin.customers c
JOIN janviere_admin.rentals r
    ON c.customer_id = r.customer_id
LEFT JOIN janviere_admin.payments p
    ON r.rental_id = p.rental_id
   AND p.payment_status = 'COMPLETED'
GROUP BY
    c.customer_code,
    c.full_name,
    c.customer_type
HAVING COUNT(DISTINCT r.rental_id) >= 2
ORDER BY
    total_paid DESC,
    rentals_count DESC;

-- 4. Add-on popularity and add-on revenue breakdown
PROMPT === 4. ADD-ON USAGE & REVENUE ===
SELECT
    a.addon_name,
    a.daily_fee,
    COUNT(ra.rental_id) AS times_selected,
    COALESCE(SUM(ra.quantity), 0) AS total_units,
    COALESCE(SUM(ra.addon_subtotal), 0) AS total_addon_revenue
FROM janviere_admin.addons a
LEFT JOIN janviere_admin.rental_addons ra
    ON a.addon_id = ra.addon_id
GROUP BY
    a.addon_name,
    a.daily_fee
ORDER BY
    total_addon_revenue DESC,
    a.addon_name;

-- 5. Payment totals by payment method and pickup district
PROMPT === 5. COMPLETED PAYMENTS BY METHOD & DISTRICT ===
SELECT
    p.payment_method,
    r.pickup_district,
    COUNT(p.payment_id) AS payment_count,
    SUM(p.amount_paid) AS total_collected
FROM janviere_admin.payments p
JOIN janviere_admin.rentals r
    ON p.rental_id = r.rental_id
WHERE p.payment_status = 'COMPLETED'
GROUP BY
    p.payment_method,
    r.pickup_district
ORDER BY
    p.payment_method,
    total_collected DESC;