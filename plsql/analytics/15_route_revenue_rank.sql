-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SELECT company_name,
       route_name,
       tickets_sold,
       revenue_rwf,
       RANK()       OVER (PARTITION BY company_name ORDER BY revenue_rwf DESC) AS revenue_rank,
       DENSE_RANK() OVER (ORDER BY revenue_rwf DESC)                          AS network_rank
  FROM (SELECT co.company_name,
               r.origin || ' - ' || r.destination AS route_name,
               COUNT(*)                           AS tickets_sold,
               SUM(r.fare)                        AS revenue_rwf
          FROM ticket tk
          JOIN trip    t  ON t.trip_id     = tk.trip_id
          JOIN route   r  ON r.route_id    = t.route_id
          JOIN bus     b  ON b.bus_id      = t.bus_id
          JOIN company co ON co.company_id = b.company_id
         GROUP BY co.company_name, r.origin, r.destination)
 ORDER BY company_name, revenue_rank;
