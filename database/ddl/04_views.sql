/*
 * Student Name : Bwiza Janviere
 * Student ID   : 20251SEN243
 * Group        : D
 * Project Name : Enterprise Vehicle Rental and Fleet Management System
 * Script       : database/ddl/04_views.sql
 * Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
 */

-- 1. Fleet Inventory & Category Overview
CREATE OR REPLACE VIEW vw_fleet_availability AS
SELECT
    v.vehicle_id,
    v.source_code,
    v.plate_number,
    v.vin,
    v.make,
    v.model,
    v.model_year,
    v.mileage_km,
    v.status AS vehicle_status,
    vc.category_id,
    vc.category_name,
    vc.daily_rate AS category_daily_rate,
    vc.deposit_amount
FROM vehicles v
LEFT JOIN vehicle_categories vc
    ON v.category_id = vc.category_id;

-- 2. Rental Contract Summary (Customer, Vehicle, Add-ons & Payments)
CREATE OR REPLACE VIEW vw_rental_summary AS
SELECT
    r.rental_id,
    r.rental_code,
    c.customer_id,
    c.customer_code,
    c.full_name AS customer_name,
    c.customer_type,
    v.vehicle_id,
    v.source_code AS vehicle_code,
    v.make || ' ' || v.model AS vehicle_name,
    v.plate_number,
    r.pickup_district,
    r.pickup_date,
    r.expected_return_date,
    r.actual_return_date,
    r.daily_rate_applied,
    r.total_amount AS rental_total_amount,
    r.rental_status,
    COALESCE(ra_agg.addon_count, 0) AS addon_line_count,
    COALESCE(ra_agg.addons_total, 0) AS addons_total_amount,
    COALESCE(p_agg.total_paid, 0) AS total_paid_amount,
    (r.total_amount - COALESCE(p_agg.total_paid, 0)) AS balance_due
FROM rentals r
JOIN customers c
    ON r.customer_id = c.customer_id
JOIN vehicles v
    ON r.vehicle_id = v.vehicle_id
LEFT JOIN (
    SELECT
        rental_id,
        COUNT(*) AS addon_count,
        SUM(addon_subtotal) AS addons_total
    FROM rental_addons
    GROUP BY rental_id
) ra_agg
    ON r.rental_id = ra_agg.rental_id
LEFT JOIN (
    SELECT
        rental_id,
        SUM(CASE WHEN payment_status = 'COMPLETED' THEN amount_paid ELSE 0 END) AS total_paid
    FROM payments
    GROUP BY rental_id
) p_agg
    ON r.rental_id = p_agg.rental_id;

-- 3. Revenue & District Performance Summary
CREATE OR REPLACE VIEW vw_district_revenue_summary AS
SELECT
    r.pickup_district,
    r.rental_status,
    COUNT(DISTINCT r.rental_id) AS total_rentals,
    SUM(r.total_amount) AS gross_rental_revenue,
    COALESCE(SUM(p.amount_paid), 0) AS collected_payments
FROM rentals r
LEFT JOIN payments p
    ON r.rental_id = p.rental_id
   AND p.payment_status = 'COMPLETED'
GROUP BY
    r.pickup_district,
    r.rental_status;