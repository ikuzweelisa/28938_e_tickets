-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE PROCEDURE sp_log_attempt (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE,
  p_result    IN audit_log.result%TYPE,
  p_reason    IN audit_log.reason%TYPE DEFAULT NULL
)
IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (db_user, os_user, client_host, module, rule_date, simulated,
                         table_name, operation, result, reason)
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'),
          SYS_CONTEXT('USERENV', 'OS_USER'),
          SYS_CONTEXT('USERENV', 'HOST'),
          SYS_CONTEXT('USERENV', 'MODULE'),
          pkg_bt_rule.now,
          pkg_bt_rule.is_simulated,
          p_table, p_operation, p_result, SUBSTR(p_reason, 1, 400));
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END sp_log_attempt;
/

SHOW ERRORS PROCEDURE sp_log_attempt
