-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE PACKAGE pkg_bt_const AUTHID DEFINER AS

  c_sales_close_min    CONSTANT PLS_INTEGER := 5;    -- ticket sales stop 5 min before departure (latest sale in the data: 5 min before)
  c_cancel_cutoff_min  CONSTANT PLS_INTEGER := 30;   -- cancel / move a ticket up to 30 min before departure
  c_cancel_fee_pct     CONSTANT NUMBER(5,2) := 10;   -- passenger cancellation fee, % of the fare
  c_max_group_size     CONSTANT PLS_INTEGER := 10;   -- most tickets one group booking may hold
  c_trip_lead_min      CONSTANT PLS_INTEGER := 60;   -- a new trip must be scheduled at least 60 min ahead
  c_bus_gap_min        CONSTANT PLS_INTEGER := 120;  -- one bus needs 120 min between departures (shortest gap in the data: 135)
  c_bulk_limit         CONSTANT PLS_INTEGER := 100;  -- rows per BULK COLLECT fetch
  c_lock_wait_sec      CONSTANT PLS_INTEGER := 5;    -- documentation only: FOR UPDATE WAIT needs a literal
  c_minutes_per_day    CONSTANT PLS_INTEGER := 1440; -- converts minutes into DATE arithmetic

  -- ---------- Application error codes (-20000 to -20999) ----------
  c_err_trip_not_found   CONSTANT PLS_INTEGER := -20001;
  c_err_sales_closed     CONSTANT PLS_INTEGER := -20002;
  c_err_trip_full        CONSTANT PLS_INTEGER := -20003;
  c_err_bad_cashier      CONSTANT PLS_INTEGER := -20004;
  c_err_bad_name         CONSTANT PLS_INTEGER := -20005;
  c_err_ticket_not_found CONSTANT PLS_INTEGER := -20006;
  c_err_too_late         CONSTANT PLS_INTEGER := -20007;
  c_err_bad_departure    CONSTANT PLS_INTEGER := -20008;
  c_err_bus_busy         CONSTANT PLS_INTEGER := -20009;
  c_err_bus_not_found    CONSTANT PLS_INTEGER := -20010;
  c_err_bad_group_size   CONSTANT PLS_INTEGER := -20011;
  c_err_no_alternative   CONSTANT PLS_INTEGER := -20012;
  c_err_route_not_found  CONSTANT PLS_INTEGER := -20013;
  c_err_trip_mismatch    CONSTANT PLS_INTEGER := -20014;
  c_err_trip_busy        CONSTANT PLS_INTEGER := -20015;
  c_err_ticket_used      CONSTANT PLS_INTEGER := -20016;
  c_err_unexpected       CONSTANT PLS_INTEGER := -20099;

  -- ---------- User-defined exceptions bound to the codes above ----------
  -- (PRAGMA EXCEPTION_INIT only accepts literals, so the numbers repeat here)
  e_trip_not_found   EXCEPTION; PRAGMA EXCEPTION_INIT(e_trip_not_found,   -20001);
  e_sales_closed     EXCEPTION; PRAGMA EXCEPTION_INIT(e_sales_closed,     -20002);
  e_trip_full        EXCEPTION; PRAGMA EXCEPTION_INIT(e_trip_full,        -20003);
  e_bad_cashier      EXCEPTION; PRAGMA EXCEPTION_INIT(e_bad_cashier,      -20004);
  e_bad_name         EXCEPTION; PRAGMA EXCEPTION_INIT(e_bad_name,         -20005);
  e_ticket_not_found EXCEPTION; PRAGMA EXCEPTION_INIT(e_ticket_not_found, -20006);
  e_too_late         EXCEPTION; PRAGMA EXCEPTION_INIT(e_too_late,         -20007);
  e_bad_departure    EXCEPTION; PRAGMA EXCEPTION_INIT(e_bad_departure,    -20008);
  e_bus_busy         EXCEPTION; PRAGMA EXCEPTION_INIT(e_bus_busy,         -20009);
  e_bus_not_found    EXCEPTION; PRAGMA EXCEPTION_INIT(e_bus_not_found,    -20010);
  e_bad_group_size   EXCEPTION; PRAGMA EXCEPTION_INIT(e_bad_group_size,   -20011);
  e_no_alternative   EXCEPTION; PRAGMA EXCEPTION_INIT(e_no_alternative,   -20012);
  e_route_not_found  EXCEPTION; PRAGMA EXCEPTION_INIT(e_route_not_found,  -20013);
  e_trip_mismatch    EXCEPTION; PRAGMA EXCEPTION_INIT(e_trip_mismatch,    -20014);
  e_trip_busy        EXCEPTION; PRAGMA EXCEPTION_INIT(e_trip_busy,        -20015);

  -- ---------- Oracle errors given readable names ----------
  e_check_violated    EXCEPTION; PRAGMA EXCEPTION_INIT(e_check_violated,    -2290);  -- CHECK constraint failed
  e_fk_parent_missing EXCEPTION; PRAGMA EXCEPTION_INIT(e_fk_parent_missing, -2291);  -- parent key not found
  e_child_rows_exist  EXCEPTION; PRAGMA EXCEPTION_INIT(e_child_rows_exist,  -2292);  -- child record found
  e_value_too_large   EXCEPTION; PRAGMA EXCEPTION_INIT(e_value_too_large,   -12899); -- value too large for column
  e_row_locked        EXCEPTION; PRAGMA EXCEPTION_INIT(e_row_locked,        -30006); -- FOR UPDATE WAIT timed out

END pkg_bt_const;
/

SHOW ERRORS PACKAGE pkg_bt_const
