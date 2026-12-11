-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE TABLE company (
  company_id    NUMBER(10)   GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_company_company_id NOT NULL,
  company_name  VARCHAR2(60) CONSTRAINT nn_company_company_name NOT NULL
) TABLESPACE busticket_data;

CREATE TABLE bus_type (
  bus_type_id   NUMBER(10)   GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_bus_type_bus_type_id NOT NULL,
  type_name     VARCHAR2(20) CONSTRAINT nn_bus_type_type_name NOT NULL,
  seats         NUMBER(3)    CONSTRAINT nn_bus_type_seats NOT NULL
) TABLESPACE busticket_data;

CREATE TABLE route (
  route_id      NUMBER(10)   GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_route_route_id NOT NULL,
  origin        VARCHAR2(40) CONSTRAINT nn_route_origin NOT NULL,
  destination   VARCHAR2(40) CONSTRAINT nn_route_destination NOT NULL,
  fare          NUMBER(8)    CONSTRAINT nn_route_fare NOT NULL
) TABLESPACE busticket_data;

CREATE TABLE bus (
  bus_id        NUMBER(10)   GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_bus_bus_id NOT NULL,
  plate_no      VARCHAR2(12) CONSTRAINT nn_bus_plate_no NOT NULL,
  bus_type_id   NUMBER(10)   CONSTRAINT nn_bus_bus_type_id NOT NULL,
  company_id    NUMBER(10)   CONSTRAINT nn_bus_company_id NOT NULL
) TABLESPACE busticket_data;

CREATE TABLE cashier (
  cashier_id    NUMBER(10)   GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_cashier_cashier_id NOT NULL,
  cashier_name  VARCHAR2(40) CONSTRAINT nn_cashier_cashier_name NOT NULL,
  company_id    NUMBER(10)   CONSTRAINT nn_cashier_company_id NOT NULL
) TABLESPACE busticket_data;

CREATE TABLE trip (
  trip_id        NUMBER(10)  GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_trip_trip_id NOT NULL,
  departure_time DATE        CONSTRAINT nn_trip_departure_time NOT NULL,
  bus_id         NUMBER(10)  CONSTRAINT nn_trip_bus_id NOT NULL,
  route_id       NUMBER(10)  CONSTRAINT nn_trip_route_id NOT NULL
) TABLESPACE busticket_data;

CREATE TABLE ticket (
  ticket_id      NUMBER(18)   CONSTRAINT nn_ticket_ticket_id NOT NULL,
  created_at     DATE         DEFAULT SYSDATE CONSTRAINT nn_ticket_created_at NOT NULL,
  customer_name  VARCHAR2(40) CONSTRAINT nn_ticket_customer_name NOT NULL,
  trip_id        NUMBER(10)   CONSTRAINT nn_ticket_trip_id NOT NULL,
  cashier_id     NUMBER(10)                       -- optional: 11 raw tickets have no cashier
  ,used_at       DATE                             -- set when the ticket is scanned
) TABLESPACE busticket_data;

SELECT table_name, tablespace_name FROM user_tables
 WHERE table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET') ORDER BY table_name;
