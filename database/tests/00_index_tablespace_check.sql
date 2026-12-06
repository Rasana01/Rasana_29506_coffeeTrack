-- =========================================================
-- Project: CoffeeTrack
-- Student ID: 29506
-- Phase IV - Task 5: Index tablespace pre-check
-- Database: WED_29506_RASANA_COFFEE_DB
-- File: 00_index_tablespace_check.sql
-- Purpose: Verify COFFEE_IDX availability and user quota
-- before creating new indexes.
-- =========================================================

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 120
SET PAGESIZE 50
SET TRIMSPOOL ON

PROMPT
SHOW USER
PROMPT
SHOW CON_NAME
PROMPT

PROMPT === A. Check whether COFFEE_IDX exists ===

SELECT tablespace_name,
       status,
       contents
FROM user_tablespaces
WHERE tablespace_name = 'COFFEE_IDX';

PROMPT
PROMPT === B. Check this user's quota on COFFEE_IDX ===

SELECT tablespace_name,
       bytes,
       max_bytes,
       blocks,
       max_blocks
FROM user_ts_quotas
WHERE tablespace_name = 'COFFEE_IDX';

PROMPT
PROMPT === C. Current user's default tablespace ===

SELECT username,
       default_tablespace,
       temporary_tablespace
FROM user_users;

PROMPT
PROMPT === D. Check execution-plan table availability ===

SELECT table_name
FROM user_tables
WHERE table_name = 'PLAN_TABLE';

PROMPT
PROMPT === E. Audit execution time ===

COLUMN RUN_TIME FORMAT A25
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS RUN_TIME
FROM DUAL;

PROMPT
PROMPT === END OF INDEX TABLESPACE PRE-CHECK ===
