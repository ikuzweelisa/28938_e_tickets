-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SELECT company_name,
       week_start,
       tickets_sold,
       LAG(tickets_sold) OVER (PARTITION BY company_name ORDER BY week_start) AS prev_week_tickets,
       tickets_sold - LAG(tickets_sold) OVER (PARTITION BY company_name ORDER BY week_start) AS change,
       ROUND(100 * (tickets_sold - LAG(tickets_sold) OVER (PARTITION BY company_name ORDER BY week_start))
                 / NULLIF(LAG(tickets_sold) OVER (PARTITION BY company_name ORDER BY week_start), 0), 1) AS change_pct
  FROM (SELECT co.company_name,
               TRUNC(t.departure_time, 'IW') AS week_start,   -- ISO week, starts Monday
               COUNT(*)                      AS tickets_sold
          FROM ticket tk
          JOIN trip    t  ON t.trip_id     = tk.trip_id
          JOIN bus     b  ON b.bus_id      = t.bus_id
          JOIN company co ON co.company_id = b.company_id
         GROUP BY co.company_name, TRUNC(t.departure_time, 'IW'))
 ORDER BY company_name, week_start;
