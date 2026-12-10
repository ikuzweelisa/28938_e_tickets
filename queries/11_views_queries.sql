-- ============================================================================
-- File       : 11_views_queries.sql
-- Purpose    : Task 6: query each of the four views
-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticket Booking System (busticket)
-- Course     : INSY 8311 - Database Development with PL/SQL
-- Phase      : IV - Tables, Data Loading and Validation
-- Run as     : elysee_admin, connected to the PDB c_28938_elysee_busticket_db
-- ============================================================================

-- 1. Reporting view
SELECT * FROM vw_ticket_details WHERE ROWNUM <= 10 ORDER BY issued_at;

-- 2. Summary view: sales per day and company
SELECT * FROM vw_daily_sales WHERE sale_date BETWEEN DATE '2026-10-01' AND DATE '2026-10-03' ORDER BY sale_date, company_name;

-- 3. Summary view: fullest trips
SELECT * FROM (SELECT * FROM vw_trip_load ORDER BY load_percent DESC, departure_time) WHERE ROWNUM <= 10;

-- 4. Protected view (WITH READ ONLY): reading works ...
SELECT * FROM vw_route_fares WHERE origin = 'NYABUGOGO' ORDER BY fare_rwf DESC;
-- ... writing is refused (ORA-42399)
DELETE FROM vw_route_fares WHERE route_id = 1;
