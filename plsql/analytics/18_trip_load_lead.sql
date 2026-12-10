-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

WITH trip_load AS (
  SELECT t.trip_id,
         t.route_id,
         r.origin || ' - ' || r.destination AS route_name,
         t.departure_time,
         bt.seats,
         COUNT(tk.ticket_id)                AS tickets_sold,
         ROUND(100 * COUNT(tk.ticket_id) / bt.seats, 1) AS load_pct
    FROM trip t
    JOIN route    r  ON r.route_id     = t.route_id
    JOIN bus      b  ON b.bus_id       = t.bus_id
    JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id
    LEFT JOIN ticket tk ON tk.trip_id  = t.trip_id
   GROUP BY t.trip_id, t.route_id, r.origin, r.destination, t.departure_time, bt.seats
)
SELECT trip_id,
       route_name,
       TO_CHAR(departure_time, 'YYYY-MM-DD HH24:MI') AS departs,
       seats,
       tickets_sold,
       load_pct,
       NTILE(4) OVER (ORDER BY load_pct)              AS load_quartile,
       TO_CHAR(LEAD(departure_time) OVER (PARTITION BY route_id ORDER BY departure_time),
               'YYYY-MM-DD HH24:MI')                  AS next_departure,
       ROUND(24 * (LEAD(departure_time) OVER (PARTITION BY route_id ORDER BY departure_time)
                   - departure_time), 1)              AS hours_to_next_bus
  FROM trip_load
 ORDER BY load_pct, hours_to_next_bus NULLS LAST;
