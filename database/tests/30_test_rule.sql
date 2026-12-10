-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  c_suite  CONSTANT VARCHAR2(20) := 'RULE';
  v_mark   audit_log.audit_id%TYPE;      -- audit rows after this belong to this run
  v_mark2  audit_log.audit_id%TYPE;
  v_route  route.route_id%TYPE;
  v_trip1  trip.trip_id%TYPE;            -- NYABUGOGO-BUTARO, 38 tickets
  v_co     company.company_id%TYPE;
  v_n      PLS_INTEGER;
  v_txt    VARCHAR2(400);
  v_actual VARCHAR2(400);
  v_msg    VARCHAR2(1000);
BEGIN
  pkg_test_util.reset_suite(c_suite);
  SELECT NVL(MAX(audit_id), 0) INTO v_mark FROM audit_log;
  SELECT trip_id INTO v_trip1 FROM ticket WHERE ticket_id = 601094740000706983;
  v_route := fn_get_route_id('NYABUGOGO', 'KAYONZA');

  -- ======================= weekday: Thursday 10 December 2026 =======================
  pkg_bt_rule.set_test_date(DATE '2026-12-10');

  BEGIN
    INSERT INTO company (company_name) VALUES ('PHASE6 TEST CO');
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R01', 'INVALID', 'INSERT on a weekday is denied (simple trigger, COMPANY)', 'ORA-20101', v_actual, v_msg);

  BEGIN
    UPDATE route SET fare = fare WHERE route_id = v_route;
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R02', 'INVALID', 'UPDATE on a weekday is denied (simple trigger, ROUTE)', 'ORA-20101', v_actual, v_msg);

  BEGIN
    DELETE FROM ticket WHERE ticket_id = 601094740000706983;
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R03', 'INVALID', 'DELETE on a weekday is denied (compound trigger, TICKET)', 'ORA-20101', v_actual, v_msg);

  v_actual := CASE WHEN v_msg LIKE '%DELETE on TICKET is not allowed today: Weekday (Thursday 10 December 2026)%'
                    AND v_msg LIKE '%Saturday or Sunday%'
                   THEN 'clear' ELSE 'unclear' END;
  pkg_test_util.log_result(c_suite, 'R04', 'NORMAL', 'Error names the operation, the table, the day and when changes are allowed', 'clear', v_actual, v_msg);

  SELECT COUNT(*) INTO v_n FROM audit_log
   WHERE audit_id > v_mark AND result = 'DENIED' AND db_user = USER
     AND operation IN ('INSERT', 'UPDATE', 'DELETE') AND TRUNC(rule_date) = DATE '2026-12-10';
  pkg_test_util.log_result(c_suite, 'R05', 'NORMAL', 'The 3 denied attempts are in AUDIT_LOG with the user name', '3', TO_CHAR(v_n));

  -- ======================= weekend: Saturday 12 December 2026 =======================
  pkg_bt_rule.set_test_date(DATE '2026-12-12');

  BEGIN
    INSERT INTO company (company_name) VALUES ('PHASE6 TEST CO') RETURNING company_id INTO v_co;
    v_actual := 'allowed'; v_msg := 'company_id ' || v_co;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R06', 'NORMAL', 'INSERT on a weekend is allowed', 'allowed', v_actual, v_msg);

  BEGIN
    UPDATE company SET company_name = 'PHASE6 TEST CO RENAMED' WHERE company_id = v_co;
    v_actual := 'allowed ' || SQL%ROWCOUNT; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R07', 'NORMAL', 'UPDATE on a weekend is allowed', 'allowed 1', v_actual, v_msg);

  BEGIN
    DELETE FROM company WHERE company_id = v_co;
    v_actual := 'allowed ' || SQL%ROWCOUNT; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R08', 'NORMAL', 'DELETE on a weekend is allowed', 'allowed 1', v_actual, v_msg);

  SELECT NVL(MAX(audit_id), 0) INTO v_mark2 FROM audit_log;
  BEGIN
    UPDATE ticket SET customer_name = customer_name WHERE trip_id = v_trip1;
    v_txt := TO_CHAR(SQL%ROWCOUNT);
    SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_mark2 AND table_name = 'TICKET';
    v_actual := v_txt || ' rows, ' || v_n || ' audit row'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R09', 'EDGE', 'Compound trigger: a 38-row UPDATE is checked and logged once', '38 rows, 1 audit row', v_actual, v_msg);

  BEGIN
    INSERT INTO ticket (ticket_id, customer_name, trip_id, cashier_id)
    VALUES (seq_ticket_id.NEXTVAL, 'Over Capacity Test', 156, NULL);
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R10', 'INVALID', 'Compound trigger: 61st ticket on a full 60-seat trip is cancelled', 'ORA-20103', v_actual, v_msg);

  SELECT COUNT(*) INTO v_n FROM audit_log
   WHERE audit_id > v_mark2 AND table_name = 'TICKET' AND operation = 'INSERT'
     AND result = 'DENIED' AND reason LIKE 'Trip 156 %';
  pkg_test_util.log_result(c_suite, 'R11', 'NORMAL', 'The over-capacity attempt is logged as DENIED', '1', TO_CHAR(v_n));

  SELECT COUNT(*) INTO v_n FROM ticket WHERE trip_id = 156;
  pkg_test_util.log_result(c_suite, 'R12', 'NORMAL', 'Trip 156 still has 60 tickets after the cancelled INSERT', '60', TO_CHAR(v_n));

  -- ======================= holiday: Saturday 26 December 2026 (Boxing Day) ==========
  pkg_bt_rule.set_test_date(DATE '2026-12-26');

  BEGIN
    INSERT INTO company (company_name) VALUES ('PHASE6 HOLIDAY CO');
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R13', 'INVALID', 'INSERT on a holiday is denied, even on a Saturday', 'ORA-20102', v_actual, v_msg);

  v_actual := CASE WHEN v_msg LIKE '%Public holiday (Boxing Day, Saturday 26 December 2026)%' THEN 'names holiday' ELSE 'unclear' END;
  pkg_test_util.log_result(c_suite, 'R14', 'NORMAL', 'Holiday error names the holiday and the date', 'names holiday', v_actual, v_msg);

  -- ======================= the "upcoming month" window =======================
  pkg_bt_rule.set_test_date(DATE '2026-12-20');
  SELECT COUNT(*), SUM(CASE WHEN holiday_date >= DATE '2027-01-01' THEN 1 ELSE 0 END)
    INTO v_n, v_txt FROM vw_upcoming_holidays;
  pkg_test_util.log_result(c_suite, 'R15', 'EDGE', 'Year end: window from 20 Dec 2026 reaches into January 2027', '6 holidays, 3 in 2027', v_n || ' holidays, ' || v_txt || ' in 2027');

  pkg_bt_rule.set_test_date(DATE '2027-01-31');
  SELECT COUNT(*), MAX(holiday_name) INTO v_n, v_txt FROM vw_upcoming_holidays;
  pkg_test_util.log_result(c_suite, 'R16', 'EDGE', 'Month end: 31 Jan looks to 28 Feb (ADD_MONTHS) and finds Heroes Day', '1', TO_CHAR(v_n), v_txt);

  pkg_bt_rule.set_test_date(DATE '2026-12-12');
  v_actual := NVL(fn_restriction_reason(DATE '2027-08-15'), 'allowed');
  pkg_test_util.log_result(c_suite, 'R17', 'EDGE', 'A holiday more than a month away is ignored (15 Aug 2027 seen from 12 Dec 2026)', 'allowed', v_actual);

  pkg_bt_rule.set_test_date(DATE '2027-07-20');
  v_actual := SUBSTR(NVL(fn_restriction_reason(DATE '2027-08-15'), 'allowed'), 1, 14);
  pkg_test_util.log_result(c_suite, 'R18', 'EDGE', 'The same holiday counts once it is inside the month (seen from 20 Jul 2027)', 'Public holiday', v_actual);

  pkg_bt_rule.set_test_date(DATE '2026-12-12');
  v_actual := fn_restriction_reason(DATE '2026-12-25');
  pkg_test_util.log_result(c_suite, 'R19', 'EDGE', 'A holiday on a weekday is reported as a holiday', 'Public holiday (Christmas Day, Friday 25 December 2026)', v_actual);

  -- ======================= audit log integrity =======================
  BEGIN
    UPDATE audit_log SET result = 'ALLOWED' WHERE audit_id = v_mark + 1;
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R20', 'INVALID', 'Nobody can UPDATE the audit log (even on a weekend)', 'ORA-20104', v_actual, v_msg);

  BEGIN
    DELETE FROM audit_log WHERE audit_id > v_mark;
    v_actual := 'allowed'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'R21', 'INVALID', 'Nobody can DELETE from the audit log', 'ORA-20104', v_actual, v_msg);

  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_mark AND operation = 'TEST_DATE';
  pkg_test_util.log_result(c_suite, 'R22', 'NORMAL', 'Every change of the rule clock is itself audited', '8', TO_CHAR(v_n));

  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_mark AND (db_user <> USER OR action_time IS NULL);
  pkg_test_util.log_result(c_suite, 'R23', 'NORMAL', 'Every audit row of this run has the user name and a timestamp', '0', TO_CHAR(v_n));

  pkg_bt_rule.clear_test_date;
  ROLLBACK;   -- undo the data changes; the audit rows were committed autonomously and stay
EXCEPTION
  WHEN OTHERS THEN
    pkg_bt_rule.clear_test_date;
    ROLLBACK;
    RAISE;
END;
/

-- Evidence for the screenshot: this run's audit rows
COLUMN db_user    FORMAT A14
COLUMN table_name FORMAT A10
COLUMN operation  FORMAT A9
COLUMN reason     FORMAT A70
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       TO_CHAR(rule_date, 'DY DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') AS rule_day,
       simulated, table_name, operation, result, reason
  FROM audit_log
 WHERE action_time > SYSTIMESTAMP - INTERVAL '10' MINUTE
 ORDER BY audit_id;

SELECT suite, test_id, category, description, expected, actual, outcome
  FROM test_result WHERE suite = 'RULE' ORDER BY test_id;
