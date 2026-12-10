-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


COLUMN object_name FORMAT A28
COLUMN object_type FORMAT A16
COLUMN status      FORMAT A8

SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_name IN ('HOLIDAYS', 'AUDIT_LOG', 'PKG_BT_RULE', 'FN_RESTRICTION_REASON',
                       'SP_LOG_ATTEMPT', 'SP_CHECK_DML_RULE', 'VW_UPCOMING_HOLIDAYS',
                       'TRG_COMPANY_DML', 'TRG_BUS_TYPE_DML', 'TRG_ROUTE_DML',
                       'TRG_BUS_DML', 'TRG_CASHIER_DML', 'TRG_TRIP_DML',
                       'TRG_TICKET_COMPOUND', 'TRG_AUDIT_LOG_PROTECT')
 ORDER BY object_type, object_name;

COLUMN trigger_name     FORMAT A24
COLUMN table_name       FORMAT A12
COLUMN trigger_type     FORMAT A16
COLUMN triggering_event FORMAT A28

SELECT trigger_name, table_name, trigger_type, triggering_event, status
  FROM user_triggers
 ORDER BY table_name;

SELECT name, type, line, position, text
  FROM user_errors
 ORDER BY name, sequence;

-- Today's verdict on the real date (no simulation in this session):
SELECT TO_CHAR(SYSDATE, 'fmDay DD Month YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') AS today,
       NVL(fn_restriction_reason, 'Changes allowed today')                AS verdict
  FROM dual;
