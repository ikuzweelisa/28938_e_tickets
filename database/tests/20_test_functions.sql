-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  c_suite   CONSTANT VARCHAR2(20) := 'FUNCTIONS';
  v_bus     bus.bus_id%TYPE;
  v_mini    bus.bus_id%TYPE;
  v_route   route.route_id%TYPE;
  v_hist    trip.trip_id%TYPE;
  v_full    trip.trip_id%TYPE;
  v_future  trip.trip_id%TYPE;
  v_soon6   trip.trip_id%TYPE;
  v_soon4   trip.trip_id%TYPE;
  v_num     NUMBER;
  v_txt     VARCHAR2(400);
  v_actual  VARCHAR2(400);
  v_msg     VARCHAR2(1000);
BEGIN
  pkg_test_util.reset_suite(c_suite);

  -- ---------- setup ----------
  SELECT bus_id INTO v_bus  FROM bus WHERE plate_no = 'RAA 708 M';   -- VOLCANO LTD, BUS, 30 seats
  SELECT bus_id INTO v_mini FROM bus WHERE plate_no = 'RAA 555 H';   -- VOLCANO LTD, MINIBUS, 18 seats
  SELECT trip_id INTO v_hist FROM ticket WHERE ticket_id = 601094740000706983;
  SELECT trip_id INTO v_full FROM ticket WHERE ticket_id = 680238443223666894;
  v_route := fn_get_route_id('NYABUGOGO', 'KAYONZA');
  sp_add_trip(v_bus, v_route, TRUNC(SYSDATE) + 30 + 8/24, v_future);           -- empty trip in 30 days
  -- trips that are about to leave (inserted directly: sp_add_trip would refuse them)
  INSERT INTO trip (departure_time, bus_id, route_id) VALUES (SYSDATE + 6/1440, v_mini, v_route) RETURNING trip_id INTO v_soon6;
  INSERT INTO trip (departure_time, bus_id, route_id) VALUES (SYSDATE + 4/1440, v_mini, v_route) RETURNING trip_id INTO v_soon4;

  -- ---------- fn_get_route_id ----------
  SELECT origin || '-' || destination INTO v_txt FROM route WHERE route_id = fn_get_route_id('NYABUGOGO', 'KAYONZA');
  pkg_test_util.log_result(c_suite, 'F01', 'NORMAL', 'fn_get_route_id finds NYABUGOGO-KAYONZA', 'NYABUGOGO-KAYONZA', v_txt);

  v_actual := CASE WHEN fn_get_route_id('  nyabugogo ', 'Kayonza ') = v_route THEN 'same route_id' ELSE 'different' END;
  pkg_test_util.log_result(c_suite, 'F02', 'EDGE', 'fn_get_route_id ignores spaces and letter case', 'same route_id', v_actual);

  BEGIN
    v_num := fn_get_route_id('NYABUGOGO', 'PARIS');
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'F03', 'INVALID', 'fn_get_route_id rejects an unknown route', 'ORA-20013', v_actual, v_msg);

  -- ---------- fn_seats_left ----------
  pkg_test_util.log_result(c_suite, 'F04', 'NORMAL', 'fn_seats_left: 60 seats - 38 sold', '22', TO_CHAR(fn_seats_left(v_hist)));
  pkg_test_util.log_result(c_suite, 'F05', 'EDGE',   'fn_seats_left on a sold-out trip', '0', TO_CHAR(fn_seats_left(v_full)));
  pkg_test_util.log_result(c_suite, 'F06', 'EDGE',   'fn_seats_left on a trip with no ticket yet', '30', TO_CHAR(fn_seats_left(v_future)));

  BEGIN
    v_num := fn_seats_left(-1);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'F07', 'INVALID', 'fn_seats_left rejects a trip that does not exist', 'ORA-20001', v_actual, v_msg);

  -- ---------- fn_trip_revenue ----------
  pkg_test_util.log_result(c_suite, 'F08', 'NORMAL', 'fn_trip_revenue: 38 tickets x 5,940 RWF', '225720', TO_CHAR(fn_trip_revenue(v_hist)));
  pkg_test_util.log_result(c_suite, 'F09', 'EDGE',   'fn_trip_revenue on a trip with no ticket', '0', TO_CHAR(fn_trip_revenue(v_future)));

  BEGIN
    v_num := fn_trip_revenue(NULL);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'F10', 'INVALID', 'fn_trip_revenue rejects an empty trip id', 'ORA-20001', v_actual, v_msg);

  -- ---------- fn_refund_amount ----------
  pkg_test_util.log_result(c_suite, 'F11', 'NORMAL', 'fn_refund_amount: 5,940 - 10% fee (594)', '5346', TO_CHAR(fn_refund_amount(601094740000706983)));

  BEGIN
    v_num := fn_refund_amount(123);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'F12', 'INVALID', 'fn_refund_amount rejects an unknown ticket', 'ORA-20006', v_actual, v_msg);

  -- ---------- fn_is_trip_bookable ----------
  pkg_test_util.log_result(c_suite, 'F13', 'NORMAL', 'future trip with free seats is bookable', 'Y', fn_is_trip_bookable(v_future));
  pkg_test_util.log_result(c_suite, 'F14', 'EDGE',   'asking for exactly all 30 seats', 'Y', fn_is_trip_bookable(v_future, 30));
  pkg_test_util.log_result(c_suite, 'F15', 'EDGE',   'asking for 31 seats on a 30-seat bus', 'N', fn_is_trip_bookable(v_future, 31));
  pkg_test_util.log_result(c_suite, 'F16', 'EDGE',   'departs in 6 min (sales close at 5): still open', 'Y', fn_is_trip_bookable(v_soon6));
  pkg_test_util.log_result(c_suite, 'F17', 'EDGE',   'departs in 4 min: sales closed', 'N', fn_is_trip_bookable(v_soon4));
  pkg_test_util.log_result(c_suite, 'F18', 'EDGE',   'trip that already left in October', 'N', fn_is_trip_bookable(v_hist));
  pkg_test_util.log_result(c_suite, 'F19', 'INVALID','unknown trip returns N, no error', 'N', fn_is_trip_bookable(-1));
  pkg_test_util.log_result(c_suite, 'F20', 'INVALID','quantity 0 returns N', 'N', fn_is_trip_bookable(v_future, 0));

  -- the function is usable inside SQL
  SELECT COUNT(*) INTO v_num
    FROM trip
   WHERE trip_id IN (v_future, v_hist, v_full)
     AND fn_is_trip_bookable(trip_id) = 'Y';
  pkg_test_util.log_result(c_suite, 'F21', 'NORMAL', 'called in a WHERE clause: 1 of 3 trips bookable', '1', TO_CHAR(v_num));

  ROLLBACK;   -- remove the test trips; TEST_RESULT rows are already committed
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Suite stopped by an unexpected error: ' || SQLERRM);
END;
/

SELECT test_id, category, outcome, expected, actual FROM test_result WHERE suite = 'FUNCTIONS' ORDER BY test_id;
