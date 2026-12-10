/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/functions/03_fn_is_vehicle_available.sql
  Purpose      : Checks whether a vehicle is available for booking during a requested
                 date range ('Y' = available, 'N' = unavailable).
*/

CREATE OR REPLACE FUNCTION fn_is_vehicle_available (
    p_vehicle_id IN vehicles.vehicle_id%TYPE,
    p_start_date IN rentals.pickup_date%TYPE,
    p_end_date   IN rentals.expected_return_date%TYPE
) RETURN VARCHAR2 IS
    c_available_status CONSTANT vehicles.status%TYPE := 'AVAILABLE';
    c_status_active    CONSTANT rentals.rental_status%TYPE := 'ACTIVE';
    c_status_late      CONSTANT rentals.rental_status%TYPE := 'LATE_RETURN';
    v_vehicle_status   vehicles.status%TYPE;
    v_overlap_count    NUMBER;
    e_invalid_vehicle  EXCEPTION;
    e_invalid_dates    EXCEPTION;
BEGIN
    IF p_vehicle_id IS NULL OR p_vehicle_id <= 0 THEN
        RAISE e_invalid_vehicle;
    END IF;

    IF p_start_date IS NULL OR p_end_date IS NULL
       OR TRUNC(p_end_date) < TRUNC(p_start_date) THEN
        RAISE e_invalid_dates;
    END IF;

    SELECT v.status
      INTO v_vehicle_status
      FROM vehicles v
     WHERE v.vehicle_id = p_vehicle_id;

    IF v_vehicle_status <> c_available_status THEN
        RETURN 'N';
    END IF;

    SELECT COUNT(*)
      INTO v_overlap_count
      FROM rentals r
     WHERE r.vehicle_id = p_vehicle_id
       AND r.rental_status IN (c_status_active, c_status_late)
       AND TRUNC(r.pickup_date) <= TRUNC(p_end_date)
       AND TRUNC(NVL(r.actual_return_date, r.expected_return_date)) >= TRUNC(p_start_date);

    IF v_overlap_count > 0 THEN
        RETURN 'N';
    END IF;

    RETURN 'Y';
EXCEPTION
    WHEN e_invalid_vehicle THEN
        RAISE_APPLICATION_ERROR(-20020, 'Vehicle ID must be a positive number.');
    WHEN e_invalid_dates THEN
        RAISE_APPLICATION_ERROR(-20021, 'Invalid booking start or end date provided.');
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20022, 'Vehicle not found for ID ' || p_vehicle_id || '.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20023, 'Error checking vehicle availability: ' || SQLERRM);
END fn_is_vehicle_available;
/