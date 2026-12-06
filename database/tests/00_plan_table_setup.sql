-- =========================================================
-- Project: CoffeeTrack
-- Student ID: 29506
-- Phase IV - Task 5: Execution plan setup
-- Database: WED_29506_RASANA_COFFEE_DB
-- File: 00_plan_table_setup.sql
-- Purpose: Create Oracle PLAN_TABLE for EXPLAIN PLAN.
-- =========================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 50

PROMPT
SHOW USER
PROMPT
SHOW CON_NAME
PROMPT

PROMPT === Creating Oracle PLAN_TABLE ===
@?/rdbms/admin/utlxplan.sql

PROMPT
PROMPT === Verifying PLAN_TABLE ===

SELECT table_name
FROM user_tables
WHERE table_name = 'PLAN_TABLE';

PROMPT
PROMPT === Setup execution time ===

COLUMN RUN_TIME FORMAT A25
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS RUN_TIME
FROM DUAL;

PROMPT
PROMPT === END OF PLAN TABLE SETUP ===
