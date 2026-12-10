-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE FUNCTION fn_is_trip_bookable (
  p_trip_id IN trip.trip_id%TYPE,
  p_qty     IN NUMBER DEFAULT 1
) RETURN VARCHAR2
IS
  v_departure trip.departure_time%TYPE;
BEGIN
  IF p_qty IS NULL OR p_qty < 1 THEN
    RETURN 'N';
  END IF;

  SELECT departure_time
    INTO v_departure
    FROM trip
   WHERE trip_id = p_trip_id;

  IF SYSDATE >= v_departure - pkg_bt_const.c_sales_close_min / pkg_bt_const.c_minutes_per_day THEN
    RETURN 'N';
  END IF;

  IF fn_seats_left(p_trip_id) < p_qty THEN
    RETURN 'N';
  END IF;

  RETURN 'Y';

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN 'N';
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected,
      'fn_is_trip_bookable failed: ' || SQLERRM);
END fn_is_trip_bookable;
/

SHOW ERRORS FUNCTION fn_is_trip_bookable
