/*
  Name:        Bwiza Janviere
  Student ID:  20251SEN243
  Group:       INSY 8311 (Phase V - PL/SQL Development)
  Project:     Vehicle Rental Management System
*/

ALTER SESSION SET CURRENT_SCHEMA = janviere_admin;

CREATE OR REPLACE PACKAGE pkg_rental_ops AS
    FUNCTION fn_is_valid_days (
        p_start_date IN DATE,
        p_end_date   IN DATE
    ) RETURN VARCHAR2;

    PROCEDURE prc_bulk_adjust_category_rates (
        p_category_id   IN  NUMBER,
        p_pct_increase  IN  NUMBER,
        p_rows_updated  OUT NUMBER,
        p_status_msg    OUT VARCHAR2
    );
END pkg_rental_ops;
/
SHOW ERRORS

CREATE OR REPLACE PACKAGE BODY pkg_rental_ops AS
    e_invalid_input EXCEPTION;
    e_no_rows_found EXCEPTION;

    -- Private helper function hidden from outside callers
    FUNCTION fn_calc_new_rate (
        p_current_rate IN NUMBER,
        p_pct_increase IN NUMBER
    ) RETURN NUMBER IS
    BEGIN
        RETURN ROUND(p_current_rate * (1 + (p_pct_increase / 100)), 2);
    END fn_calc_new_rate;

    FUNCTION fn_is_valid_days (
        p_start_date IN DATE,
        p_end_date   IN DATE
    ) RETURN VARCHAR2 IS
    BEGIN
        IF p_start_date IS NULL OR p_end_date IS NULL OR p_end_date <= p_start_date THEN
            RETURN 'N';
        END IF;
        RETURN 'Y';
    END fn_is_valid_days;

    PROCEDURE prc_bulk_adjust_category_rates (
        p_category_id   IN  NUMBER,
        p_pct_increase  IN  NUMBER,
        p_rows_updated  OUT NUMBER,
        p_status_msg    OUT VARCHAR2
    ) IS
        -- Explicit cursor selecting category rates to adjust
        CURSOR c_categories IS
            SELECT category_id, daily_rate
              FROM vehicle_categories
             WHERE category_id = p_category_id
               FOR UPDATE;

        TYPE t_id_tab   IS TABLE OF vehicle_categories.category_id%TYPE;
        TYPE t_rate_tab IS TABLE OF vehicle_categories.daily_rate%TYPE;

        v_ids       t_id_tab;
        v_rates     t_rate_tab;
        v_new_rates t_rate_tab := t_rate_tab();
        v_avail_cnt NUMBER := 0;
    BEGIN
        p_rows_updated := 0;

        IF p_category_id IS NULL OR p_pct_increase IS NULL OR p_pct_increase < -50 OR p_pct_increase > 200 THEN
            RAISE e_invalid_input;
        END IF;

        OPEN c_categories;
        FETCH c_categories BULK COLLECT INTO v_ids, v_rates;
        CLOSE c_categories;

        IF v_ids.COUNT = 0 THEN
            RAISE e_no_rows_found;
        END IF;

        v_new_rates.EXTEND(v_ids.COUNT);
        FOR i IN 1 .. v_ids.COUNT LOOP
            v_new_rates(i) := fn_calc_new_rate(v_rates(i), p_pct_increase);
        END LOOP;

        FORALL i IN 1 .. v_ids.COUNT
            UPDATE vehicle_categories
               SET daily_rate = v_new_rates(i)
             WHERE category_id = v_ids(i);

        p_rows_updated := SQL%ROWCOUNT;

        SELECT COUNT(*)
          INTO v_avail_cnt
          FROM vehicles
         WHERE category_id = p_category_id
           AND status = 'AVAILABLE';

        p_status_msg := 'Updated ' || p_rows_updated || ' category rate(s) (' || v_avail_cnt || ' AVAILABLE vehicle(s) in category).';
    EXCEPTION
        WHEN e_invalid_input THEN
            IF c_categories%ISOPEN THEN
                CLOSE c_categories;
            END IF;
            p_status_msg := 'Error: Category ID is required and percentage adjustment must be between -50% and 200%.';
            RAISE_APPLICATION_ERROR(-20101, p_status_msg);
        WHEN e_no_rows_found THEN
            IF c_categories%ISOPEN THEN
                CLOSE c_categories;
            END IF;
            p_status_msg := 'Error: No vehicle category found for ID ' || p_category_id || '.';
            RAISE_APPLICATION_ERROR(-20102, p_status_msg);
        WHEN OTHERS THEN
            IF c_categories%ISOPEN THEN
                CLOSE c_categories;
            END IF;
            p_status_msg := 'Unexpected error in prc_bulk_adjust_category_rates: ' || SQLERRM;
            RAISE_APPLICATION_ERROR(-20199, p_status_msg);
    END prc_bulk_adjust_category_rates;
END pkg_rental_ops;
/
SHOW ERRORS