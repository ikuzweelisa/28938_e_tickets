-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE FUNCTION fn_search_trips (
  p_origin      IN VARCHAR2,
  p_destination IN VARCHAR2,
  p_sort_by     IN VARCHAR2 DEFAULT 'DEPARTURE'
) RETURN SYS_REFCURSOR
IS
  v_sql      VARCHAR2(1000);
  v_order_by VARCHAR2(60);
  v_cursor   SYS_REFCURSOR;
BEGIN
  IF LENGTH(p_origin) > 40 OR LENGTH(p_destination) > 40 THEN
    RAISE_APPLICATION_ERROR(pkg_bt_rule.c_err_bad_search,
      'Origin and destination must be at most 40 characters.');
  END IF;

  -- Whitelist: the only text ever added to the statement is one of these.
  v_order_by := CASE UPPER(TRIM(NVL(p_sort_by, 'DEPARTURE')))
                  WHEN 'DEPARTURE' THEN 't.departure_time'
                  WHEN 'SEATS'     THEN 'seats_left DESC, t.departure_time'
                  WHEN 'FARE'      THEN 'r.fare, t.departure_time'
                END;
  IF v_order_by IS NULL THEN
    RAISE_APPLICATION_ERROR(pkg_bt_rule.c_err_bad_search,
      'Sort must be DEPARTURE, SEATS or FARE.');
  END IF;

  v_sql := 'SELECT t.trip_id, r.origin, r.destination, t.departure_time, r.fare,' ||
           '       bt.seats - (SELECT COUNT(*) FROM ticket tk WHERE tk.trip_id = t.trip_id) AS seats_left' ||
           '  FROM trip t' ||
           '  JOIN route r     ON r.route_id     = t.route_id' ||
           '  JOIN bus b       ON b.bus_id       = t.bus_id' ||
           '  JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id' ||
           ' WHERE t.departure_time > SYSDATE' ||
           '   AND r.origin      = UPPER(TRIM(:o))' ||
           '   AND r.destination = UPPER(TRIM(:d))' ||
           ' ORDER BY ' || v_order_by;

  OPEN v_cursor FOR v_sql USING p_origin, p_destination;
  RETURN v_cursor;
END fn_search_trips;
/

SHOW ERRORS FUNCTION fn_search_trips
