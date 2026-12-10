-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE TRIGGER trg_audit_log_protect
  BEFORE UPDATE OR DELETE ON audit_log
DECLARE
  v_operation VARCHAR2(10) := CASE WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
BEGIN
  sp_log_attempt('AUDIT_LOG', v_operation, 'DENIED', 'The audit log is append-only');
  RAISE_APPLICATION_ERROR(pkg_bt_rule.c_err_audit_locked,
    v_operation || ' on AUDIT_LOG is not allowed: the audit log can only grow.' ||
    ' Your attempt was recorded in the audit log.');
END trg_audit_log_protect;
/

SHOW ERRORS TRIGGER trg_audit_log_protect
