-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE TABLE holidays (
  holiday_date  DATE          CONSTRAINT nn_holidays_holiday_date NOT NULL,
  holiday_name  VARCHAR2(60)  CONSTRAINT nn_holidays_holiday_name NOT NULL,
  notes         VARCHAR2(200),
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_date) USING INDEX TABLESPACE busticket_idx,
  CONSTRAINT ck_holidays_holiday_date CHECK (holiday_date = TRUNC(holiday_date)),
  CONSTRAINT ck_holidays_holiday_name CHECK (holiday_name = TRIM(holiday_name))
) TABLESPACE busticket_data;

INSERT INTO holidays VALUES (DATE '2026-12-25', 'Christmas Day', NULL);
INSERT INTO holidays VALUES (DATE '2026-12-26', 'Boxing Day', 'Falls on a Saturday');
INSERT INTO holidays VALUES (DATE '2026-12-28', 'Boxing Day (in lieu)', 'estimate: Monday after a weekend holiday');
INSERT INTO holidays VALUES (DATE '2027-01-01', 'New Year''s Day', NULL);
INSERT INTO holidays VALUES (DATE '2027-01-02', 'New Year Holiday', 'Falls on a Saturday');
INSERT INTO holidays VALUES (DATE '2027-01-04', 'New Year Holiday (in lieu)', 'estimate: Monday after a weekend holiday');
INSERT INTO holidays VALUES (DATE '2027-02-01', 'National Heroes'' Day', NULL);
INSERT INTO holidays VALUES (DATE '2027-03-10', 'Eid al-Fitr', 'estimate: depends on moon sighting');
INSERT INTO holidays VALUES (DATE '2027-03-26', 'Good Friday', NULL);
INSERT INTO holidays VALUES (DATE '2027-03-29', 'Easter Monday', NULL);
INSERT INTO holidays VALUES (DATE '2027-04-07', 'Genocide against the Tutsi Memorial Day', NULL);
INSERT INTO holidays VALUES (DATE '2027-05-01', 'Labour Day', 'Falls on a Saturday');
INSERT INTO holidays VALUES (DATE '2027-05-16', 'Eid al-Adha', 'estimate: depends on moon sighting');
INSERT INTO holidays VALUES (DATE '2027-05-17', 'Eid al-Adha (in lieu)', 'estimate');
INSERT INTO holidays VALUES (DATE '2027-07-01', 'Independence Day', NULL);
INSERT INTO holidays VALUES (DATE '2027-07-04', 'Liberation Day', 'Falls on a Sunday');
INSERT INTO holidays VALUES (DATE '2027-07-05', 'Liberation Day (in lieu)', 'estimate');
INSERT INTO holidays VALUES (DATE '2027-08-06', 'Umuganura Day', 'First Friday of August');
INSERT INTO holidays VALUES (DATE '2027-08-15', 'Assumption Day', 'Falls on a Sunday');
INSERT INTO holidays VALUES (DATE '2027-08-16', 'Assumption Day (in lieu)', 'estimate');
INSERT INTO holidays VALUES (DATE '2027-12-25', 'Christmas Day', 'Falls on a Saturday');
INSERT INTO holidays VALUES (DATE '2027-12-26', 'Boxing Day', 'Falls on a Sunday');
INSERT INTO holidays VALUES (DATE '2027-12-27', 'Boxing Day (in lieu)', 'estimate');
COMMIT;

SELECT holiday_date, TO_CHAR(holiday_date, 'Dy', 'NLS_DATE_LANGUAGE=ENGLISH') AS day, holiday_name, notes
  FROM holidays ORDER BY holiday_date;
