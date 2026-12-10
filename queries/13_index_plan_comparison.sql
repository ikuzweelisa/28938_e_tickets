-- ============================================================================
-- File       : 13_index_plan_comparison.sql
-- Purpose    : Task 5: execution plan of one query before and after an index
-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticket Booking System (busticket)
-- Course     : INSY 8311 - Database Development with PL/SQL
-- Phase      : IV - Tables, Data Loading and Validation
-- Run as     : elysee_admin, connected to the PDB c_28938_elysee_busticket_db
-- ============================================================================

-- Query: all tickets of one trip. ticket is the biggest table (2993 rows) and trip_id is a foreign key.
-- Run after the data is loaded. Statistics first, so the optimizer knows the table size.
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'TICKET');

-- ---------- BEFORE: drop the index, read the plan ----------
DROP INDEX idx_ticket_trip_id;
EXPLAIN PLAN FOR SELECT * FROM ticket WHERE trip_id = 1;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);      -- expect TABLE ACCESS FULL on TICKET

-- ---------- AFTER: recreate the index (in the index tablespace), read the plan again ----------
CREATE INDEX idx_ticket_trip_id ON ticket (trip_id) TABLESPACE busticket_idx;
EXPLAIN PLAN FOR SELECT * FROM ticket WHERE trip_id = 1;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);      -- expect INDEX RANGE SCAN on IDX_TICKET_TRIP_ID
