-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

select name,
       open_mode
  from v$pdbs;
select sys_context(
   'USERENV',
   'CON_NAME'
) as pdb_name,
       sys_context(
          'USERENV',
          'SESSION_USER'
       ) as db_user,
       to_char(
          sysdate,
          'YYYY-MM-DD HH24:MI:SS'
       ) as run_at
  from dual;

select username,
       default_tablespace,
       temporary_tablespace
  from dba_users
 where username = 'SHEMA_ADMIN';
select tablespace_name,
       max_bytes
  from dba_ts_quotas
 where username = 'SHEMA_ADMIN';

select d.tablespace_name,
       round(d.bytes / 1048576) as size_mb,
       d.autoextensible,
       round(d.increment_by * t.block_size / 1048576) as next_mb,
       round(d.maxbytes / 1048576) as max_mb
  from dba_data_files d
  join dba_tablespaces t
on t.tablespace_name = d.tablespace_name
 where d.tablespace_name like 'BUSTICKET%'
union all
select f.tablespace_name,
       round(f.bytes / 1048576),
       f.autoextensible,
       round(f.increment_by * t.block_size / 1048576),
       round(f.maxbytes / 1048576)
  from dba_temp_files f
  join dba_tablespaces t
on t.tablespace_name = f.tablespace_name
 where f.tablespace_name like 'BUSTICKET%';

select log_mode
  from v$database;