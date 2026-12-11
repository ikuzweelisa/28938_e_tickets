-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE VIEW vw_ticket_details AS
SELECT tk.ticket_id,
       tk.created_at                                AS issued_at,
       tk.customer_name,
       co.company_name,
       b.plate_no,
       r.origin,
       r.destination,
       r.fare                                       AS fare_rwf,
       t.departure_time,
       NVL(ca.cashier_name, '(not recorded)')       AS cashier_name,
       tk.used_at
  FROM ticket tk
  JOIN trip    t  ON t.trip_id      = tk.trip_id
  JOIN bus     b  ON b.bus_id       = t.bus_id
  JOIN company co ON co.company_id  = b.company_id
  JOIN route   r  ON r.route_id     = t.route_id
  LEFT JOIN cashier ca ON ca.cashier_id = tk.cashier_id;

CREATE OR REPLACE VIEW vw_daily_sales AS
SELECT TRUNC(tk.created_at)  AS sale_date,
       co.company_name,
       COUNT(*)              AS tickets_sold,
       SUM(r.fare)           AS revenue_rwf
  FROM ticket tk
  JOIN trip    t  ON t.trip_id     = tk.trip_id
  JOIN bus     b  ON b.bus_id      = t.bus_id
  JOIN company co ON co.company_id = b.company_id
  JOIN route   r  ON r.route_id    = t.route_id
 GROUP BY TRUNC(tk.created_at), co.company_name;


CREATE OR REPLACE VIEW vw_trip_load AS
SELECT t.trip_id,
       t.departure_time,
       b.plate_no,
       r.origin || ' - ' || r.destination        AS route_name,
       bt.seats,
       COUNT(tk.ticket_id)                       AS tickets_sold,
       bt.seats - COUNT(tk.ticket_id)            AS seats_left,
       ROUND(100 * COUNT(tk.ticket_id) / bt.seats, 1) AS load_percent
  FROM trip t
  JOIN bus      b  ON b.bus_id       = t.bus_id
  JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
  JOIN route    r  ON r.route_id     = t.route_id
  LEFT JOIN ticket tk ON tk.trip_id  = t.trip_id
 GROUP BY t.trip_id, t.departure_time, b.plate_no, r.origin, r.destination, bt.seats;


CREATE OR REPLACE VIEW vw_route_fares AS
SELECT route_id, origin, destination, fare AS fare_rwf
  FROM route
  WITH READ ONLY;

CREATE OR REPLACE VIEW vw_companies AS
SELECT company_id,
       company_name
  FROM company
  WITH READ ONLY;

CREATE OR REPLACE VIEW vw_buses AS
SELECT b.bus_id,
       b.plate_no,
       b.bus_type_id,
       bt.type_name,
       bt.seats,
       b.company_id,
       co.company_name
  FROM bus b
  JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
  JOIN company  co ON co.company_id  = b.company_id
  WITH READ ONLY;

CREATE OR REPLACE VIEW vw_bus_types AS
SELECT bus_type_id,
       type_name,
       seats
  FROM bus_type
  WITH READ ONLY;

SELECT view_name, read_only FROM user_views WHERE view_name LIKE 'VW\_%' ESCAPE '\' ORDER BY view_name;
