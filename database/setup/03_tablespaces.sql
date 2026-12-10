-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

CREATE TABLESPACE busticket_data
  DATAFILE '/opt/oracle/oradata/FREE/c_28938_elysee_busticket_db/busticket_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE busticket_idx
  DATAFILE '/opt/oracle/oradata/FREE/c_28938_elysee_busticket_db/busticket_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE busticket_temp
  TEMPFILE '/opt/oracle/oradata/FREE/c_28938_elysee_busticket_db/busticket_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER elysee_admin
  DEFAULT TABLESPACE busticket_data
  TEMPORARY TABLESPACE busticket_temp
  QUOTA UNLIMITED ON busticket_data
  QUOTA UNLIMITED ON busticket_idx;