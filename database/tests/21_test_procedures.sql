-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  c_suite    CONSTANT VARCHAR2(20) := 'PROCEDURES';
  v_day      DATE := TRUNC(SYSDATE) + 31;
  v_bus      bus.bus_id%TYPE;
  v_mini     bus.bus_id%TYPE;
  v_ritco    bus.bus_id%TYPE;
  v_route    route.route_id%TYPE;
  v_route2   route.route_id%TYPE;
  v_cashier  cashier.cashier_id%TYPE;
  v_other_ca cashier.cashier_id%TYPE;
  v_fare     route.fare%TYPE;
  v_hist     trip.trip_id%TYPE;
  v_trip_a   trip.trip_id%TYPE;   -- BUS 08:00
  v_trip_b   trip.trip_id%TYPE;   -- BUS 10:00
  v_trip_m   trip.trip_id%TYPE;   -- MINIBUS 08:00, filled to 18/18
  v_late     trip.trip_id%TYPE;   -- MINIBUS 20:00, filled to 18/18
  v_trip_rt  trip.trip_id%TYPE;   -- RITCO, same route
  v_trip_r2  trip.trip_id%TYPE;   -- VOLCANO, other route
  v_soon31   trip.trip_id%TYPE;
  v_soon29   trip.trip_id%TYPE;
  v_trip     trip.trip_id%TYPE;
  v_ticket   ticket.ticket_id%TYPE;
  v_tk_a     ticket.ticket_id%TYPE;
  v_tk_move  ticket.ticket_id%TYPE;
  v_tk_29    ticket.ticket_id%TYPE;
  v_refund   NUMBER;
  v_move_to  trip.trip_id%TYPE;
  v_txt      VARCHAR2(400);
  v_actual   VARCHAR2(400);
  v_msg      VARCHAR2(1000);
BEGIN
  pkg_test_util.reset_suite(c_suite);

  -- ---------- setup ----------
  SELECT bus_id INTO v_bus   FROM bus WHERE plate_no = 'RAA 708 M';
  SELECT bus_id INTO v_mini  FROM bus WHERE plate_no = 'RAA 555 H';
  SELECT bus_id INTO v_ritco FROM bus WHERE plate_no = 'RAA 407 Y';
  SELECT cashier_id INTO v_cashier  FROM cashier WHERE cashier_name = 'Cashier E. Uwimana';
  SELECT cashier_id INTO v_other_ca FROM cashier WHERE cashier_name = 'Cashier A. Mukamana';
  SELECT trip_id INTO v_hist FROM ticket WHERE ticket_id = 601094740000706983;
  v_route  := fn_get_route_id('NYABUGOGO', 'KAYONZA');
  v_route2 := fn_get_route_id('NYABUGOGO', 'RWAGITIMA');
  SELECT fare INTO v_fare FROM route WHERE route_id = v_route;

  -- =================== sp_add_trip ===================
  BEGIN
    sp_add_trip(v_bus, v_route, v_day + 8/24, v_trip_a);
    SELECT COUNT(*) INTO v_txt FROM trip WHERE trip_id = v_trip_a;
    v_actual := 'created ' || v_txt; v_msg := 'trip_id ' || v_trip_a;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P01', 'NORMAL', 'sp_add_trip schedules a bus 31 days ahead', 'created 1', v_actual, v_msg);

  BEGIN
    sp_add_trip(v_bus, v_route, v_day + 10/24, v_trip_b);
    v_actual := 'no error'; v_msg := 'trip_id ' || v_trip_b;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P02', 'EDGE', 'same bus exactly 120 min later is allowed', 'no error', v_actual, v_msg);

  BEGIN
    sp_add_trip(v_bus, v_route, v_day + 8/24 + 119/1440, v_trip);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P03', 'EDGE', 'same bus 119 min later is refused', 'ORA-20009', v_actual, v_msg);

  BEGIN
    sp_add_trip(v_bus, v_route, SYSDATE + 59/1440, v_trip);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P04', 'EDGE', 'departure only 59 min ahead (rule: 60)', 'ORA-20008', v_actual, v_msg);

  BEGIN
    sp_add_trip(v_bus, v_route, NULL, v_trip);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P05', 'INVALID', 'empty departure time', 'ORA-20008', v_actual, v_msg);

  BEGIN
    sp_add_trip(-1, v_route, v_day + 14/24, v_trip);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P06', 'INVALID', 'bus that does not exist', 'ORA-20010', v_actual, v_msg);

  BEGIN
    sp_add_trip(v_bus, -1, v_day + 14/24, v_trip);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P07', 'INVALID', 'route that does not exist', 'ORA-20013', v_actual, v_msg);

  -- =================== sp_sell_ticket ===================
  BEGIN
    sp_sell_ticket(v_trip_a, 'Aline', v_cashier, v_tk_a);
    v_actual := CASE WHEN v_tk_a >= 700000000000000001 THEN 'new number' ELSE 'old range' END
                || '; seats_left=' || fn_seats_left(v_trip_a);
    v_msg := 'ticket ' || v_tk_a;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P08', 'NORMAL', 'sell one ticket on a 30-seat bus', 'new number; seats_left=29', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_a, '   Eric  ', v_cashier, v_ticket);
    SELECT customer_name INTO v_actual FROM ticket WHERE ticket_id = v_ticket;
    v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P09', 'EDGE', 'spaces around the name are trimmed', 'Eric', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_a, RPAD('N', 40, 'N'), v_cashier, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P10', 'EDGE', 'name of exactly 40 characters (column size)', 'no error', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_a, RPAD('N', 41, 'N'), v_cashier, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P11', 'INVALID', 'name of 41 characters', 'ORA-20005', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_a, '   ', v_cashier, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P12', 'INVALID', 'blank customer name', 'ORA-20005', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_a, 'Diane', v_other_ca, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P13', 'INVALID', 'cashier of another company', 'ORA-20004', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_a, 'Diane', NULL, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P14', 'INVALID', 'no cashier given', 'ORA-20004', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(-1, 'Diane', v_cashier, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P15', 'INVALID', 'trip that does not exist', 'ORA-20001', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_hist, 'Diane', v_cashier, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P16', 'INVALID', 'trip that left in October', 'ORA-20002', v_actual, v_msg);

  -- fill the 18-seat minibus: the 18th sale must work, the 19th must not
  sp_add_trip(v_mini, v_route, v_day + 8/24, v_trip_m);
  FOR i IN 1 .. 17 LOOP
    sp_sell_ticket(v_trip_m, 'Passenger ' || i, v_cashier, v_ticket);
  END LOOP;
  BEGIN
    sp_sell_ticket(v_trip_m, 'Passenger 18', v_cashier, v_ticket);
    v_actual := 'seats_left=' || fn_seats_left(v_trip_m); v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P17', 'EDGE', 'the last free seat (18 of 18) can be sold', 'seats_left=0', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_trip_m, 'Passenger 19', v_cashier, v_ticket);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P18', 'EDGE', 'a 19th ticket on an 18-seat minibus', 'ORA-20003', v_actual, v_msg);

  -- =================== sp_cancel_ticket ===================
  BEGIN
    sp_cancel_ticket(v_tk_a, v_refund);
    v_actual := 'refund=' || v_refund || '; seats_left=' || fn_seats_left(v_trip_a); v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P19', 'NORMAL', 'cancel: fare minus 10% back, seat freed (3 tickets were on the trip)',
                           'refund=' || (v_fare - ROUND(v_fare * 0.10)) || '; seats_left=28', v_actual, v_msg);

  BEGIN
    sp_cancel_ticket(v_tk_a, v_refund);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P20', 'INVALID', 'cancel the same ticket twice', 'ORA-20006', v_actual, v_msg);

  -- trips about to leave (direct inserts: sp_add_trip refuses them by design)
  INSERT INTO trip (departure_time, bus_id, route_id) VALUES (SYSDATE + 31/1440, v_mini, v_route) RETURNING trip_id INTO v_soon31;
  INSERT INTO trip (departure_time, bus_id, route_id) VALUES (SYSDATE + 29/1440, v_mini, v_route) RETURNING trip_id INTO v_soon29;

  BEGIN
    sp_sell_ticket(v_soon31, 'Olivier', v_cashier, v_ticket);
    sp_cancel_ticket(v_ticket, v_refund);
    v_actual := 'no error'; v_msg := 'refund ' || v_refund;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P21', 'EDGE', 'cancel 31 min before departure (cut-off 30)', 'no error', v_actual, v_msg);

  BEGIN
    sp_sell_ticket(v_soon29, 'Ines', v_cashier, v_tk_29);
    sp_cancel_ticket(v_tk_29, v_refund);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P22', 'EDGE', 'cancel 29 min before departure is too late', 'ORA-20007', v_actual, v_msg);

  BEGIN
    sp_cancel_ticket(601094740000706983, v_refund);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P23', 'INVALID', 'cancel a ticket whose bus left in October', 'ORA-20007', v_actual, v_msg);

  -- =================== sp_reschedule_ticket ===================
  sp_sell_ticket(v_trip_a, 'Grace', v_cashier, v_tk_move);

  BEGIN
    v_move_to := v_trip_b;
    sp_reschedule_ticket(v_tk_move, v_move_to);
    SELECT CASE WHEN trip_id = v_trip_b AND v_move_to = v_trip_b THEN 'moved to requested trip' ELSE 'wrong trip' END
      INTO v_actual FROM ticket WHERE ticket_id = v_tk_move;
    v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P24', 'NORMAL', 'move a ticket from 08:00 to the 10:00 bus', 'moved to requested trip', v_actual, v_msg);

  BEGIN
    v_move_to := v_trip_m;                       -- 08:00 minibus is full
    sp_reschedule_ticket(v_tk_move, v_move_to);
    v_actual := CASE WHEN v_move_to = v_trip_a THEN 'moved to next free trip' ELSE 'trip ' || v_move_to END;
    v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P25', 'EDGE', 'requested trip is full: IN OUT returns the next free one', 'moved to next free trip', v_actual, v_msg);

  BEGIN
    v_move_to := v_trip_a;                       -- the ticket is already there
    sp_reschedule_ticket(v_tk_move, v_move_to);
    v_actual := CASE WHEN v_move_to = v_trip_a THEN 'unchanged' ELSE 'changed' END; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P26', 'EDGE', 'requesting the trip the ticket is already on', 'unchanged', v_actual, v_msg);

  sp_add_trip(v_ritco, v_route,  v_day + 9/24,  v_trip_rt);
  sp_add_trip(v_bus,   v_route2, v_day + 14/24, v_trip_r2);

  BEGIN
    v_move_to := v_trip_rt;
    sp_reschedule_ticket(v_tk_move, v_move_to);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P27', 'INVALID', 'move to another company''s bus', 'ORA-20014', v_actual, v_msg);

  BEGIN
    v_move_to := v_trip_r2;
    sp_reschedule_ticket(v_tk_move, v_move_to);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P28', 'INVALID', 'move to another route', 'ORA-20014', v_actual, v_msg);

  -- the last departure of the day is full, and nothing leaves after it
  sp_add_trip(v_mini, v_route, v_day + 20/24, v_late);
  FOR i IN 1 .. 18 LOOP
    sp_sell_ticket(v_late, 'Late ' || i, v_cashier, v_ticket);
  END LOOP;
  BEGIN
    v_move_to := v_late;
    sp_reschedule_ticket(v_tk_move, v_move_to);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P29', 'EDGE', 'last bus full and none later', 'ORA-20012', v_actual, v_msg);

  BEGIN
    v_move_to := v_trip_b;
    sp_reschedule_ticket(-1, v_move_to);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P30', 'INVALID', 'ticket that does not exist', 'ORA-20006', v_actual, v_msg);

  BEGIN
    v_move_to := -1;
    sp_reschedule_ticket(v_tk_move, v_move_to);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P31', 'INVALID', 'requested trip does not exist', 'ORA-20001', v_actual, v_msg);

  BEGIN
    v_move_to := v_trip_b;
    sp_reschedule_ticket(v_tk_29, v_move_to);    -- its bus leaves in 29 minutes
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'P32', 'EDGE', 'move a ticket 29 min before its bus leaves', 'ORA-20007', v_actual, v_msg);

  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Suite stopped by an unexpected error: ' || SQLERRM);
END;
/

SELECT test_id, category, outcome, expected, actual FROM test_result WHERE suite = 'PROCEDURES' ORDER BY test_id;
