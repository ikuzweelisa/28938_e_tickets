-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db


SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, USER AS username, SYSDATE AS shown_at FROM dual;

SELECT suite, test_id, category, description, expected, actual, outcome,
       TO_CHAR(run_at, 'YYYY-MM-DD HH24:MI:SS') AS run_at
  FROM test_result
 ORDER BY suite, test_id;

SELECT suite,
       COUNT(*)                                         AS tests,
       SUM(CASE WHEN outcome = 'PASS' THEN 1 ELSE 0 END) AS passed,
       SUM(CASE WHEN outcome = 'FAIL' THEN 1 ELSE 0 END) AS failed,
       SUM(CASE WHEN category = 'NORMAL'  THEN 1 ELSE 0 END) AS normal_cases,
       SUM(CASE WHEN category = 'EDGE'    THEN 1 ELSE 0 END) AS edge_cases,
       SUM(CASE WHEN category = 'INVALID' THEN 1 ELSE 0 END) AS invalid_cases
  FROM test_result
 GROUP BY ROLLUP (suite)
 ORDER BY suite;
