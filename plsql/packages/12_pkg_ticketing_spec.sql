-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE PACKAGE pkg_ticketing AUTHID DEFINER AS

  -- is defined as VARCHAR2(4000) to accommodate the longest possible name.
  TYPE t_name_list      IS TABLE OF VARCHAR2(4000);
  TYPE t_ticket_id_list IS TABLE OF ticket.ticket_id%TYPE;

  PROCEDURE sell_group (
    p_trip_id    IN  trip.trip_id%TYPE,
    p_names      IN  t_name_list,
    p_cashier_id IN  cashier.cashier_id%TYPE,
    p_ticket_ids OUT t_ticket_id_list
  );

  -- Cancel a trip that will not run (breakdown, road closed): every ticket is
  -- refunded in full and deleted, then the trip is deleted. All or none.
  PROCEDURE cancel_trip (
    p_trip_id           IN  trip.trip_id%TYPE,
    p_tickets_cancelled OUT PLS_INTEGER,
    p_refund_total      OUT NUMBER
  );

  -- Print the passenger list the dispatcher checks at boarding (DBMS_OUTPUT).
  PROCEDURE print_manifest (
    p_trip_id IN trip.trip_id%TYPE
  );

  -- Percentage of seats sold on a trip, one decimal.
  FUNCTION occupancy_pct (
    p_trip_id IN trip.trip_id%TYPE
  ) RETURN NUMBER;

END pkg_ticketing;
/

SHOW ERRORS PACKAGE pkg_ticketing
