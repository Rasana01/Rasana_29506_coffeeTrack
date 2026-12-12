-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 02 - Phase VI: ACCESS CONTROL - who can do what, and the audit log shows the user name
-- Run from the repository root as RASANA_ADMIN:  @tests/phase6/02_test_users_and_privileges.sql
-- The script CONNECTs as other users (lab passwords, see script 28) and reconnects as admin.
-- This is a demonstration script: read each result against the comment above it.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK ON VERIFY OFF LINESIZE 200 PAGESIZE 60 TRIMSPOOL ON
SET VERIFY OFF
ACCEPT pw CHAR PROMPT 'Password of the lab users (the one you chose in script 28): ' HIDE
DEFINE cs = localhost:1521/wed_29506_rasana_coffee_db
ACCEPT adminpw CHAR PROMPT 'Password of RASANA_ADMIN: ' HIDE
SPOOL tests/phase6/results/02_test_users_and_privileges.log
SHOW USER
SHOW CON_NAME
COLUMN lot_free NEW_VALUE v_lot NOPRINT
COLUMN cb_id NEW_VALUE v_cb NOPRINT
PROMPT Setup: the admin creates one temporary test lot on a simulated Saturday (removed at the end)
EXEC pkg_test_clock.set_test_date(DATE '2026-12-12', 30)
DELETE FROM lot WHERE lot_number = 'P6-TEST-LOT';
INSERT INTO lot (region_id, species_id, number_of_bags, lot_number)
SELECT r.rid, sp.sid, 1, 'P6-TEST-LOT' FROM (SELECT MIN(region_id) rid FROM region) r, (SELECT MIN(species_id) sid FROM species) sp;
COMMIT;
SELECT lot_id AS lot_free FROM lot WHERE lot_number = 'P6-TEST-LOT';
SELECT MIN(cert_body_id) AS cb_id FROM certification_body;

PROMPT
PROMPT === 1. INTERN_USER (can log in, has NO privileges): every access is blocked ===
CONNECT intern_user/&pw@&cs
SHOW USER
SHOW CON_NAME
PROMPT Expected: ORA-00942 table or view does not exist
SELECT COUNT(*) FROM rasana_admin.lot;
PROMPT Expected: ORA-00942
SELECT COUNT(*) FROM rasana_admin.audit_log;
PROMPT Expected: ORA-00942 / ORA-06550 (procedure not visible)
EXEC rasana_admin.pkg_test_clock.set_test_date(DATE '2026-12-12');

PROMPT
PROMPT === 2. CUPPER_USER: can read and register assessments, nothing else ===
CONNECT cupper_user/&pw@&cs
SHOW USER
SHOW CON_NAME
PROMPT Allowed: reading lots
SELECT COUNT(*) AS lots_visible FROM rasana_admin.lot;
PROMPT Expected: ORA-01031 insufficient privileges (no INSERT privilege on LOT)
INSERT INTO rasana_admin.lot (region_id, species_id, number_of_bags) VALUES (1, 1, 1);
PROMPT Expected: ORA-00942 (cannot even see the audit log)
SELECT COUNT(*) FROM rasana_admin.audit_log;
PROMPT Expected: ORA-01031/ORA-00942 (cannot read or change the holidays)
DELETE FROM rasana_admin.holidays;
PROMPT Expected: ORA-06550 / PLS-00201 (no EXECUTE on the test clock)
EXEC rasana_admin.pkg_test_clock.set_test_date(DATE '2026-12-12');

PROMPT
PROMPT === 3. Admin simulates a WEEKDAY (Mon 14-Dec-2026); CUPPER_USER tries to register an assessment ===
CONNECT rasana_admin/&adminpw@&cs
EXEC pkg_test_clock.set_test_date(DATE '2026-12-14', 30)
CONNECT cupper_user/&pw@&cs
SHOW USER
VARIABLE aid NUMBER
VARIABLE tot NUMBER
VARIABLE gr VARCHAR2(60)
VARIABLE al VARCHAR2(5)
PROMPT Expected: ORA-20901 DENIED ... not allowed on weekdays
EXEC rasana_admin.proc_register_assessment(&v_lot, &v_cb, DATE '2026-12-14', NULL, SYS.ODCINUMBERLIST(8,8,8,8,8,8,8,8,8,8), :aid, :tot, :gr, :al);
ROLLBACK;

PROMPT
PROMPT === 4. Admin simulates a WEEKEND (Sat 12-Dec-2026); CUPPER_USER registers an assessment ===
CONNECT rasana_admin/&adminpw@&cs
EXEC pkg_test_clock.set_test_date(DATE '2026-12-12', 30)
CONNECT cupper_user/&pw@&cs
SHOW USER
VARIABLE aid NUMBER
VARIABLE tot NUMBER
VARIABLE gr VARCHAR2(60)
VARIABLE al VARCHAR2(5)
PROMPT Expected: PL/SQL procedure successfully completed (allowed on a weekend)
EXEC rasana_admin.proc_register_assessment(&v_lot, &v_cb, DATE '2026-12-12', NULL, SYS.ODCINUMBERLIST(8,8,8,8,8,8,8,8,8,8), :aid, :tot, :gr, :al);
ROLLBACK;

PROMPT
PROMPT === 5. AUDITOR_USER: reads the audit log, cannot change anything ===
CONNECT auditor_user/&pw@&cs
SHOW USER
SHOW CON_NAME
COLUMN db_user FORMAT A14
COLUMN table_name FORMAT A20
COLUMN operation FORMAT A10
COLUMN result FORMAT A8
PROMPT Allowed: the attempts by CUPPER_USER, with the user name (summary per table, operation and result)
SELECT db_user, table_name, operation, result, COUNT(*) AS attempts, MAX(effective_date) AS day_used
FROM rasana_admin.audit_log WHERE db_user = 'CUPPER_USER'
GROUP BY db_user, table_name, operation, result ORDER BY result, table_name, operation;
PROMPT Expected: ORA-01031 (read-only: cannot add rows to the audit log)
INSERT INTO rasana_admin.audit_log (db_user, table_name, operation, result, effective_date) VALUES ('X','LOT','INSERT','ALLOWED',SYSDATE);
PROMPT Expected: ORA-01031
DELETE FROM rasana_admin.audit_log;
PROMPT Expected: ORA-06550 / PLS-00201 (no EXECUTE on the registration procedure)
EXEC rasana_admin.proc_register_assessment(1, 1, SYSDATE, NULL, SYS.ODCINUMBERLIST(8,8,8,8,8,8,8,8,8,8), :aid, :tot, :gr, :al);

CONNECT rasana_admin/&adminpw@&cs
PROMPT Cleanup: remove the temporary test lot (simulated Saturday), then switch the test clock off
EXEC pkg_test_clock.set_test_date(DATE '2026-12-12', 30)
DELETE FROM assessment_score WHERE assessment_id IN (SELECT assessment_id FROM cupping_assessment WHERE lot_id = &v_lot);
DELETE FROM quality_alert WHERE assessment_id IN (SELECT assessment_id FROM cupping_assessment WHERE lot_id = &v_lot);
DELETE FROM cupping_assessment WHERE lot_id = &v_lot;
DELETE FROM lot WHERE lot_id = &v_lot;
COMMIT;
EXEC pkg_test_clock.clear_test_date
SHOW USER
SHOW CON_NAME
SPOOL OFF
