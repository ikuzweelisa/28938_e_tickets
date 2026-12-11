-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE VIEW vw_audit_log AS
SELECT audit_id,
       db_user,
       os_user,
       client_host,
       module,
       action_time,
       rule_date,
       simulated,
       table_name,
       operation,
       result,
       reason
  FROM audit_log
  WITH READ ONLY;
SHOW ERRORS VIEW vw_audit_log;
