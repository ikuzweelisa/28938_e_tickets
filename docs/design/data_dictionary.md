# Data Dictionary

**Database:** PDB `c_28938_elysee_busticket_db`  
**Schema:** `ELYSEE_ADMIN`  
**Tablespaces:** `busticket_data`, `busticket_idx`  
**Tables:** 7

## COMPANY

- `company_id` — `NUMBER(10)`; PK `pk_company`; identity; NN
- `company_name` — `VARCHAR2(60)`; NN `nn_company_company_name`; UQ `uq_company_company_name`; CK `ck_company_company_name` (`UPPER(TRIM(...))`)

## BUS_TYPE

- `bus_type_id` — `NUMBER(10)`; PK `pk_bus_type`; identity; NN
- `type_name` — `VARCHAR2(20)`; NN; UQ `uq_bus_type_type_name`; CK `ck_bus_type_type_name` (`MINIBUS`, `BUS`, `LARGE_BUS`)
- `seats` — `NUMBER(3)`; NN; CK `ck_bus_type_seats` (1–100)

## ROUTE

- `route_id` — `NUMBER(10)`; PK `pk_route`; identity; NN
- `origin` — `VARCHAR2(40)`; NN; CK `ck_route_origin` (`UPPER(TRIM(...))`)
- `destination` — `VARCHAR2(40)`; NN; CK `ck_route_destination` (`UPPER(TRIM(...))`); CK `ck_route_origin_destination` (`origin <> destination`)
- `(origin, destination)` — UQ `uq_route_origin_destination`
- `fare` — `NUMBER(8)`; NN; CK `ck_route_fare` (`> 0`)

## BUS

- `bus_id` — `NUMBER(10)`; PK `pk_bus`; identity; NN
- `plate_no` — `VARCHAR2(12)`; NN; UQ `uq_bus_plate_no`; CK `ck_bus_plate_no` (`^R[A-Z]{2} [0-9]{3} [A-Z]$`)
- `bus_type_id` — `NUMBER(10)`; NN; FK `fk_bus_bus_type` → `BUS_TYPE`
- `company_id` — `NUMBER(10)`; NN; FK `fk_bus_company` → `COMPANY`

## CASHIER

- `cashier_id` — `NUMBER(10)`; PK `pk_cashier`; identity; NN
- `cashier_name` — `VARCHAR2(40)`; NN; part of UQ `uq_cashier_company_id_cashier_name`
- `company_id` — `NUMBER(10)`; NN; FK `fk_cashier_company` → `COMPANY`; part of the same UQ
- `(company_id, cashier_name)` — UQ `uq_cashier_company_id_cashier_name`

## TRIP

- `trip_id` — `NUMBER(10)`; PK `pk_trip`; identity; NN
- `departure_time` — `DATE`; NN; CK `ck_trip_departure_time` (`>= 2020-01-01`); part of UQ `uq_trip_bus_id_departure_time`
- `bus_id` — `NUMBER(10)`; NN; FK `fk_trip_bus` → `BUS`; part of the same UQ
- `route_id` — `NUMBER(10)`; NN; FK `fk_trip_route` → `ROUTE`
- `(bus_id, departure_time)` — UQ `uq_trip_bus_id_departure_time`

## TICKET

- `ticket_id` — `NUMBER(18)`; PK `pk_ticket`; NN; CK `ck_ticket_ticket_id` (`>= 100000000000000000`)
- `created_at` — `DATE`; NN; DF `SYSDATE`; CK `ck_ticket_created_at` (`>= 2020-01-01`)
- `customer_name` — `VARCHAR2(40)`; NN; CK `ck_ticket_customer_name` (`TRIM(...)`)
- `trip_id` — `NUMBER(10)`; NN; FK `fk_ticket_trip` → `TRIP`
- `cashier_id` — `NUMBER(10)`; nullable; FK `fk_ticket_cashier` → `CASHIER`

## Referential Actions

- `fk_bus_company` — NO ACTION
- `fk_bus_bus_type` — NO ACTION
- `fk_trip_bus` — NO ACTION
- `fk_trip_route` — NO ACTION
- `fk_ticket_trip` — NO ACTION
- `fk_cashier_company` — ON DELETE CASCADE
- `fk_ticket_cashier` — ON DELETE SET NULL
- ON UPDATE CASCADE is not supported by Oracle.

## Indexes

- PK/UQ constraints: 13 constraint indexes
- `idx_bus_company_id` — `BUS(company_id)`
- `idx_bus_bus_type_id` — `BUS(bus_type_id)`
- `idx_trip_route_id_departure_time` — `TRIP(route_id, departure_time)`
- `idx_ticket_trip_id` — `TICKET(trip_id)`
- `idx_ticket_cashier_id` — `TICKET(cashier_id)`
- `idx_route_origin` — `ROUTE(origin)`
- `idx_ticket_created_at_day` — `TICKET(TRUNC(created_at))`
- `uq_trip_bus_id_departure_time` covers `TRIP(bus_id)` through its leading column.
- `uq_cashier_company_id_cashier_name` covers `CASHIER(company_id)` through its leading column.

## Views

- `vw_ticket_details` — ticket reporting; joins six tables
- `vw_daily_sales` — ticket and revenue totals by day and company
- `vw_trip_load` — ticket count, remaining seats, and load percentage by trip
- `vw_route_fares` — read-only route fare list

## Relationships

- COMPANY 1 → 0..* BUS
- COMPANY 1 → 0..* CASHIER
- BUS_TYPE 1 → 0..* BUS
- BUS 1 → 0..* TRIP
- ROUTE 1 → 0..* TRIP
- TRIP 1 → 0..* TICKET
- CASHIER 0..1 → 0..* TICKET

## Business Rules

- Tickets per trip cannot exceed the capacity of its bus.
- Ticket fare follows the fare of the trip's route.
- A bus cannot have two trips at the same departure time.

## References

- Capacity view: `vw_trip_load`
- Index plan comparison: `queries/13_index_plan_comparison.sql`
- Referential-action tests: `database/tests/09_cascade_tests.sql`
- Dataset card: `data/dataset_card.md`
