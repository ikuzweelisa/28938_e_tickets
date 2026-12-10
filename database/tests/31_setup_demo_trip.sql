-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON

DECLARE
  v_bus   bus.bus_id%TYPE;
  v_route route.route_id%TYPE;
  v_dep   DATE := TRUNC(SYSDATE) + 45 + 14/24;
  v_trip  trip.trip_id%TYPE;
  v_cash  cashier.cashier_id%TYPE;
BEGIN
  SELECT cashier_id INTO v_cash FROM cashier WHERE cashier_name = 'Cashier E. Uwimana';
  SELECT bus_id INTO v_bus FROM bus WHERE plate_no = 'RAA 708 M';
  v_route := fn_get_route_id('NYABUGOGO', 'KAYONZA');

  SELECT MAX(trip_id) INTO v_trip FROM trip
   WHERE bus_id = v_bus AND route_id = v_route AND departure_time = v_dep;

  IF v_trip IS NULL THEN
    pkg_bt_rule.set_test_date(DATE '2026-12-12');
    sp_add_trip(v_bus, v_route, v_dep, v_trip);
    COMMIT;
    pkg_bt_rule.clear_test_date;
  END IF;

  DBMS_OUTPUT.PUT_LINE('Demo trip ' || v_trip || ' departs ' || TO_CHAR(v_dep, 'YYYY-MM-DD HH24:MI') ||
                       ', seats left ' || fn_seats_left(v_trip));
  DBMS_OUTPUT.PUT_LINE('Use trip_id ' || v_trip || ' and cashier_id ' || v_cash ||
                       ' (Cashier E. Uwimana, VOLCANO) when 32_test_as_cashier.sql asks.');
EXCEPTION
  WHEN OTHERS THEN
    IF pkg_bt_rule.is_simulated = 'Y' THEN pkg_bt_rule.clear_test_date; END IF;
    ROLLBACK;
    RAISE;
END;
/
