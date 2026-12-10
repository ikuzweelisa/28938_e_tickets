-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE FUNCTION fn_refund_amount (
  p_ticket_id IN ticket.ticket_id%TYPE
) RETURN NUMBER
IS
  v_fare route.fare%TYPE;
BEGIN
  SELECT r.fare
    INTO v_fare
    FROM ticket tk
    JOIN trip   t ON t.trip_id  = tk.trip_id
    JOIN route  r ON r.route_id = t.route_id
   WHERE tk.ticket_id = p_ticket_id;

  RETURN v_fare - ROUND(v_fare * pkg_bt_const.c_cancel_fee_pct / 100);

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_ticket_not_found,
      'Ticket ' || NVL(TO_CHAR(p_ticket_id), '(empty)') || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected,
      'fn_refund_amount failed: ' || SQLERRM);
END fn_refund_amount;
/

SHOW ERRORS FUNCTION fn_refund_amount
