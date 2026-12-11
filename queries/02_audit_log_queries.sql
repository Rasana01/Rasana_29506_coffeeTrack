-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Queries 02 - Phase VI: audit log reports
-- Run as RASANA_ADMIN or AUDITOR_USER (prefix tables with rasana_admin. for the auditor).
SET LINESIZE 220 PAGESIZE 100 FEEDBACK ON
SHOW CON_NAME
COLUMN db_user FORMAT A14
COLUMN table_name FORMAT A20 TRUNCATED
COLUMN result FORMAT A8
COLUMN reason FORMAT A32 TRUNCATED
COLUMN logged_at FORMAT A20
COLUMN message FORMAT A70 TRUNCATED

PROMPT === Q1. The 15 most recent attempts (who, when, what, result) ===
SELECT * FROM (
  SELECT audit_id, TO_CHAR(logged_at,'DD-MON-YY HH24:MI:SS') AS logged_at, db_user, table_name, operation, result, reason, effective_date, simulated
  FROM audit_log ORDER BY audit_id DESC) WHERE ROWNUM <= 15;

PROMPT === Q2. Attempts per user and result ===
SELECT db_user, result, COUNT(*) AS attempts FROM audit_log GROUP BY db_user, result ORDER BY db_user, result;

PROMPT === Q3. Attempts per table, operation and result ===
SELECT table_name, operation, result, COUNT(*) AS attempts FROM audit_log GROUP BY table_name, operation, result ORDER BY table_name, operation, result;

PROMPT === Q4. Denied attempts with the message the user saw ===
SELECT * FROM (SELECT audit_id, db_user, table_name, operation, reason, message FROM audit_log WHERE result = 'DENIED' ORDER BY audit_id DESC) WHERE ROWNUM <= 10;

PROMPT === Q5. Allowed changes with the number of rows affected ===
SELECT * FROM (SELECT audit_id, db_user, table_name, operation, rows_affected, effective_date FROM audit_log WHERE result = 'ALLOWED' ORDER BY audit_id DESC) WHERE ROWNUM <= 10;

PROMPT === Q6. Simulated versus real days (simulated = Y means the test clock was on) ===
SELECT simulated, result, COUNT(*) AS attempts FROM audit_log GROUP BY simulated, result ORDER BY 1, 2;

PROMPT === Q7. The holidays of the upcoming month ===
SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;

PROMPT === Q8. All holidays with their weekday ===
SELECT holiday_date, TO_CHAR(holiday_date,'FMDay','NLS_DATE_LANGUAGE=ENGLISH') AS weekday, holiday_name FROM holidays ORDER BY holiday_date;
