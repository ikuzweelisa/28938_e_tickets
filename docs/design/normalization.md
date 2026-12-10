# Normalization

## Source

- File: `data/raw/data.csv`
- Raw size: 3,002 rows, 14 columns
- Raw file is unchanged; standardization was done on an in-memory copy.
- Final load: 2,993 tickets after removing 9 duplicate rows.

## Functional Dependencies Tested

All listed dependencies had zero conflicts:

- `plate_no → company_name` — 35 values
- `plate_no → bus_type` — 35 values
- `bus_type → bus_capacity` — 3 values
- `(origin, destination) → fare_rwf` — 33 pairs
- `cashier_name → company_name` — 12 nonblank names
- `(plate_no, departure_datetime) → route` — 160 trips
- `(plate_no, departure_datetime, serial_no) → ticket_number` — 2,993 tickets

## Normalization Steps

### UNF

- One trip record contains a repeating `tickets` group.

### 1NF

- One row per ticket; one value per field.
- Composite key: `(plate_no, departure_datetime, serial_no)`.
- Trip, bus, company, route, fare, and ticket data are repeated across ticket rows.

### 2NF

- `TRIP_2NF` key: `(plate_no, departure_datetime)`
  - `boarding_time`, `company_name`, `bus_type`, `bus_capacity`, `origin`, `destination`, `fare_rwf`
- `TICKET_2NF` key: `(plate_no, departure_datetime, serial_no)`
  - `ticket_number`, `issue_datetime`, `customer_name`, `cashier_name`

### 3NF

- Move company data to `COMPANY`.
- Move vehicle data to `BUS` and `BUS_TYPE`.
- Move route and fare data to `ROUTE`.
- Move departure data to `TRIP`.
- Keep ticket data in `TICKET`.
- Keep cashier data in `CASHIER`.
- Drop `boarding_time` because it equals `departure_datetime` in the source.
- Drop `serial_no` because `ticket_number` identifies each ticket.
- Keep `customer_name` on `TICKET`; the source has no passenger identifier.
- `BUS_TYPE` was added in Phase IV to separate `type_name → seats`.

## Final Relations

- `COMPANY(company_id PK, company_name UQ)`
- `BUS_TYPE(bus_type_id PK, type_name UQ, seats)`
- `BUS(bus_id PK, plate_no UQ, bus_type_id FK, company_id FK)`
- `ROUTE(route_id PK, origin, destination, fare, UQ(origin, destination))`
- `CASHIER(cashier_id PK, cashier_name, company_id FK, UQ(company_id, cashier_name))`
- `TRIP(trip_id PK, departure_time, bus_id FK, route_id FK, UQ(bus_id, departure_time))`
- `TICKET(ticket_id PK, created_at, customer_name, trip_id FK, cashier_id nullable FK)`

## Raw-Field Mapping

- `ticket_number` → `TICKET.ticket_id`; keep as 18-digit text, remove duplicates
- `serial_no` → dropped
- `issue_datetime` → `TICKET.created_at`; convert text to date/time
- `departure_datetime` → `TRIP.departure_time`; convert text to date/time; 10 rows use `DD/MM/YYYY`
- `boarding_time` → dropped; duplicates departure time, missing in 14 rows
- `company_name` → `COMPANY.company_name`; trim and standardize case
- `plate_no` → `BUS.plate_no`; trim and standardize case
- `origin` → `ROUTE.origin`; uppercase; 16 rows use `Nyabugogo`
- `destination` → `ROUTE.destination`; trim; 5 rows have trailing spaces
- `fare_rwf` → `ROUTE.fare`; convert text to number; 15 rows contain commas
- `customer_name` → `TICKET.customer_name`
- `cashier_name` → `CASHIER.cashier_name`; 11 rows missing, so `TICKET.cashier_id` is nullable
- `bus_type` → `BUS_TYPE.type_name`
- `bus_capacity` → `BUS_TYPE.seats`; convert text to number