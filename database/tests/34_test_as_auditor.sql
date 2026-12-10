-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb, USER AS username FROM dual;

-- A1: read the evidence (attempts made by the other accounts)
COLUMN db_user    FORMAT A14
COLUMN table_name FORMAT A10
COLUMN reason     FORMAT A60
SELECT audit_id, db_user, TO_CHAR(action_time, 'YYYY-MM-DD HH24:MI:SS') AS action_time,
       table_name, operation, result, reason
  FROM elysee_admin.audit_log
 WHERE db_user <> 'ELYSEE_ADMIN'
 ORDER BY audit_id DESC
 FETCH FIRST 20 ROWS ONLY;

DECLARE
  v_n NUMBER;
  PROCEDURE show (p_id IN VARCHAR2, p_what IN VARCHAR2, p_result IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 4) || RPAD(p_what, 36) || SUBSTR(p_result, 1, 120));
  END show;
BEGIN
  BEGIN
    EXECUTE IMMEDIATE 'DELETE FROM elysee_admin.audit_log WHERE db_user = ''BT_CASHIER''';
    show('A2', 'Delete the cashier''s audit rows', 'ALLOWED (should not happen)');
    ROLLBACK;
  EXCEPTION WHEN OTHERS THEN show('A2', 'Delete the cashier''s audit rows', SQLERRM);
  END;

  BEGIN
    EXECUTE IMMEDIATE 'UPDATE elysee_admin.audit_log SET result = ''ALLOWED''';
    show('A3', 'Rewrite DENIED as ALLOWED', 'ALLOWED (should not happen)');
    ROLLBACK;
  EXCEPTION WHEN OTHERS THEN show('A3', 'Rewrite DENIED as ALLOWED', SQLERRM);
  END;

  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM elysee_admin.ticket' INTO v_n;
    show('A4', 'Read TICKET', 'ALLOWED (should not happen)');
  EXCEPTION WHEN OTHERS THEN show('A4', 'Read TICKET', SQLERRM);
  END;
END;
/
