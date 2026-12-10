-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db



CREATE TABLE cleaning_log (
  step_no           NUMBER(2),
  step_description  VARCHAR2(200),
  rows_changed      NUMBER(8),
  logged_at         DATE DEFAULT SYSDATE
) TABLESPACE busticket_data;

CREATE TABLE stg_ticket_clean TABLESPACE busticket_data AS SELECT * FROM stg_ticket_raw;

DECLARE v NUMBER;
BEGIN
  UPDATE stg_ticket_clean SET
         ticket_number = TRIM(ticket_number), serial_no = TRIM(serial_no),
         issue_datetime = TRIM(issue_datetime), departure_datetime = TRIM(departure_datetime),
         boarding_time = TRIM(boarding_time), company_name = TRIM(company_name),
         plate_no = TRIM(plate_no), origin = TRIM(origin), destination = TRIM(destination),
         fare_rwf = TRIM(fare_rwf), customer_name = TRIM(customer_name),
         cashier_name = TRIM(cashier_name), bus_type = TRIM(bus_type), bus_capacity = TRIM(bus_capacity)
   WHERE ticket_number <> TRIM(ticket_number) OR serial_no <> TRIM(serial_no)
      OR issue_datetime <> TRIM(issue_datetime) OR departure_datetime <> TRIM(departure_datetime)
      OR boarding_time <> TRIM(boarding_time) OR company_name <> TRIM(company_name)
      OR plate_no <> TRIM(plate_no) OR origin <> TRIM(origin) OR destination <> TRIM(destination)
      OR fare_rwf <> TRIM(fare_rwf) OR customer_name <> TRIM(customer_name)
      OR cashier_name <> TRIM(cashier_name) OR bus_type <> TRIM(bus_type) OR bus_capacity <> TRIM(bus_capacity);
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (1, 'Trim spaces in all text columns', v);
  COMMIT;
END;
/

DECLARE v NUMBER;
BEGIN
  UPDATE stg_ticket_clean SET
         origin = UPPER(origin), destination = UPPER(destination), company_name = UPPER(company_name),
         plate_no = UPPER(plate_no), bus_type = UPPER(bus_type)
   WHERE origin <> UPPER(origin) OR destination <> UPPER(destination) OR company_name <> UPPER(company_name)
      OR plate_no <> UPPER(plate_no) OR bus_type <> UPPER(bus_type);
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (2, 'Convert origin, destination, company, plate and bus type to UPPER case', v);
  COMMIT;
END;
/

-- ---------- Step 3: merge spelling variants: BYUMBA is the old name of GICUMBI (expected 10) ----------
DECLARE v NUMBER;
BEGIN
  UPDATE stg_ticket_clean SET
         origin      = CASE WHEN origin      = 'BYUMBA' THEN 'GICUMBI' ELSE origin      END,
         destination = CASE WHEN destination = 'BYUMBA' THEN 'GICUMBI' ELSE destination END
   WHERE origin = 'BYUMBA' OR destination = 'BYUMBA';
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (3, 'Merge spelling variant BYUMBA into GICUMBI (origin or destination)', v);
  COMMIT;
END;
/

DECLARE v NUMBER;
BEGIN
  UPDATE stg_ticket_clean SET fare_rwf = REPLACE(fare_rwf, ',', '') WHERE fare_rwf LIKE '%,%';
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (4, 'Remove thousands comma from fare_rwf', v);
  COMMIT;
END;
/

DECLARE v NUMBER;
BEGIN
  UPDATE stg_ticket_clean
     SET departure_datetime = TO_CHAR(TO_DATE(departure_datetime, 'DD/MM/YYYY HH24:MI'), 'YYYY-MM-DD HH24:MI')
   WHERE departure_datetime LIKE '%/%';
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (5, 'Standardise departure_datetime to YYYY-MM-DD HH24:MI', v);
  COMMIT;
END;
/

DECLARE v NUMBER;
BEGIN
  DELETE FROM stg_ticket_clean
   WHERE ROWID NOT IN (SELECT MIN(ROWID) FROM stg_ticket_clean GROUP BY ticket_number);
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (6, 'Delete duplicate rows (same ticket_number)', v);
  COMMIT;
END;
/

ALTER TABLE stg_ticket_clean ADD (
  ticket_id    NUMBER(18),
  issue_dt     DATE,
  departure_dt DATE,
  fare         NUMBER(8),
  seats        NUMBER(3)
);

DECLARE v NUMBER;
BEGIN
  UPDATE stg_ticket_clean SET
         ticket_id    = TO_NUMBER(ticket_number),
         issue_dt     = TO_DATE(issue_datetime, 'YYYY-MM-DD HH24:MI:SS'),
         departure_dt = TO_DATE(departure_datetime, 'YYYY-MM-DD HH24:MI'),
         fare         = TO_NUMBER(fare_rwf),
         seats        = TO_NUMBER(bus_capacity);
  v := SQL%ROWCOUNT;
  INSERT INTO cleaning_log (step_no, step_description, rows_changed) VALUES (7, 'Convert ticket number, dates, fare and seats to NUMBER/DATE', v);
  COMMIT;
END;
/

-- ---------- Report ----------
SELECT step_no, step_description, rows_changed FROM cleaning_log ORDER BY step_no;
SELECT COUNT(*) AS raw_rows FROM stg_ticket_raw;      -- 3002
SELECT COUNT(*) AS clean_rows FROM stg_ticket_clean;  -- 2993
