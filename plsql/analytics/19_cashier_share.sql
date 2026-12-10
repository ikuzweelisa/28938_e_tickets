-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SELECT company_name,
       cashier_name,
       tickets_sold,
       ROUND(100 * RATIO_TO_REPORT(tickets_sold) OVER (PARTITION BY company_name), 1) AS share_pct,
       ROW_NUMBER() OVER (PARTITION BY company_name ORDER BY tickets_sold DESC, cashier_name) AS seller_no
  FROM (SELECT co.company_name,
               ca.cashier_name,
               COUNT(*) AS tickets_sold
          FROM ticket tk
          JOIN cashier ca ON ca.cashier_id = tk.cashier_id
          JOIN company co ON co.company_id = ca.company_id
         GROUP BY co.company_name, ca.cashier_name)
 ORDER BY company_name, seller_no;
