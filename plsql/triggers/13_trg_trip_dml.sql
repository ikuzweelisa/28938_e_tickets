-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE TRIGGER trg_trip_dml
  BEFORE INSERT OR UPDATE OR DELETE ON trip
BEGIN
  sp_check_dml_rule('TRIP',
                    CASE WHEN INSERTING THEN 'INSERT'
                         WHEN UPDATING  THEN 'UPDATE'
                         ELSE                'DELETE' END);
END trg_trip_dml;
/

SHOW ERRORS TRIGGER trg_trip_dml
