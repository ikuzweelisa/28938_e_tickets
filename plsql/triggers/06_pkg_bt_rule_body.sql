-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE PACKAGE BODY pkg_bt_rule AS

  g_test_date DATE;     -- NULL = use the real date

  -- Only the schema owner, connected as itself, may move the clock.
  PROCEDURE assert_owner IS
  BEGIN
    IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> $$PLSQL_UNIT_OWNER THEN
      RAISE_APPLICATION_ERROR(c_err_not_owner,
        'Only ' || $$PLSQL_UNIT_OWNER || ' may simulate a test date.');
    END IF;
  END assert_owner;

  PROCEDURE set_test_date (p_date IN DATE) IS
  BEGIN
    assert_owner;
    IF p_date IS NULL THEN
      clear_test_date;
      RETURN;
    END IF;
    g_test_date := TRUNC(p_date);
    sp_log_attempt('RULE_CLOCK', 'TEST_DATE', 'ALLOWED',
      'Rule date simulated as ' || TO_CHAR(g_test_date, 'fmDay DD Month YYYY', 'NLS_DATE_LANGUAGE=ENGLISH'));
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    assert_owner;
    g_test_date := NULL;
    sp_log_attempt('RULE_CLOCK', 'TEST_DATE', 'ALLOWED', 'Simulation ended: real date in use again');
  END clear_test_date;

  -- Simulated day + the real time of day, so timestamps still move forward.
  FUNCTION now RETURN DATE IS
  BEGIN
    IF g_test_date IS NULL THEN
      RETURN SYSDATE;
    END IF;
    RETURN g_test_date + (SYSDATE - TRUNC(SYSDATE));
  END now;

  FUNCTION is_simulated RETURN VARCHAR2 IS
  BEGIN
    RETURN CASE WHEN g_test_date IS NULL THEN 'N' ELSE 'Y' END;
  END is_simulated;

END pkg_bt_rule;
/

SHOW ERRORS PACKAGE BODY pkg_bt_rule
