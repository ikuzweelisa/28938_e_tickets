-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


BEGIN
  FOR v IN (SELECT view_name FROM user_views WHERE view_name LIKE 'VW\_%' ESCAPE '\') LOOP
    EXECUTE IMMEDIATE 'DROP VIEW ' || v.view_name;
  END LOOP;
  FOR t IN (SELECT table_name FROM user_tables
             WHERE table_name IN ('TICKET','TRIP','CASHIER','BUS','ROUTE','BUS_TYPE','COMPANY',
                                  'STG_TICKET_RAW','STG_TICKET_CLEAN','CLEANING_LOG')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/
SELECT table_name FROM user_tables ORDER BY table_name;
