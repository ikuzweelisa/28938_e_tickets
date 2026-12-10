-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE PROCEDURE sp_check_dml_rule (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE
)
IS
  v_reason audit_log.reason%TYPE;
BEGIN
  v_reason := fn_restriction_reason;

  IF v_reason IS NULL THEN
    sp_log_attempt(p_table, p_operation, 'ALLOWED');
    RETURN;
  END IF;

  sp_log_attempt(p_table, p_operation, 'DENIED', v_reason);

  RAISE_APPLICATION_ERROR(
    CASE WHEN v_reason LIKE 'Public holiday%' THEN pkg_bt_rule.c_err_holiday
         ELSE pkg_bt_rule.c_err_weekday END,
    p_operation || ' on ' || p_table || ' is not allowed today: ' || v_reason ||
    '. Data can only be changed on a Saturday or Sunday that is not a public holiday.' ||
    ' Your attempt was recorded in the audit log.');
END sp_check_dml_rule;
/

SHOW ERRORS PROCEDURE sp_check_dml_rule
