# Dataset card: Rwanda Intercity Bus Tickets

|  |  |
| --- | --- |
| Source | https://www.kaggle.com/datasets/shemaelyssa/rwanda-transport |
| Licence | MIT |
| Format | CSV, UTF-8, comma-separated, 1 header row |
| Size | 457,609 bytes |


## Columns
`ticket_number, serial_no, issue_datetime, departure_datetime, boarding_time, company_name, plate_no, origin, destination, fare_rwf, customer_name, cashier_name, bus_type, bus_capacity`

## Data quality Report

| Check | Count |
| --- | --- |
| Rows / distinct `ticket_number` values | 3,002 / 2,993 |
| Exact duplicate rows (same ticket repeated) | 9 |
| Missing `boarding_time` | 14 |
| Missing `cashier_name` | 11 |
| Other missing values | 0 |
