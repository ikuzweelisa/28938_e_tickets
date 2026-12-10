-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db
-- Object     : sp_sell_ticket
-- Purpose    : A cashier sells one ticket at the counter (cash or MoMo).
--              This is the core task the system replaces paper tickets with.
-- Parameters : p_trip_id, p_customer_name, p_cashier_id IN; p_ticket_id OUT.
-- Rules      : trip exists; sales still open; at least one seat left; the
--              cashier works for the company that runs the bus; name not empty
--              and fits the column.
-- Locking    : the trip row is locked (FOR UPDATE WAIT 5) before seats are
--              counted, so two cashiers can never both sell the last seat.
-- Errors     : ORA-20001, -20002, -20003, -20004, -20005, -20015.
-- Commit     : none here. The caller commits after printing the ticket.

CREATE OR REPLACE PROCEDURE sp_sell_ticket (
  p_trip_id       IN  ticket.trip_id%TYPE,
  p_customer_name IN  ticket.customer_name%TYPE,
  p_cashier_id    IN  ticket.cashier_id%TYPE,
  p_ticket_id     OUT ticket.ticket_id%TYPE
)
IS
  v_name        ticket.customer_name%TYPE;   -- same size as the column, whatever it becomes
  v_departure   trip.departure_time%TYPE;
  v_bus_company bus.company_id%TYPE;
  v_cashier_co  cashier.company_id%TYPE;
BEGIN
  -- 1. Name: trimmed, not empty, fits the column (VALUE_ERROR if too long)
  BEGIN
    v_name := TRIM(p_customer_name);
  EXCEPTION
    WHEN VALUE_ERROR THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
        'Customer name is too long to print on a ticket.');
  END;
  IF v_name IS NULL THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name, 'Customer name is required.');
  END IF;

  -- 2. Lock the trip so the seat count below cannot change under us
  BEGIN
    SELECT t.departure_time, b.company_id
      INTO v_departure, v_bus_company
      FROM trip t
      JOIN bus  b ON b.bus_id = t.bus_id
     WHERE t.trip_id = p_trip_id
       FOR UPDATE OF t.trip_id WAIT 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
        'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
  END;

  -- 3. Sales close c_sales_close_min minutes before departure
  IF SYSDATE >= v_departure - pkg_bt_const.c_sales_close_min / pkg_bt_const.c_minutes_per_day THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_sales_closed,
      'Sales for trip ' || p_trip_id || ' closed ' || pkg_bt_const.c_sales_close_min ||
      ' minutes before its departure at ' || TO_CHAR(v_departure, 'YYYY-MM-DD HH24:MI') || '.');
  END IF;

  -- 4. Capacity
  IF fn_seats_left(p_trip_id) < 1 THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_full,
      'Trip ' || p_trip_id || ' is full. Offer the passenger another departure.');
  END IF;

  -- 5. Cashier must exist and belong to the bus company
  IF p_cashier_id IS NULL THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_cashier, 'A cashier is required to sell a ticket.');
  END IF;
  BEGIN
    SELECT company_id INTO v_cashier_co FROM cashier WHERE cashier_id = p_cashier_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_cashier,
        'Cashier ' || p_cashier_id || ' does not exist.');
  END;
  IF v_cashier_co <> v_bus_company THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_cashier,
      'Cashier ' || p_cashier_id || ' works for another company and cannot sell on this bus.');
  END IF;

  -- 6. Issue the ticket
  INSERT INTO ticket (ticket_id, created_at, customer_name, trip_id, cashier_id)
  VALUES (seq_ticket_id.NEXTVAL, SYSDATE, v_name, p_trip_id, p_cashier_id)
  RETURNING ticket_id INTO p_ticket_id;

EXCEPTION
  WHEN pkg_bt_const.e_row_locked THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_busy,
      'Another cashier is selling on trip ' || p_trip_id || ' right now. Try again in a moment.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sp_sell_ticket failed: ' || SQLERRM);
END sp_sell_ticket;
/

SHOW ERRORS PROCEDURE sp_sell_ticket
