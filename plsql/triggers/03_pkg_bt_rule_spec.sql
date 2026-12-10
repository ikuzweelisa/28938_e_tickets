-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE PACKAGE pkg_bt_rule AUTHID DEFINER AS

  c_err_weekday       CONSTANT PLS_INTEGER := -20101;  -- change attempted Monday-Friday
  c_err_holiday       CONSTANT PLS_INTEGER := -20102;  -- change attempted on a public holiday
  c_err_over_capacity CONSTANT PLS_INTEGER := -20103;  -- more tickets than seats on a trip
  c_err_audit_locked  CONSTANT PLS_INTEGER := -20104;  -- UPDATE/DELETE on AUDIT_LOG
  c_err_not_owner     CONSTANT PLS_INTEGER := -20105;  -- someone else tried to move the clock
  c_err_bad_search    CONSTANT PLS_INTEGER := -20110;  -- rejected search input

  PROCEDURE set_test_date (p_date IN DATE);
  PROCEDURE clear_test_date;
  FUNCTION  now          RETURN DATE;
  FUNCTION  is_simulated RETURN VARCHAR2;   -- 'Y' or 'N'

END pkg_bt_rule;
/

SHOW ERRORS PACKAGE pkg_bt_rule
