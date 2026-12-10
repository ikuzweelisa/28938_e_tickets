-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT h.holiday_date,
       TO_CHAR(h.holiday_date, 'fmDay', 'NLS_DATE_LANGUAGE=ENGLISH') AS day_name,
       h.holiday_name,
       h.holiday_date - TRUNC(pkg_bt_rule.now)                       AS days_away
  FROM holidays h
 WHERE h.holiday_date BETWEEN TRUNC(pkg_bt_rule.now)
                          AND ADD_MONTHS(TRUNC(pkg_bt_rule.now), 1)
WITH READ ONLY;

SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;
