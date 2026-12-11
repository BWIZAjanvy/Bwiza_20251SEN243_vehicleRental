-- ============================================================================
-- Name         : Bwiza Janviere
-- Student ID   : 20251SEN243
-- Group        : Group D
-- Project Name : Enterprise Vehicle Rental and Fleet Management System
-- File         : plsql/tests/test_plsql.sql
-- ============================================================================

SET SERVEROUTPUT ON
SET DEFINE OFF
SET LINESIZE 200
SET PAGESIZE 100
COLUMN object_name FORMAT A30

PROMPT === 0. VERIFY PDB & CURRENT USER ===
SHOW CON_NAME
SHOW USER

PROMPT === 1. VERIFY ALL 8 PL/SQL OBJECTS IN JANVIERE_ADMIN ARE VALID ===
SELECT object_name, object_type, status
  FROM all_objects
 WHERE owner = 'JANVIERE_ADMIN'
   AND object_type IN ('FUNCTION', 'PROCEDURE')
 ORDER BY object_type, object_name;

SELECT name, type, line, position, text
  FROM all_errors
 WHERE owner = 'JANVIERE_ADMIN'
 ORDER BY name, line;

PROMPT === 2. TEST FUNCTIONS (DAYS, TOTAL, AVAILABILITY, BALANCE) ===
DECLARE
    v_days       NUMBER;
    v_total      NUMBER;
    v_available  VARCHAR2(1);
    v_balance    NUMBER;
    v_rental_id  janviere_admin.rentals.rental_id%TYPE;
BEGIN
    SELECT MAX(rental_id) INTO v_rental_id FROM janviere_admin.rentals;

    v_days := janviere_admin.fn_calc_rental_days(DATE '2027-08-01', DATE '2027-08-04');
    DBMS_OUTPUT.PUT_LINE('fn_calc_rental_days (Aug 1 -> Aug 4): ' || v_days);

    v_total := janviere_admin.fn_calc_rental_total(v_rental_id);
    DBMS_OUTPUT.PUT_LINE('fn_calc_rental_total (rental_id ' || v_rental_id || '): ' || v_total);

    v_available := janviere_admin.fn_is_vehicle_available(1, DATE '2027-10-01', DATE '2027-10-05');
    DBMS_OUTPUT.PUT_LINE('fn_is_vehicle_available (veh 1, Oct 1-5): ' || v_available);

    v_balance := janviere_admin.fn_get_customer_balance(1);
    DBMS_OUTPUT.PUT_LINE('fn_get_customer_balance (cust 1): ' || v_balance);
END;
/

PROMPT === 3. TEST END-TO-END RENTAL LIFECYCLE (CREATE -> PAY -> COMPLETE) ===
DECLARE
    v_rental_id         rentals.rental_id%TYPE;
    v_total_amount      rentals.total_amount%TYPE;
    v_payment_id        payments.payment_id%TYPE;
    v_remaining_balance NUMBER;
    v_final_total       rentals.total_amount%TYPE;
BEGIN
    prc_create_rental(
        p_customer_id          => 1,
        p_vehicle_id           => 1,
        p_pickup_date          => DATE '2027-10-01',
        p_expected_return_date => DATE '2027-10-04',
        p_pickup_district      => 'Kigali',
        p_rental_id            => v_rental_id,
        p_total_amount         => v_total_amount
    );
    DBMS_OUTPUT.PUT_LINE('Created rental_id=' || v_rental_id || ', total=' || v_total_amount);

    prc_record_payment(
        p_rental_id         => v_rental_id,
        p_amount_paid       => 50,
        p_payment_method    => 'MOBILE_MONEY',
        p_payment_id        => v_payment_id,
        p_remaining_balance => v_remaining_balance
    );
    DBMS_OUTPUT.PUT_LINE('Recorded payment_id=' || v_payment_id || ', remaining_balance=' || v_remaining_balance);

    prc_complete_rental(
        p_rental_id          => v_rental_id,
        p_actual_return_date => DATE '2027-10-04',
        p_final_total        => v_final_total
    );
    DBMS_OUTPUT.PUT_LINE('Completed rental_id=' || v_rental_id || ', final_total=' || v_final_total);
END;
/

PROMPT === 4. TEST CANCELLATION FLOW (CREATE -> CANCEL) ===
DECLARE
    v_rental_id     rentals.rental_id%TYPE;
    v_total_amount  rentals.total_amount%TYPE;
    v_rental_status rentals.rental_status%TYPE;
BEGIN
    prc_create_rental(
        p_customer_id          => 1,
        p_vehicle_id           => 1,
        p_pickup_date          => DATE '2027-11-01',
        p_expected_return_date => DATE '2027-11-03',
        p_pickup_district      => 'Gasabo',
        p_rental_id            => v_rental_id,
        p_total_amount         => v_total_amount
    );
    DBMS_OUTPUT.PUT_LINE('Created rental_id=' || v_rental_id || ', total=' || v_total_amount);

    prc_cancel_rental(
        p_rental_id     => v_rental_id,
        p_rental_status => v_rental_status
    );
    DBMS_OUTPUT.PUT_LINE('Cancelled rental_id=' || v_rental_id || ', status=' || v_rental_status);
END;
/

PROMPT === 5. CHECK FINAL VEHICLE STATUS ===
SELECT vehicle_id, status
  FROM vehicles
 WHERE vehicle_id = 1;