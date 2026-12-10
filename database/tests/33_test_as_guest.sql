-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb, USER AS username FROM dual;

DECLARE
  v_n NUMBER;
  PROCEDURE show (p_id IN VARCHAR2, p_what IN VARCHAR2, p_result IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 4) || RPAD(p_what, 36) || SUBSTR(p_result, 1, 120));
  END show;
BEGIN
  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM elysee_admin.vw_route_fares' INTO v_n;
    show('G1', 'Read route fares', 'ALLOWED (should not happen)');
  EXCEPTION WHEN OTHERS THEN show('G1', 'Read route fares', SQLERRM);
  END;

  BEGIN
    EXECUTE IMMEDIATE 'DECLARE t NUMBER; BEGIN elysee_admin.sp_sell_ticket(1, ''Guest'', 1, t); END;';
    show('G2', 'Sell a ticket', 'ALLOWED (should not happen)');
  EXCEPTION WHEN OTHERS THEN show('G2', 'Sell a ticket', SQLERRM);
  END;

  BEGIN
    EXECUTE IMMEDIATE 'DELETE FROM elysee_admin.ticket WHERE ROWNUM = 1';
    show('G3', 'Delete a ticket directly', 'ALLOWED (should not happen)');
    ROLLBACK;
  EXCEPTION WHEN OTHERS THEN show('G3', 'Delete a ticket directly', SQLERRM);
  END;

  BEGIN
    EXECUTE IMMEDIATE 'DECLARE c SYS_REFCURSOR; BEGIN c := elysee_admin.fn_search_trips(''NYABUGOGO'', ''KAYONZA''); END;';
    show('G4', 'Search trips', 'ALLOWED (should not happen)');
  EXCEPTION WHEN OTHERS THEN show('G4', 'Search trips', SQLERRM);
  END;
END;
/
