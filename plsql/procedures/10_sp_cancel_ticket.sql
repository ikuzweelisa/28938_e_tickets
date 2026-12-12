-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE PROCEDURE sp_cancel_ticket (
  p_ticket_id IN  ticket.ticket_id%TYPE,
  p_refund    OUT NUMBER
)
IS
  v_departure trip.departure_time%TYPE;
BEGIN
  p_refund := 0;

  -- 1. Find and lock the ticket
  BEGIN
    SELECT t.departure_time
      INTO v_departure
      FROM ticket tk
      JOIN trip   t ON t.trip_id = tk.trip_id
     WHERE tk.ticket_id = p_ticket_id
       FOR UPDATE OF tk.ticket_id WAIT 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_ticket_not_found,
        'Ticket ' || NVL(TO_CHAR(p_ticket_id), '(empty)') || ' does not exist.');
  END;

  -- 2. Cut-off: exactly at the cut-off is still allowed
  IF SYSDATE > v_departure - pkg_bt_const.c_cancel_cutoff_min / pkg_bt_const.c_minutes_per_day THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_too_late,
      'Ticket ' || p_ticket_id || ' can no longer be cancelled: cancellations close ' ||
      pkg_bt_const.c_cancel_cutoff_min || ' minutes before departure (' ||
      TO_CHAR(v_departure, 'YYYY-MM-DD HH24:MI') || ').');
  END IF;

  -- 3. Work out the refund before the row disappears, then free the seat
  p_refund := fn_refund_amount(p_ticket_id);

  DELETE FROM ticket WHERE ticket_id = p_ticket_id;

EXCEPTION
  WHEN pkg_bt_const.e_row_locked THEN
    p_refund := 0;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_busy,
      'Ticket ' || p_ticket_id || ' is being changed by another cashier. Try again.');
  WHEN OTHERS THEN
    p_refund := 0;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sp_cancel_ticket failed: ' || SQLERRM);
END sp_cancel_ticket;
/

SHOW ERRORS PROCEDURE sp_cancel_ticket
