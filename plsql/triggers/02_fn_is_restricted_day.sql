/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental & Fleet Management System (Phase VI)
*/
SET DEFINE OFF
ALTER SESSION SET CURRENT_SCHEMA = janviere_admin;

CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 IS
    v_target_date       DATE := TRUNC(NVL(p_check_date, SYSDATE));
    v_day_iso           VARCHAR2(3);
    v_upcoming_start    DATE;
    v_upcoming_end      DATE;
    v_holiday_cnt       NUMBER := 0;
BEGIN
    -- 1. Block weekdays (Monday - Friday)
    v_day_iso := UPPER(TO_CHAR(v_target_date, 'DY', 'NLS_DATE_LANGUAGE=AMERICAN'));
    IF v_day_iso IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN
        RETURN 'Y';
    END IF;

    -- 2. Upcoming month relative to SYSDATE (handles month-end & Dec -> Jan rollover)
    v_upcoming_start := ADD_MONTHS(TRUNC(SYSDATE, 'MM'), 1);
    v_upcoming_end   := ADD_MONTHS(v_upcoming_start, 1);

    -- Also check upcoming month relative to v_target_date when testing future dates
    IF v_target_date >= v_upcoming_start AND v_target_date < v_upcoming_end THEN
        SELECT COUNT(*)
          INTO v_holiday_cnt
          FROM holidays
         WHERE TRUNC(holiday_date) = v_target_date
           AND TRUNC(holiday_date) >= v_upcoming_start
           AND TRUNC(holiday_date) <  v_upcoming_end;
    ELSE
        SELECT COUNT(*)
          INTO v_holiday_cnt
          FROM holidays
         WHERE TRUNC(holiday_date) = v_target_date
           AND TRUNC(holiday_date) >= ADD_MONTHS(TRUNC(v_target_date, 'MM'), 1)
           AND TRUNC(holiday_date) <  ADD_MONTHS(ADD_MONTHS(TRUNC(v_target_date, 'MM'), 1), 1);
    END IF;

    IF v_holiday_cnt > 0 THEN
        RETURN 'Y';
    END IF;

    RETURN 'N';
END fn_is_restricted_day;
/
SHOW ERRORS