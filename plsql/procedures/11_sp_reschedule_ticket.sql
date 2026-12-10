-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db
-- Object     : sp_reschedule_ticket
-- Purpose    : A passenger asks to travel on a later bus of the same company
--              on the same route, keeping the ticket already paid for.
-- Parameters : p_ticket_id IN;
--              p_trip_id IN OUT: IN = the trip the passenger asked for,
--                                OUT = the trip the ticket was actually moved to.
--              If the requested trip is full or closed, the next departure of
--              the same company on the same route with a free seat is chosen.
-- Errors     : ORA-20006 ticket missing, ORA-20007 too late to move,
--              ORA-20001 requested trip missing, ORA-20014 other route/company,
--              ORA-20012 no later trip has a seat, ORA-20003 seat taken meanwhile.
-- Commit     : none here. The caller commits.

CREATE OR REPLACE PROCEDURE sp_reschedule_ticket (
  p_ticket_id IN     ticket.ticket_id%TYPE,
  p_trip_id   IN OUT trip.trip_id%TYPE
)
IS
  v_cur_trip    trip.trip_id%TYPE;
  v_cur_route   trip.route_id%TYPE;
  v_cur_dep     trip.departure_time%TYPE;
  v_cur_company bus.company_id%TYPE;
  v_req_route   trip.route_id%TYPE;
  v_req_dep     trip.departure_time%TYPE;
  v_req_company bus.company_id%TYPE;
  v_target      trip.trip_id%TYPE;
BEGIN
  -- 1. The ticket being moved (locked)
  BEGIN
    SELECT tk.trip_id, t.route_id, t.departure_time, b.company_id
      INTO v_cur_trip, v_cur_route, v_cur_dep, v_cur_company
      FROM ticket tk
      JOIN trip   t ON t.trip_id = tk.trip_id
      JOIN bus    b ON b.bus_id  = t.bus_id
     WHERE tk.ticket_id = p_ticket_id
       FOR UPDATE OF tk.ticket_id WAIT 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_ticket_not_found,
        'Ticket ' || NVL(TO_CHAR(p_ticket_id), '(empty)') || ' does not exist.');
  END;

  IF SYSDATE > v_cur_dep - pkg_bt_const.c_cancel_cutoff_min / pkg_bt_const.c_minutes_per_day THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_too_late,
      'Ticket ' || p_ticket_id || ' can no longer be moved: changes close ' ||
      pkg_bt_const.c_cancel_cutoff_min || ' minutes before departure.');
  END IF;

  -- 2. The trip the passenger asked for
  BEGIN
    SELECT t.route_id, t.departure_time, b.company_id
      INTO v_req_route, v_req_dep, v_req_company
      FROM trip t
      JOIN bus  b ON b.bus_id = t.bus_id
     WHERE t.trip_id = p_trip_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
        'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
  END;

  IF v_req_route <> v_cur_route OR v_req_company <> v_cur_company THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_mismatch,
      'Trip ' || p_trip_id || ' is on another route or run by another company. ' ||
      'Cancel the ticket and sell a new one instead.');
  END IF;

  IF p_trip_id = v_cur_trip THEN
    RETURN;                                   -- already on that trip: nothing to do
  END IF;

  -- 3. Requested trip, or the next suitable departure after it
  IF fn_is_trip_bookable(p_trip_id) = 'Y' THEN
    v_target := p_trip_id;
  ELSE
    BEGIN
      SELECT t.trip_id
        INTO v_target
        FROM trip t
        JOIN bus  b ON b.bus_id = t.bus_id
       WHERE t.route_id       = v_cur_route
         AND b.company_id     = v_cur_company
         AND t.trip_id       <> v_cur_trip
         AND t.departure_time >= v_req_dep
         AND fn_is_trip_bookable(t.trip_id) = 'Y'
       ORDER BY t.departure_time, t.trip_id
       FETCH FIRST 1 ROW ONLY;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_no_alternative,
          'Trip ' || p_trip_id || ' is not available and no later departure on this route has a free seat.');
    END;
  END IF;

  -- 4. Lock the target and re-check: a seat may have been sold meanwhile
  SELECT trip_id INTO v_target FROM trip WHERE trip_id = v_target FOR UPDATE WAIT 5;
  IF fn_seats_left(v_target) < 1 THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_full,
      'The last seat on trip ' || v_target || ' was just sold. Try again.');
  END IF;

  UPDATE ticket SET trip_id = v_target WHERE ticket_id = p_ticket_id;
  p_trip_id := v_target;

EXCEPTION
  WHEN pkg_bt_const.e_row_locked THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_busy,
      'The ticket or trip is being changed by another cashier. Try again.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sp_reschedule_ticket failed: ' || SQLERRM);
END sp_reschedule_ticket;
/

SHOW ERRORS PROCEDURE sp_reschedule_ticket
