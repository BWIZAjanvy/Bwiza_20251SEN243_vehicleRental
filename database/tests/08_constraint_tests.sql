/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/tests/08_constraint_tests.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
 */

SHOW CON_NAME;
SELECT USER AS current_user FROM dual;

-- 1. Verify all constraints are ENABLED and VALIDATED
SELECT constraint_name,
       constraint_type,
       table_name,
       status,
       validated
FROM user_constraints
WHERE table_name IN (
    'VEHICLE_CATEGORIES', 'VEHICLES', 'CUSTOMERS',
    'RENTALS', 'PAYMENTS', 'ADDONS', 'RENTAL_ADDONS'
)
ORDER BY table_name, constraint_type, constraint_name;

-- 2. PRIMARY KEY violation test (expect ORA-00001 on pk_addons)
INSERT INTO addons (addon_id, addon_name, daily_fee, is_active, description)
SELECT MIN(addon_id), 'Duplicate PK Test', 10, 'Y', 'PK violation test'
FROM addons;

-- 3. UNIQUE constraint violation test (expect ORA-00001 on uq_addons_name)
INSERT INTO addons (addon_name, daily_fee, is_active, description)
SELECT addon_name, 10, 'Y', 'Unique violation test'
FROM addons
WHERE ROWNUM = 1;

-- 4. FOREIGN KEY violation test (expect ORA-02291 on fk_rentals_customer)
INSERT INTO rentals (
    rental_code, customer_id, vehicle_id, pickup_district,
    pickup_date, expected_return_date, daily_rate_applied,
    total_amount, rental_status
)
SELECT
    'RNT-TEST-FK-999', 999999, MIN(vehicle_id), 'Kigali',
    DATE '2026-12-01', DATE '2026-12-03', 50,
    100, 'BOOKED'
FROM vehicles;

-- 5. CHECK constraint violation test (expect ORA-02290 on ck_rentals_total_amount)
INSERT INTO rentals (
    rental_code, customer_id, vehicle_id, pickup_district,
    pickup_date, expected_return_date, daily_rate_applied,
    total_amount, rental_status
)
SELECT
    'RNT-TEST-CK-999', MIN(c.customer_id), MIN(v.vehicle_id), 'Kigali',
    DATE '2026-12-01', DATE '2026-12-03', 50,
    -10, 'BOOKED'
FROM customers c, vehicles v;

-- 6. NOT NULL constraint violation test (expect ORA-01400)
INSERT INTO customers (customer_code, full_name, customer_type, customer_status)
VALUES (NULL, 'Missing Code Customer', 'Individual', 'ACTIVE');

ROLLBACK;