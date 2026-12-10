-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

ALTER SESSION SET CONTAINER = c_28938_elysee_busticket_db;

CREATE USER elysee_admin IDENTIFIED BY elysee;
GRANT DBA TO elysee_admin;

SELECT sys_context('USERENV', 'CON_NAME') AS container FROM dual;
SELECT grantee, granted_role FROM dba_role_privs WHERE grantee = 'ELYSEE_ADMIN';