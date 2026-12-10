-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE TRIGGER trg_route_dml
  BEFORE INSERT OR UPDATE OR DELETE ON route
BEGIN
  sp_check_dml_rule('ROUTE',
                    CASE WHEN INSERTING THEN 'INSERT'
                         WHEN UPDATING  THEN 'UPDATE'
                         ELSE                'DELETE' END);
END trg_route_dml;
/

SHOW ERRORS TRIGGER trg_route_dml
