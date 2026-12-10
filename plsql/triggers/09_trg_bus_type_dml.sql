-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE TRIGGER trg_bus_type_dml
  BEFORE INSERT OR UPDATE OR DELETE ON bus_type
BEGIN
  sp_check_dml_rule('BUS_TYPE',
                    CASE WHEN INSERTING THEN 'INSERT'
                         WHEN UPDATING  THEN 'UPDATE'
                         ELSE                'DELETE' END);
END trg_bus_type_dml;
/

SHOW ERRORS TRIGGER trg_bus_type_dml
