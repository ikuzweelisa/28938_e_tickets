-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE PACKAGE BODY pkg_ticketing AS

  -- =====================================================================
  -- Private cursors
  -- =====================================================================
  CURSOR cur_trip_tickets (cp_trip_id trip.trip_id%TYPE) IS
    SELECT tk.ticket_id
      FROM ticket tk
     WHERE tk.trip_id = cp_trip_id
       FOR UPDATE;

  CURSOR cur_manifest (cp_trip_id trip.trip_id%TYPE) IS
    SELECT tk.ticket_id,
           tk.customer_name,
           tk.created_at,
           NVL(ca.cashier_name, '(not recorded)') AS cashier_name
      FROM ticket tk
      LEFT JOIN cashier ca ON ca.cashier_id = tk.cashier_id
     WHERE tk.trip_id = cp_trip_id
     ORDER BY tk.created_at, tk.ticket_id;

  -- =====================================================================
  -- Private subprograms (not in the spec, so nobody outside can call them)
  -- =====================================================================

  -- Locks the trip row and returns what the callers need about it.
  PROCEDURE lock_trip (
    p_trip_id    IN  trip.trip_id%TYPE,
    p_departure  OUT trip.departure_time%TYPE,
    p_company_id OUT bus.company_id%TYPE,
    p_seats      OUT bus_type.seats%TYPE
  ) IS
  BEGIN
    SELECT t.departure_time, b.company_id, bt.seats
      INTO p_departure, p_company_id, p_seats
      FROM trip t
      JOIN bus      b  ON b.bus_id       = t.bus_id
      JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
     WHERE t.trip_id = p_trip_id
       FOR UPDATE OF t.trip_id WAIT 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
        'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
    WHEN pkg_bt_const.e_row_locked THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_busy,
        'Another cashier is working on trip ' || p_trip_id || '. Try again in a moment.');
  END lock_trip;

  -- The cashier must exist and work for the company that runs the bus.
  PROCEDURE check_cashier (
    p_cashier_id IN cashier.cashier_id%TYPE,
    p_company_id IN bus.company_id%TYPE
  ) IS
    v_company cashier.company_id%TYPE;
  BEGIN
    IF p_cashier_id IS NULL THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_cashier, 'A cashier is required to sell tickets.');
    END IF;
    SELECT company_id INTO v_company FROM cashier WHERE cashier_id = p_cashier_id;
    IF v_company <> p_company_id THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_cashier,
        'Cashier ' || p_cashier_id || ' works for another company and cannot sell on this bus.');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_cashier,
        'Cashier ' || p_cashier_id || ' does not exist.');
  END check_cashier;

  -- Copies the names into a dense, trimmed list and rejects empty names.
  FUNCTION dense_names (
    p_names IN t_name_list
  ) RETURN t_name_list IS
    v_out t_name_list := t_name_list();
    v_idx PLS_INTEGER := p_names.FIRST;
  BEGIN
    WHILE v_idx IS NOT NULL LOOP
      v_out.EXTEND;
      v_out(v_out.LAST) := TRIM(p_names(v_idx));
      IF v_out(v_out.LAST) IS NULL THEN
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
          'Name number ' || v_out.LAST || ' in the group is empty.');
      END IF;
      v_idx := p_names.NEXT(v_idx);
    END LOOP;
    RETURN v_out;
  END dense_names;

  -- =====================================================================
  -- Public subprograms
  -- =====================================================================

  FUNCTION occupancy_pct (
    p_trip_id IN trip.trip_id%TYPE
  ) RETURN NUMBER IS
    v_seats bus_type.seats%TYPE;
  BEGIN
    SELECT bt.seats
      INTO v_seats
      FROM trip t
      JOIN bus      b  ON b.bus_id       = t.bus_id
      JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
     WHERE t.trip_id = p_trip_id;

    RETURN ROUND(100 * (v_seats - fn_seats_left(p_trip_id)) / v_seats, 1);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
        'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'occupancy_pct failed: ' || SQLERRM);
  END occupancy_pct;


  PROCEDURE sell_group (
    p_trip_id    IN  trip.trip_id%TYPE,
    p_names      IN  t_name_list,
    p_cashier_id IN  cashier.cashier_id%TYPE,
    p_ticket_ids OUT t_ticket_id_list
  ) IS
    v_departure     trip.departure_time%TYPE;
    v_company       bus.company_id%TYPE;
    v_seats         bus_type.seats%TYPE;
    v_seats_left    NUMBER;
    v_names         t_name_list;
    v_savepoint_set BOOLEAN := FALSE;
    v_code          PLS_INTEGER;
    v_msg           VARCHAR2(4000);
  BEGIN
    -- 1. Group size
    IF p_names IS NULL OR p_names.COUNT = 0 OR p_names.COUNT > pkg_bt_const.c_max_group_size THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_group_size,
        'A group booking needs 1 to ' || pkg_bt_const.c_max_group_size ||
        ' names; received ' || CASE WHEN p_names IS NULL THEN 0 ELSE p_names.COUNT END || '.');
    END IF;

    -- 2. Trip: lock, still on sale, enough seats for the whole group
    lock_trip(p_trip_id, v_departure, v_company, v_seats);

    IF SYSDATE >= v_departure - pkg_bt_const.c_sales_close_min / pkg_bt_const.c_minutes_per_day THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_sales_closed,
        'Sales for trip ' || p_trip_id || ' have closed (departure ' ||
        TO_CHAR(v_departure, 'YYYY-MM-DD HH24:MI') || ').');
    END IF;

    v_seats_left := fn_seats_left(p_trip_id);
    IF p_names.COUNT > v_seats_left THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_full,
        'Trip ' || p_trip_id || ' has only ' || v_seats_left || ' seat(s) left; the group needs ' ||
        p_names.COUNT || '. No ticket was sold.');
    END IF;

    -- 3. Cashier and names
    check_cashier(p_cashier_id, v_company);
    v_names := dense_names(p_names);

    -- 4. Insert every ticket in one bulk statement.
    --    If row 3 fails (e.g. ORA-12899 name too long), rows 1-2 are already
    --    in the table; ROLLBACK TO the savepoint removes them again.
    SAVEPOINT sp_sell_group;
    v_savepoint_set := TRUE;

    FORALL i IN 1 .. v_names.COUNT
      INSERT INTO ticket (ticket_id, created_at, customer_name, trip_id, cashier_id)
      VALUES (seq_ticket_id.NEXTVAL, SYSDATE, v_names(i), p_trip_id, p_cashier_id)
      RETURNING ticket_id BULK COLLECT INTO p_ticket_ids;

  EXCEPTION
    WHEN OTHERS THEN
      v_code := SQLCODE;
      v_msg  := SQLERRM;
      IF v_savepoint_set THEN
        ROLLBACK TO sp_sell_group;          -- undo only this group, keep the caller's earlier work
      END IF;
      p_ticket_ids := NULL;

      IF v_code = -12899 THEN               -- pkg_bt_const.e_value_too_large
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
          'One of the names is too long to print on a ticket. No ticket in this group was sold.');
      ELSIF v_code = -2290 THEN             -- pkg_bt_const.e_check_violated
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
          'One of the names breaks a ticket rule. No ticket in this group was sold.');
      ELSIF v_code BETWEEN -20999 AND -20000 THEN
        RAISE;
      ELSE
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sell_group failed: ' || v_msg);
      END IF;
  END sell_group;


  PROCEDURE cancel_trip (
    p_trip_id           IN  trip.trip_id%TYPE,
    p_tickets_cancelled OUT PLS_INTEGER,
    p_refund_total      OUT NUMBER
  ) IS
    TYPE t_id_tab IS TABLE OF ticket.ticket_id%TYPE;
    v_ids           t_id_tab;
    v_departure     trip.departure_time%TYPE;
    v_company       bus.company_id%TYPE;
    v_seats         bus_type.seats%TYPE;
    v_fare          route.fare%TYPE;
    v_savepoint_set BOOLEAN := FALSE;
    v_code          PLS_INTEGER;
    v_msg           VARCHAR2(4000);
  BEGIN
    p_tickets_cancelled := 0;
    p_refund_total      := 0;

    -- 1. Lock the trip; a trip that has left cannot be cancelled
    lock_trip(p_trip_id, v_departure, v_company, v_seats);

    IF v_departure <= SYSDATE THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_sales_closed,
        'Trip ' || p_trip_id || ' already departed at ' ||
        TO_CHAR(v_departure, 'YYYY-MM-DD HH24:MI') || ' and cannot be cancelled.');
    END IF;

    SELECT r.fare INTO v_fare
      FROM trip t JOIN route r ON r.route_id = t.route_id
     WHERE t.trip_id = p_trip_id;

    SAVEPOINT sp_cancel_trip;
    v_savepoint_set := TRUE;

    -- 2. Bulk: fetch up to c_bulk_limit ticket ids, delete them in one FORALL.
    --    One switch between PL/SQL and SQL per 100 rows instead of per row.
    OPEN cur_trip_tickets(p_trip_id);
    LOOP
      FETCH cur_trip_tickets BULK COLLECT INTO v_ids LIMIT pkg_bt_const.c_bulk_limit;
      EXIT WHEN v_ids.COUNT = 0;

      FORALL i IN 1 .. v_ids.COUNT
        DELETE FROM ticket WHERE ticket_id = v_ids(i);

      p_tickets_cancelled := p_tickets_cancelled + SQL%ROWCOUNT;
    END LOOP;
    CLOSE cur_trip_tickets;

    -- 3. Full refund: the company, not the passenger, cancelled the trip
    p_refund_total := p_tickets_cancelled * v_fare;

    -- 4. Remove the trip itself (its tickets are gone, so NO ACTION allows it)
    DELETE FROM trip WHERE trip_id = p_trip_id;

  EXCEPTION
    WHEN OTHERS THEN
      v_code := SQLCODE;
      v_msg  := SQLERRM;
      IF cur_trip_tickets%ISOPEN THEN
        CLOSE cur_trip_tickets;
      END IF;
      IF v_savepoint_set THEN
        ROLLBACK TO sp_cancel_trip;         -- tickets come back, trip stays
      END IF;
      p_tickets_cancelled := 0;
      p_refund_total      := 0;

      IF v_code BETWEEN -20999 AND -20000 THEN
        RAISE;
      ELSIF v_code = -2292 THEN             -- pkg_bt_const.e_child_rows_exist
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected,
          'Trip ' || p_trip_id || ' still has dependent records and was not cancelled.');
      ELSE
        RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'cancel_trip failed: ' || v_msg);
      END IF;
  END cancel_trip;


  PROCEDURE print_manifest (
    p_trip_id IN trip.trip_id%TYPE
  ) IS
    v_header VARCHAR2(1000);
    v_count  PLS_INTEGER := 0;
  BEGIN
    SELECT 'Trip ' || t.trip_id || ' | ' || r.origin || ' -> ' || r.destination ||
           ' | ' || TO_CHAR(t.departure_time, 'YYYY-MM-DD HH24:MI') ||
           ' | ' || b.plate_no || ' | ' || co.company_name
      INTO v_header
      FROM trip t
      JOIN route   r  ON r.route_id    = t.route_id
      JOIN bus     b  ON b.bus_id      = t.bus_id
      JOIN company co ON co.company_id = b.company_id
     WHERE t.trip_id = p_trip_id;

    DBMS_OUTPUT.PUT_LINE(v_header);

    FOR rec IN cur_manifest(p_trip_id) LOOP
      v_count := v_count + 1;
      DBMS_OUTPUT.PUT_LINE(LPAD(v_count, 3) || '. ' || RPAD(rec.customer_name, 20) ||
                           ' ticket ' || rec.ticket_id || ' | sold by ' || rec.cashier_name);
    END LOOP;

    IF v_count = 0 THEN
      DBMS_OUTPUT.PUT_LINE('   No passengers booked yet.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('Passengers: ' || v_count || ' | Occupancy: ' || occupancy_pct(p_trip_id) || '%');

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_trip_not_found,
        'Trip ' || NVL(TO_CHAR(p_trip_id), '(empty)') || ' does not exist.');
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'print_manifest failed: ' || SQLERRM);
  END print_manifest;

END pkg_ticketing;
/

SHOW ERRORS PACKAGE BODY pkg_ticketing
