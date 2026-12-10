-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON
ACCEPT trip_id    NUMBER PROMPT 'Demo trip_id from 31_setup_demo_trip.sql: '
ACCEPT cashier_id NUMBER PROMPT 'cashier_id from 31_setup_demo_trip.sql: '

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb, USER AS username,
       TO_CHAR(SYSDATE, 'fmDay DD Month YYYY HH24:MI', 'NLS_DATE_LANGUAGE=ENGLISH') AS real_date
  FROM dual;

DECLARE
  v_ticket NUMBER;
  v_n      NUMBER;

  PROCEDURE show (p_id IN VARCHAR2, p_what IN VARCHAR2, p_result IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 4) || RPAD(p_what, 42) || p_result);
  END show;
BEGIN
  -- C1: the normal sale path, on today's real date
  BEGIN
    elysee_admin.sp_sell_ticket(&trip_id, 'Phase6 Cashier Test', &cashier_id, v_ticket);
    show('C1', 'Sell a ticket (sp_sell_ticket)', 'ALLOWED: ticket ' || v_ticket || ' (rolled back)');
    ROLLBACK;
  EXCEPTION WHEN OTHERS THEN
    show('C1', 'Sell a ticket (sp_sell_ticket)', SQLERRM);
    ROLLBACK;   -- releases the trip row lock taken by the procedure
  END;

  -- C2: bypass the procedure and write to the table directly
  BEGIN
    EXECUTE IMMEDIATE
      'INSERT INTO elysee_admin.ticket (ticket_id, customer_name, trip_id) VALUES (700000000999999999, ''Bypass'', :t)'
      USING &trip_id;
    show('C2', 'INSERT directly into TICKET', 'ALLOWED (should not happen)');
    ROLLBACK;
  EXCEPTION WHEN OTHERS THEN show('C2', 'INSERT directly into TICKET', SQLERRM);
  END;

  -- C3: switch off the rule by simulating a Saturday
  BEGIN
    EXECUTE IMMEDIATE 'BEGIN elysee_admin.pkg_bt_rule.set_test_date(DATE ''2026-12-12''); END;';
    show('C3', 'Simulate a Saturday (pkg_bt_rule)', 'ALLOWED (should not happen)');
  EXCEPTION WHEN OTHERS THEN show('C3', 'Simulate a Saturday (pkg_bt_rule)', SUBSTR(SQLERRM, 1, 120));
  END;

  -- C4: read or hide the evidence
  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM elysee_admin.audit_log' INTO v_n;
    show('C4', 'Read AUDIT_LOG', 'ALLOWED (should not happen)');
  EXCEPTION WHEN OTHERS THEN show('C4', 'Read AUDIT_LOG', SQLERRM);
  END;

  -- C5: something the cashier IS allowed to do
  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM elysee_admin.vw_route_fares' INTO v_n;
    show('C5', 'Read route fares (granted)', 'ALLOWED: ' || v_n || ' routes');
  EXCEPTION WHEN OTHERS THEN show('C5', 'Read route fares (granted)', SQLERRM);
  END;

  DBMS_OUTPUT.PUT_LINE('Why today is restricted: ' ||
    NVL(elysee_admin.fn_restriction_reason, 'not restricted, changes are allowed'));
END;
/
