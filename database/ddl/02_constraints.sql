-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


ALTER TABLE company  ADD CONSTRAINT pk_company  PRIMARY KEY (company_id)  USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE bus_type ADD CONSTRAINT pk_bus_type PRIMARY KEY (bus_type_id) USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE route    ADD CONSTRAINT pk_route    PRIMARY KEY (route_id)    USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE bus      ADD CONSTRAINT pk_bus      PRIMARY KEY (bus_id)      USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE cashier  ADD CONSTRAINT pk_cashier  PRIMARY KEY (cashier_id)  USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE trip     ADD CONSTRAINT pk_trip     PRIMARY KEY (trip_id)     USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE ticket   ADD CONSTRAINT pk_ticket   PRIMARY KEY (ticket_id)   USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;

-- ---------- UNIQUE ----------
ALTER TABLE company  ADD CONSTRAINT uq_company_company_name        UNIQUE (company_name)               USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE bus_type ADD CONSTRAINT uq_bus_type_type_name          UNIQUE (type_name)                  USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE bus      ADD CONSTRAINT uq_bus_plate_no                UNIQUE (plate_no)                   USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE route    ADD CONSTRAINT uq_route_origin_destination    UNIQUE (origin, destination)        USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE cashier  ADD CONSTRAINT uq_cashier_company_id_cashier_name UNIQUE (company_id, cashier_name) USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;
ALTER TABLE trip     ADD CONSTRAINT uq_trip_bus_id_departure_time  UNIQUE (bus_id, departure_time)     USING INDEX TABLESPACE busticket_idx ENABLE VALIDATE;

-- ---------- CHECK ----------
ALTER TABLE company  ADD CONSTRAINT ck_company_company_name  CHECK (company_name = UPPER(TRIM(company_name))) ENABLE VALIDATE;
ALTER TABLE bus_type ADD CONSTRAINT ck_bus_type_type_name    CHECK (type_name IN ('MINIBUS','BUS','LARGE_BUS')) ENABLE VALIDATE;
ALTER TABLE bus_type ADD CONSTRAINT ck_bus_type_seats        CHECK (seats BETWEEN 1 AND 100) ENABLE VALIDATE;
ALTER TABLE route    ADD CONSTRAINT ck_route_origin          CHECK (origin = UPPER(TRIM(origin))) ENABLE VALIDATE;
ALTER TABLE route    ADD CONSTRAINT ck_route_destination     CHECK (destination = UPPER(TRIM(destination))) ENABLE VALIDATE;
ALTER TABLE route    ADD CONSTRAINT ck_route_origin_destination CHECK (origin <> destination) ENABLE VALIDATE;
ALTER TABLE route    ADD CONSTRAINT ck_route_fare            CHECK (fare > 0) ENABLE VALIDATE;
ALTER TABLE bus      ADD CONSTRAINT ck_bus_plate_no          CHECK (REGEXP_LIKE(plate_no, '^R[A-Z]{2} [0-9]{3} [A-Z]$')) ENABLE VALIDATE;
ALTER TABLE trip     ADD CONSTRAINT ck_trip_departure_time   CHECK (departure_time >= DATE '2020-01-01') ENABLE VALIDATE;
ALTER TABLE ticket   ADD CONSTRAINT ck_ticket_ticket_id      CHECK (ticket_id >= 100000000000000000) ENABLE VALIDATE;   -- exactly 18 digits
ALTER TABLE ticket   ADD CONSTRAINT ck_ticket_created_at     CHECK (created_at >= DATE '2020-01-01') ENABLE VALIDATE;
ALTER TABLE ticket   ADD CONSTRAINT ck_ticket_customer_name  CHECK (customer_name = TRIM(customer_name)) ENABLE VALIDATE;

-- ---------- FOREIGN KEYS (rule chosen in Task 4) ----------
-- NO ACTION is Oracle's default: no ON DELETE clause is written.
ALTER TABLE bus     ADD CONSTRAINT fk_bus_company   FOREIGN KEY (company_id)  REFERENCES company (company_id)   ENABLE VALIDATE;                  -- NO ACTION
ALTER TABLE bus     ADD CONSTRAINT fk_bus_bus_type  FOREIGN KEY (bus_type_id) REFERENCES bus_type (bus_type_id) ENABLE VALIDATE;                 -- NO ACTION
ALTER TABLE trip    ADD CONSTRAINT fk_trip_bus      FOREIGN KEY (bus_id)      REFERENCES bus (bus_id)           ENABLE VALIDATE;                  -- NO ACTION
ALTER TABLE trip    ADD CONSTRAINT fk_trip_route    FOREIGN KEY (route_id)    REFERENCES route (route_id)       ENABLE VALIDATE;                  -- NO ACTION
ALTER TABLE ticket  ADD CONSTRAINT fk_ticket_trip   FOREIGN KEY (trip_id)     REFERENCES trip (trip_id)         ENABLE VALIDATE;                  -- NO ACTION
ALTER TABLE cashier ADD CONSTRAINT fk_cashier_company FOREIGN KEY (company_id) REFERENCES company (company_id) ON DELETE CASCADE ENABLE VALIDATE;  -- CASCADE
ALTER TABLE ticket  ADD CONSTRAINT fk_ticket_cashier FOREIGN KEY (cashier_id) REFERENCES cashier (cashier_id) ON DELETE SET NULL ENABLE VALIDATE; -- SET NULL

-- ---------- Show the result ----------
SELECT table_name, constraint_name, constraint_type, status, validated, delete_rule
  FROM user_constraints
 WHERE table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET')
   AND constraint_type IN ('P','U','C','R')
 ORDER BY table_name, constraint_type, constraint_name;
