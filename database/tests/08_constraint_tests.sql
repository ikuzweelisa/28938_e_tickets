-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C

-- 1. PRIMARY KEY (duplicate): copy an existing ticket_id.   Expect ORA-00001 ... PK_TICKET
INSERT INTO ticket (ticket_id, customer_name, trip_id)
SELECT ticket_id, 'Test', trip_id FROM ticket WHERE ROWNUM = 1;

-- 2. PRIMARY KEY (null).                                    Expect ORA-01400 cannot insert NULL into TICKET.TICKET_ID
INSERT INTO ticket (ticket_id, customer_name, trip_id)
VALUES (NULL, 'Test', (SELECT MIN(trip_id) FROM trip));

-- 3. FOREIGN KEY: ticket for a trip that does not exist.    Expect ORA-02291 ... FK_TICKET_TRIP - parent key not found
INSERT INTO ticket (ticket_id, customer_name, trip_id)
VALUES (100000000000000001, 'Test', 999999);

-- 3b. FOREIGN KEY on UPDATE: move a trip to a bus that does not exist.  Expect ORA-02291 ... FK_TRIP_BUS
UPDATE trip SET bus_id = 999999 WHERE trip_id = (SELECT MIN(trip_id) FROM trip);

-- 4. NOT NULL: company without a name.                      Expect ORA-01400 cannot insert NULL into COMPANY.COMPANY_NAME
INSERT INTO company (company_name) VALUES (NULL);

-- 5. UNIQUE: second company with an existing name.          Expect ORA-00001 ... UQ_COMPANY_COMPANY_NAME
INSERT INTO company (company_name) VALUES ('RITCO LTD');

-- 5b. UNIQUE (composite): same bus, same departure time as an existing trip.  Expect ORA-00001 ... UQ_TRIP_BUS_ID_DEPARTURE_TIME
INSERT INTO trip (departure_time, bus_id, route_id)
SELECT departure_time, bus_id, route_id FROM trip WHERE ROWNUM = 1;

-- 6. CHECK: fare must be greater than 0.                    Expect ORA-02290 ... CK_ROUTE_FARE
INSERT INTO route (origin, destination, fare) VALUES ('KIGALI', 'HUYE', 0);

-- 6b. CHECK: plate number must look like RAB 123 C.         Expect ORA-02290 ... CK_BUS_PLATE_NO
UPDATE bus SET plate_no = 'ABC' WHERE ROWNUM = 1;

-- 6c. CHECK: bus type must be MINIBUS, BUS or LARGE_BUS.    Expect ORA-02290 ... CK_BUS_TYPE_TYPE_NAME
INSERT INTO bus_type (type_name, seats) VALUES ('TRAIN', 200);

-- 7. DEFAULT (not a rejection, it fills the column): created_at is left out and gets SYSDATE.
INSERT INTO ticket (ticket_id, customer_name, trip_id)
VALUES (100000000000000002, 'DefaultTest', (SELECT MIN(trip_id) FROM trip));
SELECT ticket_id, customer_name, created_at, SYSDATE AS now FROM ticket WHERE ticket_id = 100000000000000002;
ROLLBACK;
