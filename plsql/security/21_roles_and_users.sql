-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- PDB        : c_28938_elysee_busticket_db

SET SERVEROUTPUT ON

-- ---------- clean re-run ----------
BEGIN
  FOR u IN (SELECT username FROM all_users
             WHERE username IN ('BT_CASHIER', 'BT_MANAGER', 'BT_AUDITOR', 'BT_GUEST')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  FOR r IN (SELECT role FROM dba_roles
             WHERE role IN ('BT_CASHIER_ROLE', 'BT_MANAGER_ROLE', 'BT_AUDITOR_ROLE')) LOOP
    EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
  END LOOP;
  FOR p IN (SELECT DISTINCT profile FROM dba_profiles WHERE profile = 'BT_STAFF_PROFILE') LOOP
    EXECUTE IMMEDIATE 'DROP PROFILE ' || p.profile;
  END LOOP;
END;
/

-- ---------- profile: lock accounts after repeated wrong passwords ----------
CREATE PROFILE bt_staff_profile LIMIT
  FAILED_LOGIN_ATTEMPTS 5
  PASSWORD_LOCK_TIME    1/24      -- locked for one hour
  PASSWORD_LIFE_TIME    90
  SESSIONS_PER_USER     3
  IDLE_TIME             30;       -- minutes

-- ---------- roles ----------
CREATE ROLE bt_cashier_role;
CREATE ROLE bt_manager_role;
CREATE ROLE bt_auditor_role;

-- Cashier: actions only through procedures
GRANT EXECUTE ON sp_sell_ticket         TO bt_cashier_role;
GRANT EXECUTE ON sp_cancel_ticket       TO bt_cashier_role;
GRANT EXECUTE ON sp_reschedule_ticket   TO bt_cashier_role;
GRANT EXECUTE ON pkg_ticketing          TO bt_cashier_role;
GRANT EXECUTE ON fn_seats_left          TO bt_cashier_role;
GRANT EXECUTE ON fn_is_trip_bookable    TO bt_cashier_role;
GRANT EXECUTE ON fn_get_route_id        TO bt_cashier_role;
GRANT EXECUTE ON fn_refund_amount       TO bt_cashier_role;
GRANT EXECUTE ON fn_search_trips        TO bt_cashier_role;
GRANT EXECUTE ON fn_restriction_reason  TO bt_cashier_role;
GRANT SELECT  ON vw_route_fares         TO bt_cashier_role;
GRANT SELECT  ON vw_trip_load           TO bt_cashier_role;
GRANT SELECT  ON vw_upcoming_holidays   TO bt_cashier_role;

-- Manager: reports and scheduling
GRANT SELECT  ON vw_ticket_details      TO bt_manager_role;
GRANT SELECT  ON vw_daily_sales         TO bt_manager_role;
GRANT SELECT  ON vw_trip_load           TO bt_manager_role;
GRANT SELECT  ON vw_route_fares         TO bt_manager_role;
GRANT SELECT  ON vw_upcoming_holidays   TO bt_manager_role;
GRANT EXECUTE ON fn_trip_revenue        TO bt_manager_role;
GRANT EXECUTE ON sp_add_trip            TO bt_manager_role;

-- Auditor: read the evidence, change nothing
GRANT SELECT  ON audit_log              TO bt_auditor_role;
GRANT SELECT  ON holidays               TO bt_auditor_role;
GRANT SELECT  ON vw_upcoming_holidays   TO bt_auditor_role;

-- ---------- users ----------
CREATE USER bt_cashier IDENTIFIED BY "Cashier_2026" PROFILE bt_staff_profile
  DEFAULT TABLESPACE busticket_data TEMPORARY TABLESPACE busticket_temp QUOTA 0 ON busticket_data;
CREATE USER bt_manager IDENTIFIED BY "Manager_2026" PROFILE bt_staff_profile
  DEFAULT TABLESPACE busticket_data TEMPORARY TABLESPACE busticket_temp QUOTA 0 ON busticket_data;
CREATE USER bt_auditor IDENTIFIED BY "Auditor_2026" PROFILE bt_staff_profile
  DEFAULT TABLESPACE busticket_data TEMPORARY TABLESPACE busticket_temp QUOTA 0 ON busticket_data;
CREATE USER bt_guest   IDENTIFIED BY "Guest_2026"   PROFILE bt_staff_profile
  DEFAULT TABLESPACE busticket_data TEMPORARY TABLESPACE busticket_temp QUOTA 0 ON busticket_data;

GRANT CREATE SESSION TO bt_cashier, bt_manager, bt_auditor, bt_guest;
GRANT bt_cashier_role TO bt_cashier;
GRANT bt_manager_role TO bt_manager;
GRANT bt_auditor_role TO bt_auditor;
-- bt_guest: CREATE SESSION only, used to prove an account without privileges is blocked

-- ---------- evidence ----------
COLUMN grantee    FORMAT A16
COLUMN privilege  FORMAT A10
COLUMN table_name FORMAT A24

SELECT grantee, privilege, table_name
  FROM user_tab_privs_made
 WHERE grantee LIKE 'BT\_%' ESCAPE '\'
 ORDER BY grantee, privilege, table_name;

SELECT grantee, granted_role FROM dba_role_privs
 WHERE grantee LIKE 'BT\_%' ESCAPE '\' ORDER BY grantee;

SELECT username, profile, account_status FROM dba_users
 WHERE username LIKE 'BT\_%' ESCAPE '\' ORDER BY username;
