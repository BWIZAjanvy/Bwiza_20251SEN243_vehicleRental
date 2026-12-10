/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/procedures/02_prc_record_payment.sql
  Purpose      : Records a payment for a non-cancelled rental, generates a unique
                 transaction reference, and returns the remaining customer balance.
*/

CREATE OR REPLACE PROCEDURE prc_record_payment (
    p_rental_id         IN  payments.rental_id%TYPE,
    p_amount_paid       IN  payments.amount_paid%TYPE,
    p_payment_method    IN  payments.payment_method%TYPE,
    p_payment_id        OUT payments.payment_id%TYPE,
    p_remaining_balance OUT NUMBER
) IS
    c_status_cancelled  CONSTANT rentals.rental_status%TYPE  := 'CANCELLED';
    c_payment_completed CONSTANT payments.payment_status%TYPE := 'COMPLETED';

    v_customer_id     rentals.customer_id%TYPE;
    v_rental_status   rentals.rental_status%TYPE;
    v_transaction_ref payments.transaction_ref%TYPE;

    e_invalid_input    EXCEPTION;
    e_rental_cancelled EXCEPTION;
BEGIN
    SAVEPOINT sp_record_payment;

    IF p_rental_id IS NULL OR p_rental_id <= 0
       OR p_amount_paid IS NULL OR p_amount_paid <= 0
       OR p_payment_method IS NULL OR TRIM(p_payment_method) IS NULL THEN
        RAISE e_invalid_input;
    END IF;

    SELECT r.customer_id,
           r.rental_status
      INTO v_customer_id,
           v_rental_status
      FROM rentals r
     WHERE r.rental_id = p_rental_id;

    IF v_rental_status = c_status_cancelled THEN
        RAISE e_rental_cancelled;
    END IF;

    v_transaction_ref := 'TXN-' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3');

    INSERT INTO payments (
        rental_id,
        payment_date,
        amount_paid,
        payment_method,
        payment_status,
        transaction_ref
    ) VALUES (
        p_rental_id,
        SYSDATE,
        p_amount_paid,
        TRIM(p_payment_method),
        c_payment_completed,
        v_transaction_ref
    )
    RETURNING payment_id INTO p_payment_id;

    COMMIT;

    p_remaining_balance := fn_get_customer_balance(v_customer_id);
EXCEPTION
    WHEN e_invalid_input THEN
        ROLLBACK TO sp_record_payment;
        RAISE_APPLICATION_ERROR(-20111, 'Valid rental ID, positive amount, and payment method are required.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO sp_record_payment;
        RAISE_APPLICATION_ERROR(-20112, 'Rental record not found for ID ' || p_rental_id || '.');
    WHEN e_rental_cancelled THEN
        ROLLBACK TO sp_record_payment;
        RAISE_APPLICATION_ERROR(-20113, 'Cannot record payment for cancelled rental ID ' || p_rental_id || '.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_record_payment;
        RAISE_APPLICATION_ERROR(-20114, 'Failed to record payment: ' || SQLERRM);
END prc_record_payment;
/