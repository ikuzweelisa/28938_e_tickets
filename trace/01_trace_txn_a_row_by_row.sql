-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SET SERVEROUTPUT ON

EXEC pkg_bt_rule.set_test_date(DATE '2026-12-12')

ALTER SESSION SET tracefile_identifier = 'BT_TXN_A';
ALTER SESSION SET timed_statistics = TRUE;
ALTER SESSION SET statistics_level = ALL;

EXEC DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE)

DECLARE
  v_trip    trip.trip_id%TYPE;
  v_cashier cashier.cashier_id%TYPE;
  v_ticket  ticket.ticket_id%TYPE;
BEGIN
  SELECT t.trip_id INTO v_trip
    FROM trip t JOIN bus b ON b.bus_id = t.bus_id
   WHERE b.plate_no = 'RAA 708 M'
     AND t.departure_time = TRUNC(SYSDATE) + 45 + 14/24;
  SELECT cashier_id INTO v_cashier FROM cashier WHERE cashier_name = 'Cashier E. Uwimana';

  FOR i IN 1 .. 10 LOOP
    sp_sell_ticket(v_trip, 'Trace Passenger ' || i, v_cashier, v_ticket);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Sold 10 tickets one by one, last ticket ' || v_ticket);
  ROLLBACK;
END;
/

EXEC DBMS_SESSION.SESSION_TRACE_DISABLE

EXEC pkg_bt_rule.clear_test_date

-- Where the trace file is (copy this name into the tkprof command)
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';
