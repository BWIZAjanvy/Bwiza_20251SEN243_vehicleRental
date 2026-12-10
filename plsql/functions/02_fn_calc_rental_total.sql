/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/functions/02_fn_calc_rental_total.sql
  Purpose      : Calculates total rental charge (base days * daily rate + add-on subtotals)
                 for a given rental_id.
*/

CREATE OR REPLACE FUNCTION fn_calc_rental_total (
    p_rental_id IN rentals.rental_id%TYPE
) RETURN rentals.total_amount%TYPE IS
    v_pickup_date        rentals.pickup_date%TYPE;
    v_effective_end_date rentals.actual_return_date%TYPE;
    v_daily_rate         rentals.daily_rate_applied%TYPE;
    v_billable_days      NUMBER;
    v_base_amount        rentals.total_amount%TYPE;
    v_addons_total       rental_addons.addon_subtotal%TYPE;
    v_final_total        rentals.total_amount%TYPE;
    e_invalid_rental_id  EXCEPTION;
BEGIN
    IF p_rental_id IS NULL OR p_rental_id <= 0 THEN
        RAISE e_invalid_rental_id;
    END IF;

    SELECT r.pickup_date,
           NVL(r.actual_return_date, r.expected_return_date),
           r.daily_rate_applied
      INTO v_pickup_date,
           v_effective_end_date,
           v_daily_rate
      FROM rentals r
     WHERE r.rental_id = p_rental_id;

    v_billable_days := fn_calc_rental_days(v_pickup_date, v_effective_end_date);
    v_base_amount   := v_billable_days * v_daily_rate;

    SELECT NVL(SUM(ra.addon_subtotal), 0)
      INTO v_addons_total
      FROM rental_addons ra
     WHERE ra.rental_id = p_rental_id;

    v_final_total := v_base_amount + v_addons_total;
    RETURN v_final_total;
EXCEPTION
    WHEN e_invalid_rental_id THEN
        RAISE_APPLICATION_ERROR(-20010, 'Rental ID must be a positive number.');
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20011, 'Rental record not found for ID ' || p_rental_id || '.');
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20012, 'Multiple rental rows matched ID ' || p_rental_id || '.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20013, 'Error calculating rental total: ' || SQLERRM);
END fn_calc_rental_total;
/