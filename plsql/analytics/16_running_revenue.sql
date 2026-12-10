-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SELECT travel_date,
       daily_revenue_rwf,
       SUM(daily_revenue_rwf) OVER (ORDER BY travel_date
                                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_rwf,
       ROUND(100 * SUM(daily_revenue_rwf) OVER (ORDER BY travel_date
                                                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
                 / SUM(daily_revenue_rwf) OVER (), 1)                                  AS pct_of_month
  FROM (SELECT TRUNC(t.departure_time) AS travel_date,
               SUM(r.fare)             AS daily_revenue_rwf
          FROM ticket tk
          JOIN trip  t ON t.trip_id  = tk.trip_id
          JOIN route r ON r.route_id = t.route_id
         GROUP BY TRUNC(t.departure_time))
 ORDER BY travel_date;
