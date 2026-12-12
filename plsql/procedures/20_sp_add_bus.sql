-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


CREATE OR REPLACE PROCEDURE sp_add_bus (
  p_plate_no    IN  bus.plate_no%TYPE,
  p_bus_type_id IN  bus.bus_type_id%TYPE,
  p_company_id  IN  bus.company_id%TYPE,
  p_bus_id      OUT bus.bus_id%TYPE
)
IS
  v_plate  bus.plate_no%TYPE;
  v_exists PLS_INTEGER;
BEGIN
  BEGIN
    v_plate := UPPER(TRIM(p_plate_no));
  EXCEPTION
    WHEN VALUE_ERROR THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
        'Plate number is too long.');
  END;

  IF v_plate IS NULL THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
      'Plate number is required.');
  END IF;

  BEGIN
    SELECT 1 INTO v_exists FROM bus_type WHERE bus_type_id = p_bus_type_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_not_found,
        'Bus type ' || NVL(TO_CHAR(p_bus_type_id), '(empty)') || ' does not exist.');
  END;

  BEGIN
    SELECT 1 INTO v_exists FROM company WHERE company_id = p_company_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_not_found,
        'Company ' || NVL(TO_CHAR(p_company_id), '(empty)') || ' does not exist.');
  END;

  INSERT INTO bus (plate_no, bus_type_id, company_id)
  VALUES (v_plate, p_bus_type_id, p_company_id)
  RETURNING bus_id INTO p_bus_id;

EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_busy,
      'Bus ' || v_plate || ' is already registered.');
  WHEN pkg_bt_const.e_check_violated THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bad_name,
      'Plate number must match Rwanda format (for example: RAD 123 A).');
  WHEN pkg_bt_const.e_fk_parent_missing THEN
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_bus_not_found,
      'Selected bus type or company does not exist.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(pkg_bt_const.c_err_unexpected, 'sp_add_bus failed: ' || SQLERRM);
END sp_add_bus;
/

SHOW ERRORS PROCEDURE sp_add_bus
