-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SET SERVEROUTPUT ON SIZE UNLIMITED

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE test_result PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -942 THEN RAISE; END IF;   -- -942: table did not exist yet
END;
/

CREATE TABLE test_result (
  suite       VARCHAR2(20)   CONSTRAINT nn_test_result_suite   NOT NULL,
  test_id     VARCHAR2(10)   CONSTRAINT nn_test_result_test_id NOT NULL,
  category    VARCHAR2(10)   CONSTRAINT nn_test_result_category NOT NULL,
  description VARCHAR2(200),
  expected    VARCHAR2(300),
  actual      VARCHAR2(300),
  outcome     VARCHAR2(4),
  message     VARCHAR2(1000),
  run_at      DATE DEFAULT SYSDATE,
  CONSTRAINT pk_test_result          PRIMARY KEY (suite, test_id),
  CONSTRAINT ck_test_result_category CHECK (category IN ('NORMAL', 'EDGE', 'INVALID', 'TXN')),
  CONSTRAINT ck_test_result_outcome  CHECK (outcome IN ('PASS', 'FAIL'))
) TABLESPACE busticket_data;

CREATE OR REPLACE PACKAGE pkg_test_util AUTHID DEFINER AS
  -- 'ORA-20003' for an error code, 'no error' for 0
  FUNCTION err_code (p_sqlcode IN NUMBER) RETURN VARCHAR2;
  -- Delete the previous run of one suite
  PROCEDURE reset_suite (p_suite IN VARCHAR2);
  -- Record one test and print it
  PROCEDURE log_result (
    p_suite    IN VARCHAR2,
    p_test_id  IN VARCHAR2,
    p_category IN VARCHAR2,
    p_desc     IN VARCHAR2,
    p_expected IN VARCHAR2,
    p_actual   IN VARCHAR2,
    p_message  IN VARCHAR2 DEFAULT NULL
  );
END pkg_test_util;
/

CREATE OR REPLACE PACKAGE BODY pkg_test_util AS

  FUNCTION err_code (p_sqlcode IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    IF p_sqlcode = 0 THEN
      RETURN 'no error';
    END IF;
    RETURN 'ORA-' || LPAD(ABS(p_sqlcode), 5, '0');
  END err_code;

  PROCEDURE reset_suite (p_suite IN VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    DELETE FROM test_result WHERE suite = p_suite;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('===== ' || p_suite || ' | ' || SYS_CONTEXT('USERENV', 'CON_NAME') ||
                         ' | ' || USER || ' | ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') || ' =====');
  END reset_suite;

  PROCEDURE log_result (
    p_suite    IN VARCHAR2,
    p_test_id  IN VARCHAR2,
    p_category IN VARCHAR2,
    p_desc     IN VARCHAR2,
    p_expected IN VARCHAR2,
    p_actual   IN VARCHAR2,
    p_message  IN VARCHAR2 DEFAULT NULL
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_outcome VARCHAR2(4);
  BEGIN
    v_outcome := CASE WHEN NVL(p_expected, '~') = NVL(p_actual, '~') THEN 'PASS' ELSE 'FAIL' END;

    INSERT INTO test_result (suite, test_id, category, description, expected, actual, outcome, message)
    VALUES (p_suite, p_test_id, p_category, SUBSTR(p_desc, 1, 200),
            SUBSTR(p_expected, 1, 300), SUBSTR(p_actual, 1, 300), v_outcome, SUBSTR(p_message, 1, 1000));
    COMMIT;

    DBMS_OUTPUT.PUT_LINE(RPAD(p_test_id, 5) || ' ' || RPAD(v_outcome, 5) || RPAD(p_category, 8) ||
                         p_desc || ' | expected: ' || p_expected || ' | actual: ' || p_actual);
    IF p_message IS NOT NULL THEN
      DBMS_OUTPUT.PUT_LINE('            message: ' || p_message);
    END IF;
  END log_result;

END pkg_test_util;
/

SHOW ERRORS PACKAGE BODY pkg_test_util
