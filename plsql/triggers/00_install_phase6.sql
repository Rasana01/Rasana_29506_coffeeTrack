-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 00 - Phase VI installer. Run from the repository root as RASANA_ADMIN:
--   sqlplus rasana_admin/<your_password>@localhost:1521/wed_29506_rasana_coffee_db
--   SQL> SET FEEDBACK ON
--   SQL> @plsql/triggers/00_install_phase6.sql
-- Phase V (plsql/00_run_all.sql) must already be installed.

SET SERVEROUTPUT ON
SET FEEDBACK ON
SHOW CON_NAME
@plsql/triggers/20_holidays_table.sql
@plsql/triggers/21_app_config_and_audit_log.sql
@plsql/triggers/22_pkg_test_clock.sql
@plsql/triggers/23_fn_day_status.sql
@plsql/triggers/24_pkg_security_spec.sql
@plsql/triggers/25_pkg_security_body.sql
@plsql/triggers/26_triggers_simple.sql
@plsql/triggers/27_trigger_compound.sql
@plsql/triggers/29_sql_injection_safe_search.sql
@plsql/triggers/28_security_roles_users.sql

PROMPT === Compilation check ===
COL object_name FORMAT A32
SELECT object_name, object_type, status FROM user_objects
WHERE object_name IN ('PKG_TEST_CLOCK','FN_DAY_STATUS','FN_HOLIDAY_NAME','PKG_SECURITY','PROC_SEARCH_LOTS',
 'VW_UPCOMING_HOLIDAYS','TRG_LOT_RULE','TRG_ASSESSMENT_SCORE_RULE','TRG_QUALITY_ALERT_RULE',
 'TRG_CUPPING_ASSESSMENT_RULE','TRG_AUDIT_LOG_APPEND_ONLY')
ORDER BY object_type, object_name;
SELECT CASE WHEN COUNT(*) = 13 AND SUM(CASE WHEN status='VALID' THEN 1 ELSE 0 END) = 13
       THEN 'ALL 13 PHASE VI OBJECTS VALID' ELSE 'PROBLEM: check invalid objects' END AS result
FROM user_objects
WHERE object_name IN ('PKG_TEST_CLOCK','FN_DAY_STATUS','FN_HOLIDAY_NAME','PKG_SECURITY','PROC_SEARCH_LOTS',
 'VW_UPCOMING_HOLIDAYS','TRG_LOT_RULE','TRG_ASSESSMENT_SCORE_RULE','TRG_QUALITY_ALERT_RULE',
 'TRG_CUPPING_ASSESSMENT_RULE','TRG_AUDIT_LOG_APPEND_ONLY');
