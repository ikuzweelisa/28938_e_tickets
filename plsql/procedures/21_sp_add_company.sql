-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE OR REPLACE PROCEDURE sp_add_company (
  p_company_name IN  company.company_name%TYPE,
  p_company_id   OUT company.company_id%TYPE
)
IS
  v_name company.company_name%TYPE;
BEGIN
  BEGIN
    v_name := UPPER(TRIM(p_company_name));
  EXCEPTION
    WHEN VALUE_ERROR THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
        'Company name is too long.');
  END;

  IF v_name IS NULL THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
      'Company name is required.');
  END IF;

  INSERT INTO company (company_name)
  VALUES (v_name)
  RETURNING company_id INTO p_company_id;

EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_busy,
      'Company ' || v_name || ' already exists.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sp_add_company failed: ' || SQLERRM);
END sp_add_company;
/

SHOW ERRORS PROCEDURE sp_add_company
