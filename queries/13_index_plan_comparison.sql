-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'TICKET');

-- ---------- BEFORE: drop the index, read the plan ----------
DROP INDEX idx_ticket_trip_id;
EXPLAIN PLAN FOR SELECT * FROM ticket WHERE trip_id = 1;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);      -- expect TABLE ACCESS FULL on TICKET

-- ---------- AFTER: recreate the index (in the index tablespace), read the plan again ----------
CREATE INDEX idx_ticket_trip_id ON ticket (trip_id) TABLESPACE busticket_idx;
EXPLAIN PLAN FOR SELECT * FROM ticket WHERE trip_id = 1;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);      -- expect INDEX RANGE SCAN on IDX_TICKET_TRIP_ID
