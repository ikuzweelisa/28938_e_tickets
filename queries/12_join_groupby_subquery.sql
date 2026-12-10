-- ============================================================================
-- File       : 12_join_groupby_subquery.sql
-- Purpose    : Task 10: test queries using joins, GROUP BY and subqueries
-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticket Booking System (busticket)
-- Course     : INSY 8311 - Database Development with PL/SQL
-- Phase      : IV - Tables, Data Loading and Validation
-- Run as     : elysee_admin, connected to the PDB c_28938_elysee_busticket_db
-- ============================================================================

-- JOIN: tickets with their route, bus and company (5 tables)
SELECT co.company_name, r.origin, r.destination, b.plate_no, COUNT(*) AS tickets
  FROM ticket tk
  JOIN trip t ON t.trip_id = tk.trip_id
  JOIN bus b ON b.bus_id = t.bus_id
  JOIN company co ON co.company_id = b.company_id
  JOIN route r ON r.route_id = t.route_id
 GROUP BY co.company_name, r.origin, r.destination, b.plate_no
 ORDER BY tickets DESC FETCH FIRST 10 ROWS ONLY;

-- GROUP BY + HAVING: companies with more than 400 tickets, and their revenue
SELECT co.company_name, COUNT(*) AS tickets, SUM(r.fare) AS revenue_rwf
  FROM ticket tk JOIN trip t ON t.trip_id = tk.trip_id JOIN bus b ON b.bus_id = t.bus_id
  JOIN company co ON co.company_id = b.company_id JOIN route r ON r.route_id = t.route_id
 GROUP BY co.company_name HAVING COUNT(*) > 400 ORDER BY revenue_rwf DESC;

-- GROUP BY: tickets issued per cashier (LEFT JOIN keeps the tickets with no cashier)
SELECT NVL(ca.cashier_name, '(not recorded)') AS cashier, COUNT(*) AS tickets
  FROM ticket tk LEFT JOIN cashier ca ON ca.cashier_id = tk.cashier_id
 GROUP BY ca.cashier_name ORDER BY tickets DESC;

-- SUBQUERY (scalar): routes whose fare is above the average fare
SELECT origin, destination, fare FROM route WHERE fare > (SELECT AVG(fare) FROM route) ORDER BY fare DESC;

-- SUBQUERY (IN): trips that carried more tickets than the average trip
SELECT trip_id, departure_time, tickets_sold FROM vw_trip_load
 WHERE tickets_sold > (SELECT AVG(tickets_sold) FROM vw_trip_load) ORDER BY tickets_sold DESC;

-- SUBQUERY (NOT EXISTS): routes that never had a trip
SELECT r.origin, r.destination FROM route r
 WHERE NOT EXISTS (SELECT 1 FROM trip t WHERE t.route_id = r.route_id);

-- SUBQUERY (correlated): the busiest trip of each company
SELECT co.company_name, t.trip_id, tl.tickets_sold
  FROM vw_trip_load tl JOIN trip t ON t.trip_id = tl.trip_id JOIN bus b ON b.bus_id = t.bus_id
  JOIN company co ON co.company_id = b.company_id
 WHERE tl.tickets_sold = (SELECT MAX(tl2.tickets_sold) FROM vw_trip_load tl2
                            JOIN trip t2 ON t2.trip_id = tl2.trip_id JOIN bus b2 ON b2.bus_id = t2.bus_id
                           WHERE b2.company_id = co.company_id)
 ORDER BY co.company_name;
