-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS username, SYSDATE AS checked_at FROM dual;

-- 1. Status of every object
SELECT object_type, object_name, status, TO_CHAR(last_ddl_time, 'YYYY-MM-DD HH24:MI') AS last_compiled
  FROM user_objects
 WHERE object_name IN ('PKG_BT_CONST', 'PKG_TICKETING', 'SEQ_TICKET_ID',
                       'FN_GET_ROUTE_ID', 'FN_SEATS_LEFT', 'FN_TRIP_REVENUE',
                       'FN_REFUND_AMOUNT', 'FN_IS_TRIP_BOOKABLE',
                       'SP_ADD_TRIP', 'SP_SELL_TICKET', 'SP_CANCEL_TICKET', 'SP_RESCHEDULE_TICKET')
 ORDER BY object_type, object_name;

-- 2. Any compilation error at all (must return no rows)
SELECT name, type, line, position, text
  FROM user_errors
 ORDER BY name, type, sequence;

-- 3. One-line verdict
SELECT CASE WHEN COUNT(*) = 0 THEN 'ALL PHASE V OBJECTS VALID'
            ELSE COUNT(*) || ' INVALID OBJECT(S)' END AS verdict
  FROM user_objects
 WHERE status <> 'VALID'
   AND object_type IN ('PACKAGE', 'PACKAGE BODY', 'FUNCTION', 'PROCEDURE');
