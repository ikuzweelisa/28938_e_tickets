-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE PLUGGABLE DATABASE c_28938_elysee_busticket_db
  ADMIN USER ikuzwe IDENTIFIED BY 123
  FILE_NAME_CONVERT = (
    '/opt/oracle/oradata/FREE/pdbseed/',
    '/opt/oracle/oradata/FREE/c_28938_elysee_busticket_db/'
  );

ALTER PLUGGABLE DATABASE c_28938_elysee_busticket_db OPEN;
ALTER PLUGGABLE DATABASE c_28938_elysee_busticket_db SAVE STATE;

SELECT name, open_mode FROM v$pdbs;
SELECT con_name, state FROM dba_pdb_saved_states;
