# Data Dictionary

## Company

- companyId: Primary key, required, unique
- name: name, required, unique

## Bus

- busId: identifier, primary key, required, unique
- plateNo: number plate, required, unique
- type: MINIBUS, BUS, or LARGE_BUS, required
- seats: maximum passenger capacity, required
- companyId:  foreign key, required

## Route

- routeId: identifier, primary key, required, unique
- origin: starting town, required
- destination: destination town, required
- fare: Price, required

## Trip

- tripId: identifier, primary key, required, unique
- departureTime: departure date and time, required
- busId: bus identifier, foreign key to Bus, required
- routeId: route identifier, foreign key to Route, required

## Cashier

- cashierId: identifier, primary key, required, unique
- name: cashier name, required
- companyId: company identifier, foreign key to Company, required

## Ticket

- ticketId: 18-digit ticket number, primary key, required, unique
- createdAt: ticket issue date and time, required
- customerName: passenger first name, required
- tripId: trip identifier, foreign key to Trip, required
- cashierId: cashier identifier, foreign key to Cashier, optional

## Relationships

- Company - Bus
- Company - Cashier
- Bus - Trip
- Route - Trip
- Trip - Ticket
- Cashier - Ticket

## Business Rules

- The number of tickets on a trip cannot exceed the seats of its bus.
- The fare on a ticket follows the fare of the trip's route.
- A bus cannot have two trips departing at the same time.
