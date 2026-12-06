-- ============================================================
-- Phase IV - Task 7: Staging table audit
-- Project: CoffeeTrack | Student ID: 29506
-- Purpose: Inspect staging columns and current row counts
-- before loading raw data.
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 180
SET FEEDBACK ON
SET VERIFY OFF

PROMPT === Connected schema ===
SHOW USER
SHOW CON_NAME

PROMPT === Staging table columns and data types ===
COLUMN TABLE_NAME FORMAT A25
COLUMN COLUMN_NAME FORMAT A30
COLUMN DATA_TYPE FORMAT A18
COLUMN NULLABLE FORMAT A8

SELECT table_name,
       column_id,
       column_name,
       data_type,
       data_length,
       nullable
FROM user_tab_columns
WHERE table_name IN (
    'STG_COFFEE_RAW',
    'STG_COFFEE_CLEAN',
    'STG_COFFEE_TYPED'
)
ORDER BY table_name, column_id;

PROMPT === Current staging table row counts ===
SELECT 'STG_COFFEE_RAW' AS table_name, COUNT(*) AS row_count
FROM STG_COFFEE_RAW
UNION ALL
SELECT 'STG_COFFEE_CLEAN', COUNT(*)
FROM STG_COFFEE_CLEAN
UNION ALL
SELECT 'STG_COFFEE_TYPED', COUNT(*)
FROM STG_COFFEE_TYPED;

PROMPT === Staging table constraints ===
COLUMN CONSTRAINT_NAME FORMAT A32
COLUMN CONSTRAINT_TYPE FORMAT A8
COLUMN STATUS FORMAT A12

SELECT table_name,
       constraint_name,
       constraint_type,
       status
FROM user_constraints
WHERE table_name IN (
    'STG_COFFEE_RAW',
    'STG_COFFEE_CLEAN',
    'STG_COFFEE_TYPED'
)
ORDER BY table_name, constraint_type, constraint_name;

PROMPT === Audit timestamp ===
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS audit_time
FROM dual;
