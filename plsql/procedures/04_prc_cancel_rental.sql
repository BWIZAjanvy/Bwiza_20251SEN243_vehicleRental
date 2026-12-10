/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/procedures/04_prc_cancel_rental.sql
  Purpose      : Cancels an active rental, sets total_amount to 0, and releases
                 the assigned vehicle back to AVAILABLE status.
*/

CREATE OR REPLACE PROCEDURE prc_cancel_rental (
    p_rental_id     IN  rentals.rental_id%TYPE,
    p_rental_status OUT rentals.rental_status%TYPE
) IS
    c_status_cancelled CONSTANT rentals.rental_status%TYPE := 'CANCELLED';
    c_status_completed CONSTANT rentals.rental_status%TYPE := 'COMPLETED';
    c_status_available CONSTANT vehicles.status%TYPE       := 'AVAILABLE';
    c_zero_amount      CONSTANT rentals.total_amount%TYPE  := 0;

    v_vehicle_id      rentals.vehicle_id%TYPE;
    v_current_status  rentals.rental_status%TYPE;

    e_invalid_rental  EXCEPTION;
    e_cannot_cancel   EXCEPTION;
BEGIN
    SAVEPOINT sp_cancel_rental;

    IF p_rental_id IS NULL OR p_rental_id <= 0 THEN
        RAISE e_invalid_rental;
    END IF;

    SELECT r.vehicle_id,
           r.rental_status
      INTO v_vehicle_id,
           v_current_status
      FROM rentals r
     WHERE r.rental_id = p_rental_id;

    IF v_current_status IN (c_status_cancelled, c_status_completed) THEN
        RAISE e_cannot_cancel;
    END IF;

    UPDATE rentals r
       SET r.rental_status = c_status_cancelled,
           r.total_amount  = c_zero_amount
     WHERE r.rental_id = p_rental_id;

    UPDATE vehicles v
       SET v.status = c_status_available
     WHERE v.vehicle_id = v_vehicle_id;

    p_rental_status := c_status_cancelled;

    COMMIT;
EXCEPTION
    WHEN e_invalid_rental THEN
        ROLLBACK TO sp_cancel_rental;
        RAISE_APPLICATION_ERROR(-20131, 'Rental ID must be a positive number.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_cancel_rental;
        RAISE_APPLICATION_ERROR(-20132, 'Rental record not found for ID ' || p_rental_id || '.');
    WHEN e_cannot_cancel THEN
        ROLLBACK TO sp_cancel_rental;
        RAISE_APPLICATION_ERROR(-20133, 'Rental ID ' || p_rental_id || ' cannot be cancelled in its current state.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_cancel_rental;
        RAISE_APPLICATION_ERROR(-20134, 'Failed to cancel rental: ' || SQLERRM);
END prc_cancel_rental;
/