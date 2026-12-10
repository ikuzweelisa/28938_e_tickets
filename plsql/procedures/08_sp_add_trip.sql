-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db
-- Object     : sp_add_trip
-- Purpose    : The dispatcher schedules a departure: one bus on one route.
-- Parameters : p_bus_id, p_route_id, p_departure IN; p_trip_id OUT (new trip).
-- Rules      : departure at least c_trip_lead_min ahead; bus and route exist;
--              the bus has no other departure within c_bus_gap_min minutes.
-- Errors     : ORA-20008 bad departure, ORA-20010 bus missing,
--              ORA-20013 route missing, ORA-20009 bus already busy.
-- Commit     : none here. The caller commits (see plsql/README.md, Q5).

CREATE OR REPLACE PROCEDURE sp_add_trip (
  p_bus_id    IN  trip.bus_id%TYPE,
  p_route_id  IN  trip.route_id%TYPE,
  p_departure IN  trip.departure_time%TYPE,
  p_trip_id   OUT trip.trip_id%TYPE
)
IS
  v_exists   PLS_INTEGER;
  v_clashes  PLS_INTEGER;
  v_gap_days CONSTANT NUMBER := pkg_bt_const.c_bus_gap_min   / pkg_bt_const.c_minutes_per_day;
  v_lead     CONSTANT NUMBER := pkg_bt_const.c_trip_lead_min / pkg_bt_const.c_minutes_per_day;
BEGIN
  -- 1. Departure must be far enough in the future for tickets to be sold
  IF p_departure IS NULL OR p_departure < SYSDATE + v_lead THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_departure,
      'Departure must be at least ' || pkg_bt_const.c_trip_lead_min ||
      ' minutes from now (given: ' || NVL(TO_CHAR(p_departure, 'YYYY-MM-DD HH24:MI'), 'empty') || ').');
  END IF;

  -- 2. Bus and route must exist (clear messages instead of ORA-02291)
  BEGIN
    SELECT 1 INTO v_exists FROM bus WHERE bus_id = p_bus_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_not_found,
        'Bus ' || NVL(TO_CHAR(p_bus_id), '(empty)') || ' does not exist.');
  END;

  BEGIN
    SELECT 1 INTO v_exists FROM route WHERE route_id = p_route_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_route_not_found,
        'Route ' || NVL(TO_CHAR(p_route_id), '(empty)') || ' does not exist.');
  END;

  -- 3. One bus cannot be in two places: keep c_bus_gap_min between its departures
  SELECT COUNT(*)
    INTO v_clashes
    FROM trip
   WHERE bus_id = p_bus_id
     AND departure_time > p_departure - v_gap_days
     AND departure_time < p_departure + v_gap_days;

  IF v_clashes > 0 THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_busy,
      'Bus ' || p_bus_id || ' already has a departure within ' ||
      pkg_bt_const.c_bus_gap_min || ' minutes of ' || TO_CHAR(p_departure, 'YYYY-MM-DD HH24:MI') || '.');
  END IF;

  -- 4. Create the trip
  INSERT INTO trip (departure_time, bus_id, route_id)
  VALUES (p_departure, p_bus_id, p_route_id)
  RETURNING trip_id INTO p_trip_id;

EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN          -- uq_trip_bus_id_departure_time (two cashiers racing)
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_busy,
      'Bus ' || p_bus_id || ' already departs at ' || TO_CHAR(p_departure, 'YYYY-MM-DD HH24:MI') || '.');
  WHEN pkg_bt_const.e_fk_parent_missing THEN   -- bus or route deleted between check and insert
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_not_found,
      'The bus or route was removed while the trip was being scheduled. Try again.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                          -- already a clear business message
    END IF;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sp_add_trip failed: ' || SQLERRM);
END sp_add_trip;
/

SHOW ERRORS PROCEDURE sp_add_trip
