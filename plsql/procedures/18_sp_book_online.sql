-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db
-- Object     : sp_book_online
-- Purpose    : A passenger books one ticket online. No cashier is recorded.
-- Parameters : p_trip_id, p_customer_name IN; p_ticket_id OUT.
-- Rules      : trip exists; sales still open; at least one seat left; name not
--              empty and fits the column.
-- Errors     : ORA-20001, -20002, -20003, -20005, -20015.
-- Commit     : none here. The caller commits.

CREATE OR REPLACE PROCEDURE sp_book_online (
  p_trip_id       IN  ticket.trip_id%TYPE,
  p_customer_name IN  ticket.customer_name%TYPE,
  p_ticket_id     OUT ticket.ticket_id%TYPE
)
IS
  v_name      ticket.customer_name%TYPE;
  v_departure trip.departure_time%TYPE;
BEGIN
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

  -- Lock the trip so the seat count below cannot change under us
  BEGIN
    SELECT departure_time INTO v_departure
      FROM trip
     WHERE trip_id = p_trip_id
       FOR UPDATE WAIT 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
        'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
  END;

  IF SYSDATE >= v_departure - pkg_bt_const.c_sales_close_min / pkg_bt_const.c_minutes_per_day THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_sales_closed,
      'Sales for trip ' || p_trip_id || ' are closed.');
  END IF;

  IF fn_seats_left(p_trip_id) < 1 THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_full,
      'Trip ' || p_trip_id || ' is full. Choose another departure.');
  END IF;

  INSERT INTO ticket (ticket_id, created_at, customer_name, trip_id, cashier_id)
  VALUES (seq_ticket_id.NEXTVAL, SYSDATE, v_name, p_trip_id, NULL)
  RETURNING ticket_id INTO p_ticket_id;

EXCEPTION
  WHEN pkg_bt_const.e_row_locked THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_busy,
      'Another booking is in progress on this trip. Try again in a moment.');
END sp_book_online;
/

SHOW ERRORS PROCEDURE sp_book_online
