/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/tests/09_cascade_tests.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
 */

SHOW CON_NAME;

-- Case A: ON DELETE CASCADE (fk_rental_addons_rental)
SAVEPOINT sp_cascade;

INSERT INTO rentals (
    rental_code, customer_id, vehicle_id, pickup_district,
    pickup_date, expected_return_date, daily_rate_applied,
    total_amount, rental_status
)
SELECT
    'RNT-CAS-001', MIN(c.customer_id), MIN(v.vehicle_id), 'Kigali',
    DATE '2026-12-05', DATE '2026-12-07', 40,
    80, 'BOOKED'
FROM customers c, vehicles v;

INSERT INTO rental_addons (rental_id, addon_id, quantity, addon_subtotal)
SELECT r.rental_id, a.addon_id, 1, a.daily_fee
FROM rentals r
CROSS JOIN (SELECT addon_id, daily_fee FROM addons WHERE ROWNUM = 1) a
WHERE r.rental_code = 'RNT-CAS-001';

DELETE FROM rentals WHERE rental_code = 'RNT-CAS-001';

SELECT COUNT(*) AS remaining_child_addons
FROM rental_addons ra
JOIN rentals r ON ra.rental_id = r.rental_id
WHERE r.rental_code = 'RNT-CAS-001';

ROLLBACK TO sp_cascade;

-- Case B: ON DELETE SET NULL (fk_vehicles_category)
SAVEPOINT sp_set_null;

INSERT INTO vehicle_categories (category_name, daily_rate, deposit_amount, description)
VALUES ('TEMP_SET_NULL_CAT', 60, 120, 'Temp category');

INSERT INTO vehicles (source_code, category_id, plate_number, vin, make, model, model_year, status)
SELECT 'VEH-TMP-SETNULL', category_id, 'RAA888T', '1HGCM82633A004352', 'Toyota', 'Vitz', 2022, 'AVAILABLE'
FROM vehicle_categories
WHERE category_name = 'TEMP_SET_NULL_CAT';

SELECT source_code, category_id
FROM vehicles
WHERE source_code = 'VEH-TMP-SETNULL';

DELETE FROM vehicle_categories WHERE category_name = 'TEMP_SET_NULL_CAT';

SELECT source_code, category_id
FROM vehicles
WHERE source_code = 'VEH-TMP-SETNULL';

ROLLBACK TO sp_set_null;

-- Case C: NO ACTION (expect ORA-02292 when parent has child rows)
SAVEPOINT sp_no_action;

DELETE FROM customers
WHERE customer_id = (SELECT customer_id FROM rentals WHERE ROWNUM = 1);

ROLLBACK TO sp_no_action;
COMMIT;