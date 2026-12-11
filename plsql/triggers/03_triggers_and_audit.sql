/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental & Fleet Management System (Phase VI)
*/
SET DEFINE OFF
ALTER SESSION SET CURRENT_SCHEMA = janviere_admin;

-- Autonomous logging helper so DENIED attempts persist even when DML is rolled back
CREATE OR REPLACE PROCEDURE prc_log_audit_event (
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2,
    p_status     IN VARCHAR2,
    p_details    IN VARCHAR2
) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO rental_audit_log (
        db_user,
        event_time,
        table_name,
        operation,
        status,
        details
    ) VALUES (
        USER,
        SYSTIMESTAMP,
        UPPER(p_table_name),
        UPPER(p_operation),
        UPPER(p_status),
        SUBSTR(p_details, 1, 400)
    );
    COMMIT;
END prc_log_audit_event;
/
SHOW ERRORS

-- Simple trigger 1: Protects VEHICLES against INSERT/UPDATE/DELETE on restricted days
CREATE OR REPLACE TRIGGER trg_vehicles_schedule_guard
BEFORE INSERT OR UPDATE OR DELETE ON vehicles
FOR EACH ROW
DECLARE
    v_op      VARCHAR2(10);
    v_blocked VARCHAR2(1);
    v_msg     VARCHAR2(300);
BEGIN
    IF INSERTING THEN
        v_op := 'INSERT';
    ELSIF UPDATING THEN
        v_op := 'UPDATE';
    ELSE
        v_op := 'DELETE';
    END IF;

    v_blocked := fn_is_restricted_day(SYSDATE);
    v_msg := v_op || ' on VEHICLES on ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (DY)');

    IF v_blocked = 'Y' THEN
        prc_log_audit_event('VEHICLES', v_op, 'DENIED', v_msg || ' - Weekday or upcoming-month holiday restriction.');
        RAISE_APPLICATION_ERROR(-20201, 'Access Denied: Employees cannot ' || v_op || ' on VEHICLES on weekdays or upcoming-month public holidays.');
    ELSE
        prc_log_audit_event('VEHICLES', v_op, 'ALLOWED', v_msg || ' - Permitted.');
    END IF;
END trg_vehicles_schedule_guard;
/
SHOW ERRORS

-- Simple trigger 2: Protects PAYMENTS against INSERT/UPDATE/DELETE on restricted days
CREATE OR REPLACE TRIGGER trg_payments_schedule_guard
BEFORE INSERT OR UPDATE OR DELETE ON payments
FOR EACH ROW
DECLARE
    v_op      VARCHAR2(10);
    v_blocked VARCHAR2(1);
    v_msg     VARCHAR2(300);
BEGIN
    IF INSERTING THEN
        v_op := 'INSERT';
    ELSIF UPDATING THEN
        v_op := 'UPDATE';
    ELSE
        v_op := 'DELETE';
    END IF;

    v_blocked := fn_is_restricted_day(SYSDATE);
    v_msg := v_op || ' on PAYMENTS on ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (DY)');

    IF v_blocked = 'Y' THEN
        prc_log_audit_event('PAYMENTS', v_op, 'DENIED', v_msg || ' - Weekday or upcoming-month holiday restriction.');
        RAISE_APPLICATION_ERROR(-20202, 'Access Denied: Employees cannot ' || v_op || ' on PAYMENTS on weekdays or upcoming-month public holidays.');
    ELSE
        prc_log_audit_event('PAYMENTS', v_op, 'ALLOWED', v_msg || ' - Permitted.');
    END IF;
END trg_payments_schedule_guard;
/
SHOW ERRORS

-- Compound trigger: Protects RENTALS across statement and row timings without mutating-table errors
CREATE OR REPLACE TRIGGER trg_rentals_compound_guard
FOR INSERT OR UPDATE OR DELETE ON rentals
COMPOUND TRIGGER
    g_op        VARCHAR2(10);
    g_row_count NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            g_op := 'INSERT';
        ELSIF UPDATING THEN
            g_op := 'UPDATE';
        ELSE
            g_op := 'DELETE';
        END IF;
        g_row_count := 0;
    END BEFORE STATEMENT;

    BEFORE EACH ROW IS
        v_blocked VARCHAR2(1);
        v_msg     VARCHAR2(300);
    BEGIN
        g_row_count := g_row_count + 1;
        v_blocked := fn_is_restricted_day(SYSDATE);
        v_msg := g_op || ' on RENTALS (row #' || g_row_count || ') on ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD (DY)');

        IF v_blocked = 'Y' THEN
            prc_log_audit_event('RENTALS', g_op, 'DENIED', v_msg || ' - Weekday or upcoming-month holiday restriction.');
            RAISE_APPLICATION_ERROR(-20203, 'Access Denied: Employees cannot ' || g_op || ' on RENTALS on weekdays or upcoming-month public holidays.');
        END IF;
    END BEFORE EACH ROW;

    AFTER EACH ROW IS
    BEGIN
        prc_log_audit_event('RENTALS', g_op, 'ALLOWED', g_op || ' on RENTALS (row #' || g_row_count || ') permitted.');
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        NULL;
    END AFTER STATEMENT;
END trg_rentals_compound_guard;
/
SHOW ERRORS