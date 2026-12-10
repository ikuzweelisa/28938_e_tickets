-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE FUNCTION fn_seats_left (
  p_trip_id IN trip.trip_id%TYPE
) RETURN NUMBER
IS
  v_seats bus_type.seats%TYPE;
  v_sold  NUMBER;
BEGIN
  SELECT bt.seats
    INTO v_seats
    FROM trip t
    JOIN bus      b  ON b.bus_id       = t.bus_id
    JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
   WHERE t.trip_id = p_trip_id;

  SELECT COUNT(*)
    INTO v_sold
    FROM ticket
   WHERE trip_id = p_trip_id;

  RETURN v_seats - v_sold;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
      'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected,
      'fn_seats_left failed: ' || SQLERRM);
END fn_seats_left;
/

SHOW ERRORS FUNCTION fn_seats_left
