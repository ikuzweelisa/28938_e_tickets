-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  c_suite        CONSTANT VARCHAR2(20) := 'TRANSACTIONS';
  v_day          DATE := TRUNC(SYSDATE) + 33;
  v_bus          bus.bus_id%TYPE;
  v_route        route.route_id%TYPE;
  v_cashier      cashier.cashier_id%TYPE;
  v_trip         trip.trip_id%TYPE;
  v_ticket       ticket.ticket_id%TYPE;
  v_ids          pkg_ticketing.t_ticket_id_list;
  v_cancel       PLS_INTEGER;
  v_refund       NUMBER;
  v_tickets_0    NUMBER;      -- TICKET rows at the start
  v_trips_0      NUMBER;      -- TRIP rows at the start
  v_num          NUMBER;
  v_num2         NUMBER;
  v_actual       VARCHAR2(400);
  v_msg          VARCHAR2(1000);
BEGIN
  pkg_test_util.reset_suite(c_suite);

  SELECT bus_id INTO v_bus FROM bus WHERE plate_no = 'RAA 708 M';
  SELECT cashier_id INTO v_cashier FROM cashier WHERE cashier_name = 'Cashier E. Uwimana';
  v_route := fn_get_route_id('NYABUGOGO', 'KAYONZA');
  SELECT COUNT(*) INTO v_tickets_0 FROM ticket;
  SELECT COUNT(*) INTO v_trips_0   FROM trip;
  DBMS_OUTPUT.PUT_LINE('Start: ' || v_tickets_0 || ' tickets, ' || v_trips_0 || ' trips');

  -- (a) ---------- failure part-way through a bulk insert ----------
  sp_add_trip(v_bus, v_route, v_day + 8/24, v_trip);
  sp_sell_ticket(v_trip, 'Alice', v_cashier, v_ticket);          -- earlier work, not committed

  BEGIN
    -- names 1 and 2 are inserted by the FORALL, name 3 (60 chars) breaks the
    -- 40-character column with ORA-12899; the package rolls back to its savepoint
    pkg_ticketing.sell_group(v_trip,
                             pkg_ticketing.t_name_list('Aline', 'Eric', RPAD('X', 60, 'X')),
                             v_cashier, v_ids);
    v_actual := 'no error'; v_msg := NULL;
  EXCEPTION WHEN OTHERS THEN v_actual := pkg_test_util.err_code(SQLCODE); v_msg := SQLERRM;
  END;
  pkg_test_util.log_result(c_suite, 'X01', 'TXN', 'group with a 60-char name fails on row 3', 'ORA-20005', v_actual, v_msg);

  SELECT COUNT(*) INTO v_num FROM ticket WHERE trip_id = v_trip;
  pkg_test_util.log_result(c_suite, 'X02', 'TXN', 'rows 1-2 of the group were undone; Alice (earlier work) kept',
                           '1 ticket on trip', v_num || ' ticket on trip');

  -- (b) ---------- caller's SAVEPOINT and ROLLBACK ----------
  SAVEPOINT before_second_sale;
  sp_sell_ticket(v_trip, 'Bosco', v_cashier, v_ticket);
  SELECT COUNT(*) INTO v_num FROM ticket WHERE trip_id = v_trip;   -- 2
  ROLLBACK TO before_second_sale;
  SELECT COUNT(*) INTO v_num2 FROM ticket WHERE trip_id = v_trip;  -- 1
  pkg_test_util.log_result(c_suite, 'X03', 'TXN', 'ROLLBACK TO SAVEPOINT removes only the sale after it',
                           '2 then 1', v_num || ' then ' || v_num2);

  ROLLBACK;                                                         -- the whole unfinished transaction
  SELECT COUNT(*) INTO v_num  FROM ticket;
  SELECT COUNT(*) INTO v_num2 FROM trip;
  pkg_test_util.log_result(c_suite, 'X04', 'TXN', 'ROLLBACK: trip and Alice are gone, counts back to start',
                           v_tickets_0 || ' tickets, ' || v_trips_0 || ' trips',
                           v_num || ' tickets, ' || v_num2 || ' trips');

  -- (c) ---------- COMMIT is the caller's decision ----------
  sp_add_trip(v_bus, v_route, v_day + 8/24, v_trip);
  sp_sell_ticket(v_trip, 'Claudine', v_cashier, v_ticket);
  COMMIT;                                                            -- the ticket is printed: make it permanent
  ROLLBACK;                                                          -- nothing left to undo
  SELECT COUNT(*) INTO v_num FROM ticket WHERE ticket_id = v_ticket;
  pkg_test_util.log_result(c_suite, 'X05', 'TXN', 'after COMMIT, a ROLLBACK cannot remove the sale', '1', TO_CHAR(v_num));

  -- clean up with a real business operation, committed by the caller
  pkg_ticketing.cancel_trip(v_trip, v_cancel, v_refund);
  COMMIT;
  SELECT COUNT(*) INTO v_num  FROM ticket;
  SELECT COUNT(*) INTO v_num2 FROM trip;
  pkg_test_util.log_result(c_suite, 'X06', 'TXN', 'cancel_trip + COMMIT returns the data to the start',
                           v_tickets_0 || ' tickets, ' || v_trips_0 || ' trips',
                           v_num || ' tickets, ' || v_num2 || ' trips');

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Suite stopped by an unexpected error: ' || SQLERRM);
END;
/

SELECT test_id, category, outcome, expected, actual FROM test_result WHERE suite = 'TRANSACTIONS' ORDER BY test_id;
