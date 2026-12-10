# Normalization


## Resulting design (6 tables, as drawn in `erd.png`)
Company, Bus, Cashier, Route, Trip, Ticket.
Design decision: the separate bus type table was removed to keep the design simple. `type` and `seats` are plain attributes of Bus.

## Dependencies tested on all rows
| Dependency | Distinct left-side values | Conflicts |
| --- | --- | --- |
| plate_no -> company_name | 35 | 0 |
| plate_no -> bus_type | 35 | 0 |
| bus_type -> bus_capacity | 3 | 0 |
| (origin, destination) -> fare_rwf | 33 | 0 |
| cashier_name -> company_name (blank names excluded) | 12 | 0 |
| (plate_no, departure_datetime) -> route | 160 | 0 |
| (plate_no, departure_datetime, serial_no) -> ticket_number | 2,993 | 0 |

## Step 1: UNF (unnormalised)
One trip holds a repeating list of tickets (a repeating group):

```
{ "plate_no": "RAB 308 Z", "company": "STELLA EXPRESS LTD", "bus_type": "LARGE_BUS", "capacity": 60,
  "departure": "2026-10-31 09:45", "boarding_time": "09:45",
  "route": { "origin": "NYABUGOGO", "destination": "KIZIGURO", "fare_rwf": 4356 },
  "tickets": [
    { "ticket_number": "680238443223666894", "serial_no": 1, "issued": "2026-10-31 09:07:48", "customer": "Sandrine", "cashier": "Cashier F. Ndayisaba" },
    { "ticket_number": "641023383802100320", "serial_no": 2, "issued": "2026-10-31 08:56:10", "customer": "Chantal",  "cashier": "Cashier G. Uwase" },
    { "ticket_number": "619009178427244631", "serial_no": 4, "issued": "2026-10-31 08:01:57", "customer": "Esther",   "cashier": "Cashier F. Ndayisaba" } ] }
```

## Step 2: 1NF
Problem removed: the repeating group `tickets`. Now there is one row per ticket and every cell holds one value.
Key chosen: (plate_no, departure_datetime, serial_no). A ticket is one passenger position on one trip.

| plate_no | departure_datetime | serial_no | ticket_number | issue_datetime | customer_name | cashier_name | boarding_time | company_name | bus_type | bus_capacity | origin | destination | fare_rwf |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| RAB 308 Z | 2026-10-31 09:45 | 1 | 680238443223666894 | 2026-10-31 09:07:48 | Sandrine | Cashier F. Ndayisaba | 09:45 | STELLA EXPRESS LTD | LARGE_BUS | 60 | NYABUGOGO | KIZIGURO | 4356 |
| RAB 308 Z | 2026-10-31 09:45 | 2 | 641023383802100320 | 2026-10-31 08:56:10 | Chantal | Cashier G. Uwase | 09:45 | STELLA EXPRESS LTD | LARGE_BUS | 60 | NYABUGOGO | KIZIGURO | 4356 |
| RAB 308 Z | 2026-10-31 09:45 | 4 | 619009178427244631 | 2026-10-31 08:01:57 | Esther | Cashier F. Ndayisaba | 09:45 | STELLA EXPRESS LTD | LARGE_BUS | 60 | NYABUGOGO | KIZIGURO | 4356 |
| RAD 421 Y | 2026-10-12 15:45 | 1 | 649812520267613920 | 2026-10-12 14:34:55 | Esther | Cashier L. Mukeshimana | 15:45 | VIRUNGA EXPRESS LTD | BUS | 30 | NYABUGOGO | BUTARO | 5940 |

Weakness: the trip details (company, bus type, capacity, route, fare) are repeated on every ticket row.

## Step 3: 2NF
Problem removed: **partial dependency**. The trip details depend only on (plate_no, departure_datetime), which is part of the key, not on serial_no. They move to a trip table. Ticket details depend on the whole key and stay.

TRIP_2NF (key: plate_no, departure_datetime)

| plate_no | departure_datetime | boarding_time | company_name | bus_type | bus_capacity | origin | destination | fare_rwf |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| RAB 308 Z | 2026-10-31 09:45 | 09:45 | STELLA EXPRESS LTD | LARGE_BUS | 60 | NYABUGOGO | KIZIGURO | 4356 |
| RAD 421 Y | 2026-10-12 15:45 | 15:45 | VIRUNGA EXPRESS LTD | BUS | 30 | NYABUGOGO | BUTARO | 5940 |

TICKET_2NF (key: plate_no, departure_datetime, serial_no)

| plate_no | departure_datetime | serial_no | ticket_number | issue_datetime | customer_name | cashier_name |
| --- | --- | --- | --- | --- | --- | --- |
| RAB 308 Z | 2026-10-31 09:45 | 1 | 680238443223666894 | 2026-10-31 09:07:48 | Sandrine | Cashier F. Ndayisaba |
| RAB 308 Z | 2026-10-31 09:45 | 2 | 641023383802100320 | 2026-10-31 08:56:10 | Chantal | Cashier G. Uwase |
| RAB 308 Z | 2026-10-31 09:45 | 4 | 619009178427244631 | 2026-10-31 08:01:57 | Esther | Cashier F. Ndayisaba |
| RAD 421 Y | 2026-10-12 15:45 | 1 | 649812520267613920 | 2026-10-12 14:34:55 | Esther | Cashier L. Mukeshimana |

## Step 4: 3NF
Problem removed: **transitive dependencies** inside TRIP_2NF.
- plate_no -> company_name, bus_type and bus_capacity: the bus details move to **Bus**, and the company name to **Company**.
- (origin, destination) -> fare_rwf: route and fare move to **Route**.
- boarding_time equals the departure time in every row that has it, so it is derivable and is dropped.
- cashier_name -> company_name: a cashier works for one company, so cashiers get their own table, **Cashier**.
- serial_no is not kept in the final design (it only numbers passengers on a trip, and the ticket id already identifies each ticket).

Surrogate ids (companyId, busId and so on) replace long text keys. The printed 18-digit ticket number becomes `ticketId`.

**Known limitation (decision to confirm):** in Bus, `type` and `seats` are both kept, but type decides seats (LARGE_BUS = 60, BUS = 30, MINIBUS = 18). That is a transitive dependency inside Bus, so Bus is strictly in 2NF, not 3NF. It is accepted to keep the design simple. To be fully 3NF, keep only `seats` in Bus (drop `type`), or restore a separate bus type table.

Final tables, with the same real rows:

Company
| companyId | name |
| --- | --- |
| 1 | STELLA EXPRESS LTD |
| 2 | VIRUNGA EXPRESS LTD |

Bus
| busId | plateNo | type | seats | companyId |
| --- | --- | --- | --- | --- |
| 1 | RAB 308 Z | LARGE_BUS | 60 | 1 |
| 2 | RAD 421 Y | BUS | 30 | 2 |

Route
| routeId | origin | destination | fare |
| --- | --- | --- | --- |
| 1 | NYABUGOGO | KIZIGURO | 4356 |
| 2 | NYABUGOGO | BUTARO | 5940 |

Trip
| tripId | departureTime | busId | routeId |
| --- | --- | --- | --- |
| 1 | 2026-10-31 09:45 | 1 | 1 |
| 2 | 2026-10-12 15:45 | 2 | 2 |

Cashier
| cashierId | name | companyId |
| --- | --- | --- |
| 1 | Cashier F. Ndayisaba | 1 |
| 2 | Cashier G. Uwase | 1 |
| 3 | Cashier L. Mukeshimana | 2 |

Ticket
| ticketId | createdAt | customerName | tripId | cashierId |
| --- | --- | --- | --- | --- |
| 680238443223666894 | 2026-10-31 09:07:48 | Sandrine | 1 | 1 |
| 641023383802100320 | 2026-10-31 08:56:10 | Chantal | 1 | 2 |
| 619009178427244631 | 2026-10-31 08:01:57 | Esther | 1 | 1 |
| 649812520267613920 | 2026-10-12 14:34:55 | Esther | 2 | 3 |

Design decision: no passenger table. The file holds only a first name printed on each ticket, which does not identify a person, so `customerName` stays an attribute of Ticket.

## Mapping every raw field
| Raw field | Target table.column | Conversion needed in Phase IV |
| --- | --- | --- |
| ticket_number | Ticket.ticketId | Keep as text (18 digits). Remove 9 duplicate rows |
| serial_no | Dropped | Only numbers passengers on a trip |
| issue_datetime | Ticket.createdAt | Text to timestamp |
| departure_datetime | Trip.departureTime | Text to timestamp. 10 rows are DD/MM/YYYY |
| boarding_time | Dropped | Equals the departure time (missing in 14 rows), so it is derivable |
| company_name | Company.name | Trim and standardise case |
| plate_no | Bus.plateNo | Trim and standardise case |
| origin | Route.origin | Uppercase (16 rows "Nyabugogo"), BYUMBA to GICUMBI |
| destination | Route.destination | Trim (5 rows "MUSANZE "), BYUMBA to GICUMBI |
| fare_rwf | Route.fare | Text to number (15 rows have a comma, e.g. "1,980") |
| customer_name | Ticket.customerName | None |
| cashier_name | Cashier.name | 11 rows missing, so Ticket.cashierId is optional |
| bus_type | Bus.type | None |
| bus_capacity | Bus.seats | Text to number |
