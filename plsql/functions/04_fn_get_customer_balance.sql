/*
  Student Name : Bwiza Janviere
  Student ID   : 20251SEN243
  Group        : D
  Project Name : Enterprise Vehicle Rental and Fleet Management System
  File         : plsql/functions/04_fn_get_customer_balance.sql
  Purpose      : Returns total unpaid balance for a customer across non-cancelled rentals.
*/

CREATE OR REPLACE FUNCTION fn_get_customer_balance (
    p_customer_id IN customers.customer_id%TYPE
) RETURN NUMBER IS
    c_status_cancelled CONSTANT rentals.rental_status%TYPE := 'CANCELLED';
    c_payment_status   CONSTANT payments.payment_status%TYPE := 'COMPLETED';
    v_customer_exists  NUMBER;
    v_total_billed     NUMBER;
    v_total_paid       NUMBER;
    e_invalid_customer EXCEPTION;
    e_customer_missing EXCEPTION;
BEGIN
    IF p_customer_id IS NULL OR p_customer_id <= 0 THEN
        RAISE e_invalid_customer;
    END IF;

    SELECT COUNT(*)
      INTO v_customer_exists
      FROM customers c
     WHERE c.customer_id = p_customer_id;

    IF v_customer_exists = 0 THEN
        RAISE e_customer_missing;
    END IF;

    SELECT NVL(SUM(r.total_amount), 0)
      INTO v_total_billed
      FROM rentals r
     WHERE r.customer_id = p_customer_id
       AND r.rental_status <> c_status_cancelled;

    SELECT NVL(SUM(p.amount_paid), 0)
      INTO v_total_paid
      FROM payments p
      JOIN rentals r ON r.rental_id = p.rental_id
     WHERE r.customer_id = p_customer_id
       AND r.rental_status <> c_status_cancelled
       AND p.payment_status = c_payment_status;

    RETURN v_total_billed - v_total_paid;
EXCEPTION
    WHEN e_invalid_customer THEN
        RAISE_APPLICATION_ERROR(-20030, 'Customer ID must be a positive number.');
    WHEN e_customer_missing THEN
        RAISE_APPLICATION_ERROR(-20031, 'Customer not found for ID ' || p_customer_id || '.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20032, 'Error retrieving customer balance: ' || SQLERRM);
END fn_get_customer_balance;
/