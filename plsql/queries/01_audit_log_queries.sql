/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental & Fleet Management System (Phase VI)
*/

SET DEFINE OFF
ALTER SESSION SET CURRENT_SCHEMA = janviere_admin;

-- 1. View all recent audit log entries with user, timestamp, table, operation, and status
SELECT audit_id,
       db_user,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS.FF3') AS event_timestamp,
       table_name,
       operation,
       status,
       details
  FROM rental_audit_log
 ORDER BY audit_id DESC;

-- 2. Summary of ALLOWED vs. DENIED attempts per user, table, and operation
SELECT db_user,
       table_name,
       operation,
       status,
       COUNT(*) AS attempt_count,
       MAX(event_time) AS last_attempt_at
  FROM rental_audit_log
 GROUP BY db_user, table_name, operation, status
 ORDER BY db_user, table_name, operation, status;

-- 3. Filter specifically for DENIED attempts
SELECT audit_id,
       db_user,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS') AS event_time,
       table_name,
       operation,
       details
  FROM rental_audit_log
 WHERE status = 'DENIED'
 ORDER BY audit_id DESC;