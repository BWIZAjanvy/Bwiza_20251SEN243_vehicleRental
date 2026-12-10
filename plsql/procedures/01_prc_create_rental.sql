/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/procedures/01_prc_create_rental.sql
  Purpose      : Validates customer and vehicle availability, fetches daily_rate
                 from vehicle_categories, calculates rental total, creates a new
                 rental row, and updates vehicle status to RENTED.
*/

CREATE OR REPLACE PROCEDURE prc_create_rental (
    p_customer_id          IN  rentals.customer_id%TYPE,
    p_vehicle_id           IN  rentals.vehicle_id%TYPE,
    p_pickup_date          IN  rentals.pickup_date%TYPE,
    p_expected_return_date IN  rentals.expected_return_date%TYPE,
    p_pickup_district      IN  rentals.pickup_district%TYPE DEFAULT 'Kigali',
    p_rental_id            OUT rentals.rental_id%TYPE,
    p_total_amount         OUT rentals.total_amount%TYPE
) IS
    c_status_active  CONSTANT rentals.rental_status%TYPE := 'ACTIVE';
    c_status_rented  CONSTANT vehicles.status%TYPE       := 'RENTED';
    c_available_flag CONSTANT VARCHAR2(1)                := 'Y';

    v_customer_count NUMBER;
    v_daily_rate     vehicle_categories.daily_rate%TYPE;
    v_is_available   VARCHAR2(1);
    v_billable_days  NUMBER;
    v_rental_code    rentals.rental_code%TYPE;
    v_district       rentals.pickup_district%TYPE;

    e_invalid_input  EXCEPTION;
    e_no_customer    EXCEPTION;
    e_no_vehicle     EXCEPTION;
    e_not_available  EXCEPTION;
BEGIN
    SAVEPOINT sp_create_rental;

    IF p_customer_id IS NULL OR p_customer_id <= 0
       OR p_vehicle_id IS NULL OR p_vehicle_id <= 0
       OR p_pickup_date IS NULL OR p_expected_return_date IS NULL THEN
        RAISE e_invalid_input;
    END IF;

    SELECT COUNT(*)
      INTO v_customer_count
      FROM customers c
     WHERE c.customer_id = p_customer_id;

    IF v_customer_count = 0 THEN
        RAISE e_no_customer;
    END IF;

    BEGIN
        SELECT vc.daily_rate
          INTO v_daily_rate
          FROM vehicles v
          JOIN vehicle_categories vc
            ON vc.category_id = v.category_id
         WHERE v.vehicle_id = p_vehicle_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_no_vehicle;
    END;

    v_is_available := fn_is_vehicle_available(
        p_vehicle_id => p_vehicle_id,
        p_start_date => p_pickup_date,
        p_end_date   => p_expected_return_date
    );

    IF v_is_available <> c_available_flag THEN
        RAISE e_not_available;
    END IF;

    v_billable_days := fn_calc_rental_days(p_pickup_date, p_expected_return_date);
    p_total_amount  := v_billable_days * v_daily_rate;
    v_district      := NVL(TRIM(p_pickup_district), 'Kigali');
    v_rental_code   := 'RNT-' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

    INSERT INTO rentals (
        rental_code,
        customer_id,
        vehicle_id,
        pickup_district,
        pickup_date,
        expected_return_date,
        daily_rate_applied,
        total_amount,
        rental_status
    ) VALUES (
        v_rental_code,
        p_customer_id,
        p_vehicle_id,
        v_district,
        p_pickup_date,
        p_expected_return_date,
        v_daily_rate,
        p_total_amount,
        c_status_active
    )
    RETURNING rental_id INTO p_rental_id;

    UPDATE vehicles v
       SET v.status = c_status_rented
     WHERE v.vehicle_id = p_vehicle_id;

    COMMIT;
EXCEPTION
    WHEN e_invalid_input THEN
        ROLLBACK TO sp_create_rental;
        RAISE_APPLICATION_ERROR(-20101, 'Customer ID, vehicle ID, pickup date, and expected return date are required.');
    WHEN e_no_customer THEN
        ROLLBACK TO sp_create_rental;
        RAISE_APPLICATION_ERROR(-20102, 'Customer not found for ID ' || p_customer_id || '.');
    WHEN e_no_vehicle THEN
        ROLLBACK TO sp_create_rental;
        RAISE_APPLICATION_ERROR(-20103, 'Vehicle not found for ID ' || p_vehicle_id || '.');
    WHEN e_not_available THEN
        ROLLBACK TO sp_create_rental;
        RAISE_APPLICATION_ERROR(-20104, 'Vehicle ID ' || p_vehicle_id || ' is not available for the selected dates.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_create_rental;
        RAISE_APPLICATION_ERROR(-20105, 'Failed to create rental: ' || SQLERRM);
END prc_create_rental;
/