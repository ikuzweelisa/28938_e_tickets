-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON SIZE UNLIMITED

-- The vulnerable version, for the demonstration only (DO NOT copy this pattern)
CREATE OR REPLACE FUNCTION fn_search_trips_unsafe (
  p_origin      IN VARCHAR2,
  p_destination IN VARCHAR2
) RETURN SYS_REFCURSOR
IS
  v_cursor SYS_REFCURSOR;
BEGIN
  OPEN v_cursor FOR
    'SELECT t.trip_id, r.origin, r.destination, t.departure_time, r.fare, 0 AS seats_left' ||
    '  FROM trip t JOIN route r ON r.route_id = t.route_id' ||
    ' WHERE t.departure_time > SYSDATE' ||
    '   AND r.origin = ''' || p_origin || '''' ||
    '   AND r.destination = ''' || p_destination || '''' ||
    ' ORDER BY t.departure_time';
  RETURN v_cursor;
END fn_search_trips_unsafe;
/

DECLARE
  c_suite    CONSTANT VARCHAR2(20) := 'SECURITY';
  c_tautology CONSTANT VARCHAR2(100) := 'X'' OR ''1''=''1';
  c_union     CONSTANT VARCHAR2(200) :=
    'X'' UNION SELECT 0, username, ''leaked'', SYSDATE, 0, 0 FROM all_users --';
  v_rows     PLS_INTEGER;
  v_leaked   PLS_INTEGER;
  v_sample   VARCHAR2(200);
  v_total    PLS_INTEGER;
  v_actual   VARCHAR2(400);
  v_msg      VARCHAR2(1000);

  -- Fetch everything from a search cursor; count rows and "leaked" rows
  PROCEDURE drain (p_cur IN OUT SYS_REFCURSOR, p_rows OUT PLS_INTEGER,
                   p_leaked OUT PLS_INTEGER, p_sample OUT VARCHAR2) IS
    v_id    NUMBER;
    v_o     VARCHAR2(200);
    v_d     VARCHAR2(200);
    v_dep   DATE;
    v_fare  NUMBER;
    v_seats NUMBER;
  BEGIN
    p_rows := 0; p_leaked := 0; p_sample := NULL;
    LOOP
      FETCH p_cur INTO v_id, v_o, v_d, v_dep, v_fare, v_seats;
      EXIT WHEN p_cur%NOTFOUND;
      p_rows := p_rows + 1;
      IF v_d = 'leaked' THEN
        p_leaked := p_leaked + 1;
        IF p_leaked <= 3 THEN p_sample := p_sample || v_o || ' '; END IF;
      END IF;
    END LOOP;
    CLOSE p_cur;
  END drain;

  FUNCTION run_unsafe (p_o VARCHAR2, p_d VARCHAR2) RETURN VARCHAR2 IS
    c SYS_REFCURSOR;
  BEGIN
    c := fn_search_trips_unsafe(p_o, p_d);
    drain(c, v_rows, v_leaked, v_sample);
    RETURN v_rows || ' rows';
  EXCEPTION WHEN OTHERS THEN RETURN pkg_test_util.err_code(SQLCODE);
  END run_unsafe;

  FUNCTION run_safe (p_o VARCHAR2, p_d VARCHAR2, p_sort VARCHAR2 DEFAULT 'DEPARTURE') RETURN VARCHAR2 IS
    c SYS_REFCURSOR;
  BEGIN
    c := fn_search_trips(p_o, p_d, p_sort);
    drain(c, v_rows, v_leaked, v_sample);
    RETURN v_rows || ' rows';
  EXCEPTION WHEN OTHERS THEN v_msg := SQLERRM; RETURN pkg_test_util.err_code(SQLCODE);
  END run_safe;
BEGIN
  pkg_test_util.reset_suite(c_suite);
  SELECT COUNT(*) INTO v_total FROM trip WHERE departure_time > SYSDATE;

  -- S01 normal use still works
  v_actual := run_safe('nyabugogo', 'kayonza');
  pkg_test_util.log_result(c_suite, 'S01', 'NORMAL', 'Safe search: normal input finds future trips (bind variables)',
    'found', CASE WHEN v_rows > 0 THEN 'found' ELSE v_actual END, v_actual);

  -- S02/S03 tautology
  v_actual := run_unsafe('NYABUGOGO', c_tautology);
  pkg_test_util.log_result(c_suite, 'S02', 'INVALID', 'UNSAFE search + tautology returns trips of every route (attack works)',
    'every trip', CASE WHEN v_rows > 1 THEN 'every trip' ELSE v_actual END,
    v_actual || ' returned for destination ' || c_tautology);

  v_actual := run_safe('NYABUGOGO', c_tautology);
  pkg_test_util.log_result(c_suite, 'S03', 'INVALID', 'SAFE search + tautology: input is only text, nothing matches',
    '0 rows', v_actual);

  -- S04/S05 UNION leak
  v_actual := run_unsafe('NYABUGOGO', c_union);
  pkg_test_util.log_result(c_suite, 'S04', 'INVALID', 'UNSAFE search + UNION leaks database account names (attack works)',
    'leaked', CASE WHEN v_leaked > 0 THEN 'leaked' ELSE v_actual END,
    v_leaked || ' account names leaked, e.g. ' || v_sample);

  v_actual := run_safe('NYABUGOGO', c_union);
  pkg_test_util.log_result(c_suite, 'S05', 'INVALID', 'SAFE search + UNION: nothing leaks',
    '0 rows', v_actual);

  -- S06 ORDER BY cannot be bound: whitelist
  v_actual := run_safe('NYABUGOGO', 'KAYONZA', 't.departure_time, (SELECT username FROM all_users WHERE ROWNUM = 1)');
  pkg_test_util.log_result(c_suite, 'S06', 'INVALID', 'SAFE search: injected sort expression is refused by the whitelist',
    'ORA-20110', v_actual, v_msg);

  -- S07 over-long input
  v_actual := run_safe(RPAD('X', 300, 'X'), 'KAYONZA');
  pkg_test_util.log_result(c_suite, 'S07', 'EDGE', 'SAFE search: over-long input is refused before any SQL runs',
    'ORA-20110', v_actual, v_msg);

  -- S08 a quote breaks the unsafe version, not the safe one
  v_actual := run_unsafe('NYABUGOGO', 'KAYONZA''');
  pkg_test_util.log_result(c_suite, 'S08', 'EDGE', 'UNSAFE search: a single quote breaks the SQL statement',
    'error', CASE WHEN v_actual LIKE 'ORA-%' THEN 'error' ELSE v_actual END, v_actual);
  v_actual := run_safe('NYABUGOGO', 'KAYONZA''');
  pkg_test_util.log_result(c_suite, 'S09', 'EDGE', 'SAFE search: a single quote is just a character',
    '0 rows', v_actual);
END;
/

DROP FUNCTION fn_search_trips_unsafe;

SELECT suite, test_id, category, description, expected, actual, outcome
  FROM test_result WHERE suite = 'SECURITY' ORDER BY test_id;
