/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/procedures/03_prc_complete_rental.sql
  Purpose      : Completes an active or late rental, recalculates total_amount
                 using fn_calc_rental_total, and marks the vehicle AVAILABLE.
*/

CREATE OR REPLACE PROCEDURE prc_complete_rental (
    p_rental_id          IN  rentals.rental_id%TYPE,
    p_actual_return_date IN  rentals.actual_return_date%TYPE,
    p_final_total        OUT rentals.total_amount%TYPE
) IS
    c_status_completed CONSTANT rentals.rental_status%TYPE := 'COMPLETED';
    c_status_cancelled CONSTANT rentals.rental_status%TYPE := 'CANCELLED';
    c_status_available CONSTANT vehicles.status%TYPE       := 'AVAILABLE';

    v_vehicle_id    rentals.vehicle_id%TYPE;
    v_rental_status rentals.rental_status%TYPE;

    e_invalid_input    EXCEPTION;
    e_invalid_state    EXCEPTION;
BEGIN
    SAVEPOINT sp_complete_rental;

    IF p_rental_id IS NULL OR p_rental_id <= 0
       OR p_actual_return_date IS NULL THEN
        RAISE e_invalid_input;
    END IF;

    SELECT r.vehicle_id,
           r.rental_status
      INTO v_vehicle_id,
           v_rental_status
      FROM rentals r
     WHERE r.rental_id = p_rental_id;

    IF v_rental_status IN (c_status_completed, c_status_cancelled) THEN
        RAISE e_invalid_state;
    END IF;

    UPDATE rentals r
       SET r.actual_return_date = p_actual_return_date,
           r.rental_status      = c_status_completed
     WHERE r.rental_id = p_rental_id;

    p_final_total := fn_calc_rental_total(p_rental_id);

    UPDATE rentals r
       SET r.total_amount = p_final_total
     WHERE r.rental_id = p_rental_id;

    UPDATE vehicles v
       SET v.status = c_status_available
     WHERE v.vehicle_id = v_vehicle_id;

    COMMIT;
EXCEPTION
    WHEN e_invalid_input THEN
        ROLLBACK TO sp_complete_rental;
        RAISE_APPLICATION_ERROR(-20121, 'Valid rental ID and actual return date are required.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_complete_rental;
        RAISE_APPLICATION_ERROR(-20122, 'Rental record not found for ID ' || p_rental_id || '.');
    WHEN e_invalid_state THEN
        ROLLBACK TO sp_complete_rental;
        RAISE_APPLICATION_ERROR(-20123, 'Rental ID ' || p_rental_id || ' is already completed or cancelled.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_complete_rental;
        RAISE_APPLICATION_ERROR(-20124, 'Failed to complete rental: ' || SQLERRM);
END prc_complete_rental;
/