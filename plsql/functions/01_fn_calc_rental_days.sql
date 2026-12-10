/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/functions/01_fn_calc_rental_days.sql
  Purpose      : Calculates billable rental days between pickup and return dates
                 (minimum 1 billable day).
*/

CREATE OR REPLACE FUNCTION fn_calc_rental_days (
    p_pickup_date IN rentals.pickup_date%TYPE,
    p_return_date IN rentals.expected_return_date%TYPE
) RETURN NUMBER IS
    c_min_days CONSTANT NUMBER := 1;
    v_raw_days NUMBER;
    e_null_date    EXCEPTION;
    e_invalid_span EXCEPTION;
BEGIN
    IF p_pickup_date IS NULL OR p_return_date IS NULL THEN
        RAISE e_null_date;
    END IF;

    IF TRUNC(p_return_date) < TRUNC(p_pickup_date) THEN
        RAISE e_invalid_span;
    END IF;

    v_raw_days := TRUNC(p_return_date) - TRUNC(p_pickup_date);
    RETURN GREATEST(c_min_days, v_raw_days);
EXCEPTION
    WHEN e_null_date THEN
        RAISE_APPLICATION_ERROR(-20001, 'Pickup date and return date must both be provided.');
    WHEN e_invalid_span THEN
        RAISE_APPLICATION_ERROR(-20002, 'Return date cannot be earlier than pickup date.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20003, 'Invalid date value supplied to rental day calculation.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20004, 'Unable to calculate rental days: ' || SQLERRM);
END fn_calc_rental_days;
/