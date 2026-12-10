-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


INSERT INTO company (company_name)
SELECT DISTINCT company_name FROM stg_ticket_clean ORDER BY company_name;

INSERT INTO bus_type (type_name, seats)
SELECT DISTINCT bus_type, seats FROM stg_ticket_clean ORDER BY seats;

INSERT INTO route (origin, destination, fare)
SELECT DISTINCT origin, destination, fare FROM stg_ticket_clean ORDER BY origin, destination;

INSERT INTO bus (plate_no, bus_type_id, company_id)
SELECT DISTINCT s.plate_no, bt.bus_type_id, c.company_id
  FROM stg_ticket_clean s
  JOIN bus_type bt ON bt.type_name   = s.bus_type
  JOIN company  c  ON c.company_name = s.company_name
 ORDER BY s.plate_no;

INSERT INTO cashier (cashier_name, company_id)
SELECT DISTINCT s.cashier_name, c.company_id
  FROM stg_ticket_clean s
  JOIN company c ON c.company_name = s.company_name
 WHERE s.cashier_name IS NOT NULL
 ORDER BY c.company_id, s.cashier_name;

INSERT INTO trip (departure_time, bus_id, route_id)
SELECT DISTINCT s.departure_dt, b.bus_id, r.route_id
  FROM stg_ticket_clean s
  JOIN bus   b ON b.plate_no = s.plate_no
  JOIN route r ON r.origin = s.origin AND r.destination = s.destination
 ORDER BY s.departure_dt, b.bus_id;

INSERT INTO ticket (ticket_id, created_at, customer_name, trip_id, cashier_id)
SELECT s.ticket_id, s.issue_dt, s.customer_name, t.trip_id, ca.cashier_id
  FROM stg_ticket_clean s
  JOIN bus   b ON b.plate_no = s.plate_no
  JOIN route r ON r.origin = s.origin AND r.destination = s.destination
  JOIN trip  t ON t.bus_id = b.bus_id AND t.route_id = r.route_id AND t.departure_time = s.departure_dt
  LEFT JOIN cashier ca ON ca.cashier_name = s.cashier_name AND ca.company_id = b.company_id;  -- LEFT: 11 tickets have no cashier

COMMIT;

-- ---------- proof ----------
SELECT 'COMPANY' AS table_name, COUNT(*) AS rows_loaded FROM company
UNION ALL SELECT 'BUS_TYPE', COUNT(*) FROM bus_type
UNION ALL SELECT 'ROUTE',    COUNT(*) FROM route
UNION ALL SELECT 'BUS',      COUNT(*) FROM bus
UNION ALL SELECT 'CASHIER',  COUNT(*) FROM cashier
UNION ALL SELECT 'TRIP',     COUNT(*) FROM trip
UNION ALL SELECT 'TICKET',   COUNT(*) FROM ticket;
