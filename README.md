# E-Tickets 

**Name:** IKUZWE SHEMA ELYSSE  
**ID:** 28938  
**Group:** C

## Problem and objectives

**Problem.** Booking a seat on a bus that operates outside Kigali is still analog. Passengers must go to the station to buy a paper ticket. They cannot see whether seats are left, so they may queue for a bus that is full. Bus companies count sales by hand, so they cannot see revenue per route, and nobody can trace who changed a record. This costs passengers time and money, and gives companies unreliable data.

**Main objective.** Digitalize ticket booking for buses that operate outside Kigali, so a passenger can find a trip, book seats and receive an e-ticket without going to the station first.

**Specific objectives.**

1. Design a normalised (3NF) database for companies, buses, routes, trips, cashiers and tickets.
2. Clean the raw ticket data and load it into the database.
3. Write PL/SQL procedures, functions and a package for the main tasks: scheduling trips, selling, cancelling and rescheduling tickets, and checking seats.
4. Analyse revenue and trip load with window functions.
5. Enforce a weekday/holiday change rule with triggers, and record every attempt in an audit log.
6. Give passengers and managers a web app that uses the database through the PL/SQL procedures only.

## Data source

| | |
| --- | --- |
| Dataset | Rwanda Intercity Bus Tickets |
| Link | <https://www.kaggle.com/datasets/shemaelyssa/rwanda-transport> |
| Licence | MIT |
| Size | 457,609 bytes; 3,002 rows, 14 columns (CSV) |
| Raw file | [`data/raw/data.csv`](data/raw/data.csv) |
| Dataset card | [`data/dataset_card.md`](data/dataset_card.md) |

## Business process (Phase I)

Modelled as a BPMN swimlane diagram in draw.io (diagrams.net): passenger, cashier, system and manager.

![Business process](docs/bussines-process/bmpn.png)

[Open the diagram in diagrams.net](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=bmpn.drawio&dark=auto#R7V1bc6M2FP41ntk+7A4gbn5MsrvtQ7PNNO109mlHBtmmAeQCTuL99ZVAAknYG0IMsvF2djrhICSk7zsXSUd4Bm6S55YKcLrTLK4wH7Z3bIYv51lCqQABiuw9sXrQyX2n7Z6QfH1hZ5R3uG2b7r1m7gI5vPjF3sVxgN3mT8w5sIhP4x9lSx3lF3zVh1Jx4vV2Vx3K3eG1r1u3WjH2mZ9i7lK3q8vX5S4v0eYvQ2n1eZ3QpR6lFqFjPjI0LZzj5R2m6b6x1N5S9w4N0X5JX7nT8lVvFjD7dVjLh5z6iXfT7z1wI2w==)

## Database design (Phase II)

![ERD](docs/design/erd.png)

- [Data dictionary](docs/design/data_dictionary.md)
- [Normalisation, UNF to 3NF](docs/design/normalization.md)

7 tables: `COMPANY`, `BUS_TYPE`, `ROUTE`, `BUS`, `CASHIER`, `TRIP`, `TICKET`. After Phase VI there are also `HOLIDAYS` and `AUDIT_LOG`. 4 views: `vw_ticket_details`, `vw_daily_sales`, `vw_trip_load`, `vw_route_fares`.

Loaded data: 6 companies, 3 bus types, 33 routes, 35 buses, 12 cashiers, 160 trips, 2,993 tickets (8,975,959 RWF).

## How to run

Requirements: Oracle Database 23ai Free in Docker, and SQL Developer (or SQLcl). Run the scripts in this order. Every script prints the container name so you can confirm you are in the right PDB. Passwords are never stored in the scripts. Where a script needs one, it asks for it or uses `<your_password>`.

**1. Create the PDB (as SYS in the CDB root)**

| # | Script | What it does |
| --- | --- | --- |
| 1 | `database/setup/01_create_pdb.sql` | Creates and opens `c_28938_elysee_busticket_db` |
| 2 | `database/setup/02_create_user.sql` | Creates `elysee_admin` |
| 3 | `database/setup/03_tablespaces.sql` | `busticket_data`, `busticket_idx`, `busticket_temp` |
| 4 | `database/setup/04_archive_log.sql` | Checks the archive log mode |
| 5 | `database/setup/05_verify.sql` | Confirms the PDB, user and tablespaces |

**2. Tables and data (as `elysee_admin`)**

| # | Script | What it does |
| --- | --- | --- |
| 6 | `database/ddl/00_drop_all.sql` | Clean re-run (optional) |
| 7 | `database/ddl/01_create_tables.sql` to `04_views.sql` | Tables, constraints, indexes, views |
| 8 | `database/dml/05_staging_load.sql` | Loads `data/raw/data.csv` into a staging table |
| 9 | `database/dml/06_clean.sql` | Cleans and standardises the raw values |
| 10 | `database/dml/07_load_tables.sql` | Loads the 7 tables |
| 11 | `database/tests/08_constraint_tests.sql` to `10_validation.sql` | Constraint, cascade and row-count checks |

**3. PL/SQL (Phase V)**

| # | Script | What it does |
| --- | --- | --- |
| 12 | `plsql/00_run_all.sql` | Package of constants, sequence, 5 functions, 4 procedures, `pkg_ticketing`, compile check |
| 13 | `plsql/analytics/15` to `19` | Window-function analyses |
| 14 | `database/tests/00_test_setup.sql`, then `20` to `24` | Function, procedure, package and transaction tests; `24` shows the results |

**4. Rules, security and auditing (Phase VI)**

| # | Script | What it does |
| --- | --- | --- |
| 15 | `plsql/triggers/00_run_all.sql` | Holidays, audit log, rule function, triggers, compile check |
| 16 | `plsql/security/00_run_all.sql` | Safe trip search, roles, accounts (asks for passwords) |
| 17 | `database/tests/30_test_rule.sql` | 23 rule tests, using a simulated date |
| 18 | `database/tests/31_setup_demo_trip.sql` | Creates the future trip used by the next tests |
| 19 | `database/tests/32` (as `bt_cashier`), `33` (as `bt_guest`), `34` (as `bt_auditor`) | Access control tests |
| 20 | `database/tests/35_test_sql_injection.sql` | SQL injection tests |
| 21 | `queries/20_audit_log_queries.sql` | Audit log reports |
| 22 | `trace/01_...`, `trace/02_...` | SQL Trace; then TKPROF as described in [`trace/README.md`](trace/README.md) |

After step 15, every INSERT, UPDATE and DELETE is refused Monday to Friday and on public holidays. To re-run steps 8 to 14 on a weekday, the owner first runs `EXEC pkg_bt_rule.set_test_date(DATE '2026-12-12');` in the same session. Only the owner can do this, and it is written to the audit log.

**5. Innovation (Phase VII):** see [`innovation/README.md`](innovation/README.md).

## PL/SQL, triggers and security

**Procedures:** `sp_add_trip` (schedule a bus), `sp_sell_ticket` (sell one ticket, with a row lock so two cashiers cannot sell the last seat), `sp_cancel_ticket` (cancel with a refund based on time), `sp_reschedule_ticket` (move a passenger to another trip).

**Functions:** `fn_get_route_id`, `fn_seats_left`, `fn_trip_revenue`, `fn_refund_amount`, `fn_is_trip_bookable`.

**Package `pkg_ticketing`:** `sell_group` (group booking, all or none, bulk insert), `cancel_trip` (refund and remove every ticket on a cancelled trip), `print_manifest` (boarding list), `occupancy_pct`. Constants and error codes live in `pkg_bt_const`.

**Analytics:** route revenue rank (`RANK`), running revenue (`SUM ... OVER`), week-on-week change (`LAG`), next-trip load (`LEAD`), cashier share (`RATIO_TO_REPORT`).

**Weekday/holiday rule:** `fn_restriction_reason` decides whether today is a weekday or a public holiday in the coming month (`HOLIDAYS` table). Six simple statement triggers guard `COMPANY`, `BUS_TYPE`, `ROUTE`, `BUS`, `CASHIER` and `TRIP`. A compound trigger on `TICKET` checks the rule once per statement and also refuses any change that puts more tickets on a trip than the bus has seats.

**Audit log:** `AUDIT_LOG` records the user, OS user, host, module, time, table, operation, result (ALLOWED or DENIED) and reason. It is written in an autonomous transaction, so a denied attempt is kept even though the change is cancelled. It is append-only: a trigger refuses any UPDATE or DELETE on it.

**Access control:** roles `bt_cashier_role`, `bt_manager_role`, `bt_auditor_role`, plus a guest account with no rights. No account except the owner has INSERT, UPDATE or DELETE on any table. A profile locks an account after 5 wrong passwords.

**SQL injection:** the only dynamic SQL, `fn_search_trips`, uses bind variables and a fixed list of sort options. Test 35 shows the same attack succeeding against a deliberately unsafe copy and failing against the real function.

Full Phase VI report: [`docs/phase6_report.pdf`](docs/phase6_report.pdf).

## Innovation

A web system on top of the PDB (user interface option):

- **Passenger web app:** search trips, book seats for 1 to 10 passengers, find a ticket.
- **Admin dashboard:** live revenue KPIs and charts, plus creating buses and trips.
- **API:** NestJS with node-oracledb. It connects as `bt_api`, an account with no table privileges, so it can only call the PL/SQL procedures. On a weekday the triggers deny its writes too, and the denial appears in the audit log.

Tools: NestJS, React, Vite, Tailwind CSS, node-oracledb. Details, setup and screenshots: [`innovation/`](innovation/README.md).

## Data pipeline

![Data pipeline](docs/pipeline/data_pipeline.png)

1. **Data source:** the Kaggle CSV (MIT licence, 457,609 bytes), kept unchanged in `data/raw/data.csv`.
2. **Quality check and design:** 3,002 rows profiled. 9 duplicate rows, 14 missing boarding times and 11 missing cashier names were counted in the dataset card. The data was normalised from UNF to 3NF using 6 functional dependencies, each with zero conflicts, giving the ERD and data dictionary.
3. **Database:** PDB `c_28938_elysee_busticket_db`, admin `elysee_admin`, tablespaces for data, indexes and temp.
4. **Cleaning and loading:** the CSV was loaded as text into a staging table. Dates, names and plates were converted and standardised, duplicates removed, and 2,993 tickets loaded into 7 tables.
5. **Business logic:** procedures, functions and `pkg_ticketing` for selling, cancelling and scheduling; window functions for revenue and load analysis.
6. **Rules, security and auditing:** triggers allow or deny each change, every attempt goes to `AUDIT_LOG`, and roles limit each account.
7. **Innovation:** the NestJS API connects as `bt_api`, reads the views and calls the procedures. The React apps call the API.
8. **Final results:** passengers book and find tickets online. Managers see revenue per day, route and company, and the auditor sees who tried to change what.

## Challenges

- **Duplicate and missing data.** 9 tickets appeared twice, and some rows had no cashier or boarding time. Duplicates were removed by ticket number, and the cashier column was made optional rather than inventing names.
- **Ticket IDs too long for numbers.** Ticket numbers have 18 digits. They are stored as `NUMBER(18)` and sent to the web app as text, so JavaScript does not round them.
- **Two cashiers selling the last seat.** Solved by locking the trip row (`FOR UPDATE WAIT 5`) before counting seats.
- **Mutating table error.** A row trigger cannot count tickets in `TICKET` while it is being changed (ORA-04091). Solved with a compound trigger that remembers the trips per row and checks them after the statement.
- **Keeping denied attempts in the log.** A cancelled change would also cancel its log row. Solved with an autonomous transaction.
- **Testing weekend rules on a weekday.** Solved with a test date that only the owner can set, and that is itself audited.
- **Tools.** Oracle runs in Docker, so trace files had to be formatted with TKPROF inside the container and copied out with `docker cp`.

## Future work

- **Mobile Money payment** at booking, so a seat is only confirmed when paid. This would cut no-shows.
- **SMS ticket** sent to the passenger's phone, so passengers do not need a printed ticket.
- **Logins for staff in the app**, with the app user's name recorded in the audit log. Today the log shows the `bt_api` account and the module.
- **Seat maps**, so passengers can choose their seat.
- **A rule that fits real operations:** real cashiers sell every day. In production the weekday rule would cover only master data (companies, buses, routes, fares), and sales would be allowed every day through the procedures.
- **Demand forecasting** per route and day, to plan how many buses to send.

## Repository structure

```
.
├── data/
│   ├── raw/               
│   └── dataset_card.md      
├── database/
│   ├── setup/                
│   ├── ddl/                  
│   └── dml/                 
├── plsql/
│   ├── packages/             
│   ├── functions/           
│   ├── procedures/           
│   ├── triggers/             
│   ├── analytics/          
│   ├── 00_install.sql       
│   └── 06_install_phase6.sql 
├── queries/                  
├── trace/                  
├── tests/                   
├── innovation/
│   ├── fittrack-web/        
│   └── screenshots/         
├── screenshots/           
├── docs/
│   ├── proposal/            
│   ├── business_process/    
│   ├── design/              
│   ├── pipeline/           
│   ├── research/            
│   ├── phase6_report.pdf     
│   └── presentation/         
└── README.md
```

## References

NestJS. (n.d.). *NestJS documentation*. Retrieved December 10, 2026, from https://docs.nestjs.com/

Oracle. (n.d.). *Database PL/SQL language reference* (23ai). Retrieved December 10, 2026, from https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/

Oracle. (n.d.). *Database security guide* (23ai). Retrieved December 10, 2026, from https://docs.oracle.com/en/database/oracle/oracle-database/23/dbseg/

Oracle. (n.d.). *node-oracledb documentation*. Retrieved December 10, 2026, from https://node-oracledb.readthedocs.io/

OWASP Foundation. (n.d.). *SQL injection prevention cheat sheet*. Retrieved December 10, 2026, from https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html

