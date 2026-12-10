-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE FUNCTION fn_get_route_id (
  p_origin      IN route.origin%TYPE,
  p_destination IN route.destination%TYPE
) RETURN route.route_id%TYPE
IS
  v_route_id route.route_id%TYPE;
BEGIN
  SELECT route_id
    INTO v_route_id
    FROM route
   WHERE origin      = UPPER(TRIM(p_origin))
     AND destination = UPPER(TRIM(p_destination));

  RETURN v_route_id;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_route_not_found,
      'No route from ' || NVL(UPPER(TRIM(p_origin)), '(empty)') ||
      ' to ' || NVL(UPPER(TRIM(p_destination)), '(empty)') || ' exists.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected,
      'fn_get_route_id failed: ' || SQLERRM);
END fn_get_route_id;
/

SHOW ERRORS FUNCTION fn_get_route_id
