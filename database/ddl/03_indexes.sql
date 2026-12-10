-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE INDEX idx_bus_company_id ON bus (company_id) TABLESPACE busticket_idx;

CREATE INDEX idx_bus_bus_type_id ON bus (bus_type_id) TABLESPACE busticket_idx;

CREATE INDEX idx_trip_route_id_departure_time ON trip (route_id, departure_time) TABLESPACE busticket_idx;

CREATE INDEX idx_ticket_trip_id ON ticket (trip_id) TABLESPACE busticket_idx;

CREATE INDEX idx_ticket_cashier_id ON ticket (cashier_id) TABLESPACE busticket_idx;

CREATE INDEX idx_route_origin ON route (origin) TABLESPACE busticket_idx;

CREATE INDEX idx_ticket_created_at_day ON ticket (TRUNC(created_at)) TABLESPACE busticket_idx;

SELECT index_name, table_name, uniqueness, tablespace_name
  FROM user_indexes
 WHERE table_name IN ('COMPANY','BUS_TYPE','ROUTE','BUS','CASHIER','TRIP','TICKET')
 ORDER BY table_name, index_name;
