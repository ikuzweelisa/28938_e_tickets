-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db
-- Object     : sp_use_ticket
-- Purpose    : Marks a ticket as used when it is scanned at boarding, so the
--              same ticket cannot be used twice.
-- Parameters : p_ticket_id IN.
-- Errors     : ORA-20006 (no such ticket), ORA-20016 (already used).
-- Commit     : none here. The caller commits.

-- Add the column and refresh the view on an existing database (safe to re-run)
DECLARE
  v_count PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_count
    FROM user_tab_columns
   WHERE table_name = 'TICKET' AND column_name = 'USED_AT';
  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'ALTER TABLE ticket ADD (used_at DATE)';
  END IF;
END;
/

CREATE OR REPLACE VIEW vw_ticket_details AS
SELECT tk.ticket_id,
       tk.created_at                                AS issued_at,
       tk.customer_name,
       co.company_name,
       b.plate_no,
       r.origin,
       r.destination,
       r.fare                                       AS fare_rwf,
       t.departure_time,
       NVL(ca.cashier_name, '(not recorded)')       AS cashier_name,
       tk.used_at
  FROM ticket tk
  JOIN trip    t  ON t.trip_id      = tk.trip_id
  JOIN bus     b  ON b.bus_id       = t.bus_id
  JOIN company co ON co.company_id  = b.company_id
  JOIN route   r  ON r.route_id     = t.route_id
  LEFT JOIN cashier ca ON ca.cashier_id = tk.cashier_id;

CREATE OR REPLACE PROCEDURE sp_use_ticket (
  p_ticket_id IN ticket.ticket_id%TYPE
)
IS
  v_used_at ticket.used_at%TYPE;
BEGIN
  -- The row lock stops two scanners from accepting the same ticket
  BEGIN
    SELECT used_at INTO v_used_at
      FROM ticket
     WHERE ticket_id = p_ticket_id
       FOR UPDATE WAIT 5;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_ticket_not_found,
        'No ticket has that number.');
  END;

  IF v_used_at IS NOT NULL THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_ticket_used,
      'This ticket was already used on ' || TO_CHAR(v_used_at, 'YYYY-MM-DD HH24:MI') || '.');
  END IF;

  UPDATE ticket SET used_at = SYSDATE WHERE ticket_id = p_ticket_id;
END sp_use_ticket;
/

SHOW ERRORS PROCEDURE sp_use_ticket
