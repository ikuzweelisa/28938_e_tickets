-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C


-- ---------- 1. Row counts: staging vs tables ----------
SELECT 'stg_ticket_raw (raw CSV rows)'   AS source, COUNT(*) AS row_count FROM stg_ticket_raw   -- 3002
UNION ALL SELECT 'stg_ticket_clean (after cleaning)', COUNT(*) FROM stg_ticket_clean            -- 2993
UNION ALL SELECT 'ticket (loaded)',  COUNT(*) FROM ticket                                       -- 2993
UNION ALL SELECT 'trip',     COUNT(*) FROM trip                                                 -- 160
UNION ALL SELECT 'route',    COUNT(*) FROM route                                                -- 33
UNION ALL SELECT 'bus',      COUNT(*) FROM bus                                                  -- 35
UNION ALL SELECT 'cashier',  COUNT(*) FROM cashier                                              -- 12
UNION ALL SELECT 'company',  COUNT(*) FROM company                                              -- 6
UNION ALL SELECT 'bus_type', COUNT(*) FROM bus_type;                                            -- 3

-- The only difference: 3002 - 2993 = 9 duplicate tickets removed in cleaning step 6.
SELECT (SELECT COUNT(*) FROM stg_ticket_raw) - (SELECT COUNT(*) FROM ticket) AS rows_removed,
       (SELECT rows_changed FROM cleaning_log WHERE step_no = 6)             AS duplicates_logged
  FROM dual;

-- Distinct values in staging must equal rows in the parent tables (each line should show equal numbers)
SELECT (SELECT COUNT(DISTINCT company_name) FROM stg_ticket_clean)           AS stg_companies,
       (SELECT COUNT(*) FROM company)                                        AS tbl_companies,
       (SELECT COUNT(DISTINCT origin || '>' || destination) FROM stg_ticket_clean) AS stg_routes,
       (SELECT COUNT(*) FROM route)                                          AS tbl_routes,
       (SELECT COUNT(DISTINCT plate_no) FROM stg_ticket_clean)               AS stg_buses,
       (SELECT COUNT(*) FROM bus)                                            AS tbl_buses
  FROM dual;

-- ---------- 2. Orphan checks: every query must return 0 ----------
SELECT 'bus without company'    AS check_name, COUNT(*) AS orphans FROM bus b    LEFT JOIN company c   ON c.company_id = b.company_id    WHERE c.company_id IS NULL
UNION ALL SELECT 'bus without bus_type',  COUNT(*) FROM bus b    LEFT JOIN bus_type bt ON bt.bus_type_id = b.bus_type_id WHERE bt.bus_type_id IS NULL
UNION ALL SELECT 'cashier without company', COUNT(*) FROM cashier ca LEFT JOIN company c ON c.company_id = ca.company_id WHERE c.company_id IS NULL
UNION ALL SELECT 'trip without bus',      COUNT(*) FROM trip t   LEFT JOIN bus b   ON b.bus_id = t.bus_id     WHERE b.bus_id IS NULL
UNION ALL SELECT 'trip without route',    COUNT(*) FROM trip t   LEFT JOIN route r ON r.route_id = t.route_id WHERE r.route_id IS NULL
UNION ALL SELECT 'ticket without trip',   COUNT(*) FROM ticket tk LEFT JOIN trip t ON t.trip_id = tk.trip_id  WHERE t.trip_id IS NULL
UNION ALL SELECT 'ticket with unknown cashier (non-null)', COUNT(*) FROM ticket tk LEFT JOIN cashier ca ON ca.cashier_id = tk.cashier_id
           WHERE tk.cashier_id IS NOT NULL AND ca.cashier_id IS NULL;

-- Tickets without a cashier are allowed (optional FK): expected 11
SELECT COUNT(*) AS tickets_without_cashier FROM ticket WHERE cashier_id IS NULL;

-- ---------- 3. Constraint status: all must be ENABLED and VALIDATED ----------
SELECT constraint_name, constraint_type, table_name, status, validated, delete_rule
  FROM user_constraints
 WHERE table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET')
 ORDER BY table_name, constraint_type, constraint_name;

SELECT status, validated, COUNT(*) AS constraints
  FROM user_constraints
 WHERE table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET')
 GROUP BY status, validated;                                        -- expect only ENABLED / VALIDATED

-- Any constraint still carrying a system-generated name? Expect no rows.
SELECT constraint_name, table_name FROM user_constraints
 WHERE constraint_name LIKE 'SYS\_C%' ESCAPE '\'
   AND table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET');

-- ---------- 4. Business rule: no trip may carry more tickets than the bus has seats ----------
SELECT * FROM vw_trip_load WHERE tickets_sold > seats;              -- expect no rows

-- ---------- 5. Cross-check totals: clean staging vs the finished tables ----------
SELECT (SELECT SUM(fare) FROM stg_ticket_clean)       AS revenue_in_staging,
       (SELECT SUM(fare_rwf) FROM vw_ticket_details)  AS revenue_in_tables
  FROM dual;                                                        -- both must be equal: 8975959

-- ---------- 6. Indexes and the tablespaces they live in ----------
SELECT index_name, table_name, uniqueness, tablespace_name FROM user_indexes
 WHERE table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET')
 ORDER BY table_name, index_name;
