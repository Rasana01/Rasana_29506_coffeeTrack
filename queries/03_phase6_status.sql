-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Queries 03 - Phase VI: status of everything installed (for the screenshot of the setup)
-- Run as RASANA_ADMIN from the repository root: @queries/03_phase6_status.sql
SET LINESIZE 160 PAGESIZE 60 FEEDBACK ON
SHOW USER
SHOW CON_NAME
COLUMN object_name FORMAT A30
PROMPT === Phase VI objects and their status ===
SELECT object_name, object_type, status FROM user_objects
WHERE object_name IN ('PKG_TEST_CLOCK','FN_DAY_STATUS','FN_HOLIDAY_NAME','PKG_SECURITY','PROC_SEARCH_LOTS',
 'VW_UPCOMING_HOLIDAYS','TRG_LOT_RULE','TRG_ASSESSMENT_SCORE_RULE','TRG_QUALITY_ALERT_RULE',
 'TRG_CUPPING_ASSESSMENT_RULE','TRG_AUDIT_LOG_APPEND_ONLY','HOLIDAYS','AUDIT_LOG','APP_CONFIG')
ORDER BY object_type, object_name;
PROMPT === Tables: holidays loaded and audit rows so far ===
SELECT (SELECT COUNT(*) FROM holidays) AS holidays, (SELECT COUNT(*) FROM audit_log) AS audit_rows FROM dual;
PROMPT === Triggers on the protected tables ===
COLUMN trigger_name FORMAT A30
COLUMN table_name FORMAT A22
COLUMN trigger_type FORMAT A22
SELECT trigger_name, table_name, trigger_type, triggering_event, status FROM user_triggers
WHERE trigger_name LIKE 'TRG\_%RULE' ESCAPE '\' OR trigger_name = 'TRG_AUDIT_LOG_APPEND_ONLY' ORDER BY table_name;
PROMPT === Roles and users (access control) ===
COLUMN grantee FORMAT A18
COLUMN granted_role FORMAT A20
SELECT grantee, granted_role FROM dba_role_privs
WHERE grantee IN ('CUPPER_USER','MANAGER_USER','WAREHOUSE_USER','AUDITOR_USER','INTERN_USER') ORDER BY 1;
