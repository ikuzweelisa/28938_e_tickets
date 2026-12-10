-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

COLUMN db_user    FORMAT A14
COLUMN table_name FORMAT A10
COLUMN operation  FORMAT A9
COLUMN reason     FORMAT A70

-- 1. The 30 most recent attempts, newest first
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       TO_CHAR(rule_date, 'DY DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') AS rule_day,
       simulated, table_name, operation, result, reason
  FROM audit_log
 ORDER BY audit_id DESC
 FETCH FIRST 30 ROWS ONLY;

-- 2. Denied attempts per user (who tried to break the rule, and how often)
SELECT db_user, COUNT(*) AS denied_attempts,
       MIN(action_time) AS first_attempt, MAX(action_time) AS last_attempt
  FROM audit_log
 WHERE result = 'DENIED'
 GROUP BY db_user
 ORDER BY denied_attempts DESC;

-- 3. Allowed vs denied per table and operation
SELECT table_name, operation,
       SUM(CASE WHEN result = 'ALLOWED' THEN 1 ELSE 0 END) AS allowed,
       SUM(CASE WHEN result = 'DENIED'  THEN 1 ELSE 0 END) AS denied
  FROM audit_log
 GROUP BY table_name, operation
 ORDER BY table_name, operation;

-- 4. Real vs simulated rule dates (simulated = tests run by the owner)
SELECT simulated, result, COUNT(*) AS attempts
  FROM audit_log
 GROUP BY simulated, result
 ORDER BY simulated, result;

-- 5. Attempts per real day, with the share that was denied
SELECT TRUNC(action_time) AS day, COUNT(*) AS attempts,
       ROUND(100 * AVG(CASE WHEN result = 'DENIED' THEN 1 ELSE 0 END), 1) AS denied_pct
  FROM audit_log
 GROUP BY TRUNC(action_time)
 ORDER BY day;

-- 6. Attempts by accounts other than the owner (cashier, guest, auditor)
SELECT audit_id, db_user, os_user, client_host, module,
       TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       table_name, operation, result, reason
  FROM audit_log
 WHERE db_user <> 'ELYSEE_ADMIN'
 ORDER BY audit_id;

-- 7. Holidays the rule is watching right now
SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;
