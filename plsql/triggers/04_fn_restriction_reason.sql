-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE FUNCTION fn_restriction_reason (
  p_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
  v_today   DATE := TRUNC(pkg_bt_rule.now);
  v_day     DATE := TRUNC(NVL(p_date, pkg_bt_rule.now));
  v_holiday holidays.holiday_name%TYPE;
BEGIN
  SELECT MAX(holiday_name)
    INTO v_holiday
    FROM holidays
   WHERE holiday_date = v_day
     AND holiday_date BETWEEN v_today AND ADD_MONTHS(v_today, 1);

  IF v_holiday IS NOT NULL THEN
    RETURN 'Public holiday (' || v_holiday || ', ' ||
           TO_CHAR(v_day, 'fmDay DD Month YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') || ')';
  END IF;

  IF TO_CHAR(v_day, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') IN ('SAT', 'SUN') THEN
    RETURN NULL;
  END IF;

  RETURN 'Weekday (' || TO_CHAR(v_day, 'fmDay DD Month YYYY', 'NLS_DATE_LANGUAGE=ENGLISH') || ')';

EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'fn_restriction_reason failed: ' || SQLERRM);
END fn_restriction_reason;
/

SHOW ERRORS FUNCTION fn_restriction_reason
