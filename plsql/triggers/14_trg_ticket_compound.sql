-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE TRIGGER trg_ticket_compound
  FOR INSERT OR UPDATE OR DELETE ON ticket
  COMPOUND TRIGGER

  TYPE t_trip_set IS TABLE OF BOOLEAN INDEX BY VARCHAR2(20);
  g_trips     t_trip_set;
  g_rows      PLS_INTEGER := 0;
  g_operation VARCHAR2(10);

  BEFORE STATEMENT IS
  BEGIN
    g_trips.DELETE;
    g_rows := 0;
    g_operation := CASE WHEN INSERTING THEN 'INSERT'
                        WHEN UPDATING  THEN 'UPDATE'
                        ELSE                'DELETE' END;
    sp_check_dml_rule('TICKET', g_operation);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_rows := g_rows + 1;
    -- Only INSERT, or an UPDATE that moves a ticket, can add load to a trip.
    IF INSERTING OR (UPDATING AND :NEW.trip_id <> :OLD.trip_id) THEN
      g_trips(TO_CHAR(:NEW.trip_id)) := TRUE;
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    v_key   VARCHAR2(20);
    v_seats bus_type.seats%TYPE;
    v_sold  PLS_INTEGER;
  BEGIN
    v_key := g_trips.FIRST;
    WHILE v_key IS NOT NULL LOOP
      SELECT bt.seats
        INTO v_seats
        FROM trip t
        JOIN bus b       ON b.bus_id = t.bus_id
        JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
       WHERE t.trip_id = TO_NUMBER(v_key);

      SELECT COUNT(*) INTO v_sold FROM ticket WHERE trip_id = TO_NUMBER(v_key);

      IF v_sold > v_seats THEN
        sp_log_attempt('TICKET', g_operation, 'DENIED',
          'Trip ' || v_key || ' would have ' || v_sold || ' tickets for ' || v_seats || ' seats');
        RAISE_APPLICATION_ERROR(pkg_bt_rule.c_err_over_capacity,
          g_operation || ' on TICKET cancelled: trip ' || v_key || ' would have ' ||
          v_sold || ' tickets but the bus has only ' || v_seats || ' seats.' ||
          ' Your attempt was recorded in the audit log.');
      END IF;

      v_key := g_trips.NEXT(v_key);
    END LOOP;
    g_trips.DELETE;
  END AFTER STATEMENT;

END trg_ticket_compound;
/

SHOW ERRORS TRIGGER trg_ticket_compound
