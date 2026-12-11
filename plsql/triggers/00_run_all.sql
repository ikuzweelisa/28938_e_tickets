-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON
SET ECHO ON

@@01_tbl_holidays.sql
@@02_tbl_audit_log.sql
@@03_pkg_bt_rule_spec.sql
@@04_fn_restriction_reason.sql
@@05_sp_log_attempt.sql
@@06_pkg_bt_rule_body.sql
@@07_sp_check_dml_rule.sql
@@08_trg_company_dml.sql
@@09_trg_bus_type_dml.sql
@@10_trg_route_dml.sql
@@11_trg_bus_dml.sql
@@12_trg_cashier_dml.sql
@@13_trg_trip_dml.sql
@@14_trg_ticket_compound.sql
@@15_trg_audit_log_protect.sql
@@16_vw_upcoming_holidays.sql
@@18_vw_audit_log.sql
@@17_compile_check.sql
