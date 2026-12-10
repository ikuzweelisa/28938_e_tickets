-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  c_suite    CONSTANT VARCHAR2(20) := 'PACKAGE';
  v_day      DATE := TRUNC(SYSDATE) + 32;
  v_bus      bus.bus_id%TYPE;
  v_mini     bus.bus_id%TYPE;
  v_route    route.route_id%TYPE;
  v_fare     route.fare%TYPE;
  v_cashier  cashier.cashier_id%TYPE;
  v_other_ca cashier.cashier_id%TYPE;
  v_hist     trip.trip_id%TYPE;
  v_trip     trip.trip_id%TYPE;      -- 30 seats
  v_mtrip    trip.trip_id%TYPE;      -- 18 seats
  v_empty    trip.trip_id%TYPE;      -- never sold
  v_ids      pkg_ticketing.t_ticket_id_list;
  v_cancel   PLS_INTEGER;
  v_refund   NUMBER;
  v_num      NUMBER;
  v_actual   VARCHAR2(400);
  v_msg      VARCHAR2(1000);
BEGIN
  pkg_test_util.reset_suite(c_suite);

  -- ---------- setup ----------
  SELECT bus_id INTO v_bus  FROM bus WHERE plate_no = 'RAA 708 M';
  SELECT bus_id INTO v_mini FROM bus WHERE plate_no = 'RAA 555 H';
  SELECT cashier_id INTO v_cashier  FROM cashier WHERE cashier_name = 'Cashier E. Uwimana';
  SELECT cashier_id INTO v_other_ca FROM cashier WHERE cashier_name = 'Cashier A. Mukamana';
  SELECT trip_id INTO v_hist FROM ticket WHERE ticket_id = 601094740000706983;
  v_route := fn_get_route_id('NYABUGOGO', 'KAYONZA');
  SELECT fare INTO v_fare FROM route WHERE route_id = v_route;
  sp_add_trip(v_bus,  v_route, v_day + 8/24,  v_trip);
  sp_add_trip(v_mini, v_route, v_day + 8/24,  v_mtrip);
  sp_add_trip(v_bus,  v_route, v_day + 12/24, v_empty);

  -- =================== sell_group ===================
  BEGIN
    pkg_ticketing.sell_group(v_trip, pkg_ticketing.t_name_list('Aline', 'Eric', 'Grace'), v_cashier, v_ids);
    v_actual := v_ids.COUNT || ' tickets; seats_left=' || fn_seats_left(v_trip); v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K01', 'NORMAL', 'family of 3 booked in one call', '3 tickets; seats_left=27', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_trip, pkg_ticketing.t_name_list('A1','A2','A3','A4','A5','A6','A7','A8','A9','A10'), v_cashier, v_ids);
    v_actual := v_ids.COUNT || ' tickets'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K02', 'EDGE', 'group of exactly 10 (the maximum)', '10 tickets', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_trip, pkg_ticketing.t_name_list('B1','B2','B3','B4','B5','B6','B7','B8','B9','B10','B11'), v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K03', 'INVALID', 'group of 11', 'ORA-20011', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_trip, pkg_ticketing.t_name_list(), v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K04', 'INVALID', 'empty name list', 'ORA-20011', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_trip, NULL, v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K05', 'INVALID', 'no name list at all (NULL)', 'ORA-20011', v_actual, v_msg);

  -- 18-seat minibus: 10 + 7 sold, 1 seat left
  pkg_ticketing.sell_group(v_mtrip, pkg_ticketing.t_name_list('M1','M2','M3','M4','M5','M6','M7','M8','M9','M10'), v_cashier, v_ids);
  pkg_ticketing.sell_group(v_mtrip, pkg_ticketing.t_name_list('M11','M12','M13','M14','M15','M16','M17'), v_cashier, v_ids);

  BEGIN
    pkg_ticketing.sell_group(v_mtrip, pkg_ticketing.t_name_list('Kevin', 'Keza'), v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K06', 'EDGE', 'group of 2 when 1 seat is left: whole group refused', 'ORA-20003', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_mtrip, pkg_ticketing.t_name_list('Kevin'), v_cashier, v_ids);
    v_actual := 'seats_left=' || fn_seats_left(v_mtrip); v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K07', 'EDGE', 'group of 1 takes the last seat', 'seats_left=0', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_trip, pkg_ticketing.t_name_list('Ann', '   '), v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K08', 'INVALID', 'one blank name in the group', 'ORA-20005', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_trip, pkg_ticketing.t_name_list('Ann'), v_other_ca, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K09', 'INVALID', 'cashier of another company', 'ORA-20004', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(v_hist, pkg_ticketing.t_name_list('Ann'), v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K10', 'INVALID', 'trip that left in October', 'ORA-20002', v_actual, v_msg);

  BEGIN
    pkg_ticketing.sell_group(-1, pkg_ticketing.t_name_list('Ann'), v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K11', 'INVALID', 'trip that does not exist', 'ORA-20001', v_actual, v_msg);

  -- =================== occupancy_pct ===================
  pkg_test_util.log_result(c_suite, 'K12', 'NORMAL', 'occupancy of the October trip: 38 / 60', '63.3', TO_CHAR(pkg_ticketing.occupancy_pct(v_hist)));
  pkg_test_util.log_result(c_suite, 'K13', 'EDGE',   'occupancy of the full minibus', '100', TO_CHAR(pkg_ticketing.occupancy_pct(v_mtrip)));
  pkg_test_util.log_result(c_suite, 'K14', 'EDGE',   'occupancy of a trip with no ticket', '0', TO_CHAR(pkg_ticketing.occupancy_pct(v_empty)));

  BEGIN
    v_num := pkg_ticketing.occupancy_pct(-1);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K15', 'INVALID', 'occupancy of a trip that does not exist', 'ORA-20001', v_actual, v_msg);

  -- =================== print_manifest (explicit cursor FOR loop) ===================
  BEGIN
    pkg_ticketing.print_manifest(v_trip);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K16', 'NORMAL', 'manifest of a trip with 13 passengers (printed above)', 'no error', v_actual, v_msg);

  BEGIN
    pkg_ticketing.print_manifest(v_empty);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K17', 'EDGE', 'manifest of a trip with no passenger', 'no error', v_actual, v_msg);

  BEGIN
    pkg_ticketing.print_manifest(-1);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K18', 'INVALID', 'manifest of a trip that does not exist', 'ORA-20001', v_actual, v_msg);

  -- =================== cancel_trip (explicit cursor + BULK COLLECT + FORALL) ===================
  BEGIN
    pkg_ticketing.cancel_trip(v_trip, v_cancel, v_refund);
    SELECT COUNT(*) INTO v_num FROM trip WHERE trip_id = v_trip;
    v_actual := v_cancel || ' cancelled; refund=' || v_refund || '; trip rows=' || v_num; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K19', 'NORMAL', 'bus breaks down: 13 tickets refunded in full, trip removed',
                           '13 cancelled; refund=' || (13 * v_fare) || '; trip rows=0', v_actual, v_msg);

  BEGIN
    pkg_ticketing.cancel_trip(v_empty, v_cancel, v_refund);
    v_actual := v_cancel || ' cancelled; refund=' || v_refund; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K20', 'EDGE', 'cancel a trip nobody booked', '0 cancelled; refund=0', v_actual, v_msg);

  BEGIN
    pkg_ticketing.cancel_trip(v_hist, v_cancel, v_refund);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN
    v_actual := pkg_test_util.err_code(SQLCODE);
    v_msg    := SQLERRM;
    SELECT COUNT(*) INTO v_num FROM ticket WHERE trip_id = v_hist;
    v_actual := v_actual || '; tickets kept=' || v_num;
  END;
  pkg_test_util.log_result(c_suite, 'K21', 'INVALID', 'cancel a trip that already left', 'ORA-20002; tickets kept=38', v_actual, v_msg);

  BEGIN
    pkg_ticketing.cancel_trip(-1, v_cancel, v_refund);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'K22', 'INVALID', 'cancel a trip that does not exist', 'ORA-20001', v_actual, v_msg);

  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Suite stopped by an unexpected error: ' || SQLERRM);
END;
/

SELECT test_id, category, outcome, expected, actual FROM test_result WHERE suite = 'PACKAGE' ORDER BY test_id;
