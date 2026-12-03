/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/queries/02_subqueries_views.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
*/

SET DEFINE OFF
SET LINESIZE 160
SET PAGESIZE 100

-- 1. Rentals with total_amount above the overall average rental value (scalar subquery)
PROMPT === 1. ABOVE-AVERAGE RENTALS (SCALAR SUBQUERY) ===
SELECT
    r.rental_code,
    c.customer_code,
    v.source_code AS vehicle_code,
    r.pickup_district,
    r.rental_status,
    r.total_amount
FROM janviere_admin.rentals r
JOIN janviere_admin.customers c
    ON r.customer_id = c.customer_id
JOIN janviere_admin.vehicles v
    ON r.vehicle_id = v.vehicle_id
WHERE r.total_amount > (
    SELECT AVG(r2.total_amount)
    FROM janviere_admin.rentals r2
)
ORDER BY r.total_amount DESC, r.rental_code;

-- 2. Customers who have booked at least one rental with add-ons (IN subquery)
PROMPT === 2. CUSTOMERS WITH ADD-ON RENTALS (IN SUBQUERY) ===
SELECT
    c.customer_code,
    c.full_name,
    c.customer_type,
    c.customer_status
FROM janviere_admin.customers c
WHERE c.customer_id IN (
    SELECT DISTINCT r.customer_id
    FROM janviere_admin.rentals r
    JOIN janviere_admin.rental_addons ra
        ON r.rental_id = ra.rental_id
)
ORDER BY c.customer_code;

-- 3. Vehicles with zero recorded rentals or add-ons (NOT EXISTS subquery)
PROMPT === 3. UNRENTED VEHICLES CHECK (NOT EXISTS SUBQUERY) ===
SELECT
    v.source_code AS vehicle_code,
    v.plate_number,
    v.make || ' ' || v.model AS vehicle_name,
    v.status
FROM janviere_admin.vehicles v
WHERE NOT EXISTS (
    SELECT 1
    FROM janviere_admin.rentals r
    WHERE r.vehicle_id = v.vehicle_id
)
ORDER BY v.source_code;

-- 4. Fleet availability overview via VW_FLEET_AVAILABILITY
PROMPT === 4. VIEW QUERY: VW_FLEET_AVAILABILITY ===
SELECT *
FROM janviere_admin.vw_fleet_availability
ORDER BY 1;

-- 5. Rental summary reporting via VW_RENTAL_SUMMARY (top 20 by amount)
PROMPT === 5. VIEW QUERY: VW_RENTAL_SUMMARY ===
SELECT *
FROM (
    SELECT *
    FROM janviere_admin.vw_rental_summary
    ORDER BY 1 DESC
)
WHERE ROWNUM <= 20;

-- 6. District revenue summary via VW_DISTRICT_REVENUE_SUMMARY (read-only view)
PROMPT === 6. VIEW QUERY: VW_DISTRICT_REVENUE_SUMMARY ===
SELECT *
FROM janviere_admin.vw_district_revenue_summary
ORDER BY 1, 2;