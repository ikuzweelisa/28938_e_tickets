-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE FUNCTION fn_trip_revenue (
  p_trip_id IN trip.trip_id%TYPE
) RETURN NUMBER
IS
  v_fare route.fare%TYPE;
  v_sold NUMBER;
BEGIN
  SELECT r.fare
    INTO v_fare
    FROM trip  t
    JOIN route r ON r.route_id = t.route_id
   WHERE t.trip_id = p_trip_id;

  SELECT COUNT(*)
    INTO v_sold
    FROM ticket
   WHERE trip_id = p_trip_id;

  RETURN v_sold * v_fare;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
      'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected,
      'fn_trip_revenue failed: ' || SQLERRM);
END fn_trip_revenue;
/

SHOW ERRORS FUNCTION fn_trip_revenue
