-- ============================================================
-- Phase IV - Task 8: Cleaning audit
-- Project: CoffeeTrack | Student ID: 29506
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 180
SET FEEDBACK ON
SET VERIFY OFF

PROMPT === Database and schema ===
SHOW USER
SHOW CON_NAME

PROMPT === CLEAN_LOG structure ===
DESC CLEAN_LOG

PROMPT === CLEAN_LOG row count ===
SELECT COUNT(*) AS clean_log_rows
FROM CLEAN_LOG;

PROMPT === Cleaning log sample ===
SELECT *
FROM (
    SELECT *
    FROM CLEAN_LOG
)
WHERE ROWNUM <= 10;

PROMPT === Raw and clean row counts ===
SELECT 'STG_COFFEE_RAW' AS table_name, COUNT(*) AS row_count
FROM STG_COFFEE_RAW
UNION ALL
SELECT 'STG_COFFEE_CLEAN', COUNT(*)
FROM STG_COFFEE_CLEAN
UNION ALL
SELECT 'STG_COFFEE_TYPED', COUNT(*)
FROM STG_COFFEE_TYPED;

PROMPT === Duplicate raw ROW_ID values ===
SELECT COUNT(*) AS duplicate_row_id_groups
FROM (
    SELECT ROW_ID
    FROM STG_COFFEE_RAW
    GROUP BY ROW_ID
    HAVING COUNT(*) > 1
);

PROMPT === Duplicate clean ROW_ID values ===
SELECT COUNT(*) AS duplicate_row_id_groups
FROM (
    SELECT ROW_ID
    FROM STG_COFFEE_CLEAN
    GROUP BY ROW_ID
    HAVING COUNT(*) > 1
);

PROMPT === Sample raw versus clean values ===
SELECT *
FROM (
    SELECT r.ROW_ID,
           r.SPECIES AS RAW_SPECIES,
           c.SPECIES AS CLEAN_SPECIES,
           r.COUNTRY_OF_ORIGIN AS RAW_COUNTRY,
           c.COUNTRY_OF_ORIGIN AS CLEAN_COUNTRY,
           r.REGION AS RAW_REGION,
           c.REGION AS CLEAN_REGION,
           r.PROCESSING_METHOD AS RAW_PROCESS,
           c.PROCESSING_METHOD AS CLEAN_PROCESS
    FROM STG_COFFEE_RAW r
    JOIN STG_COFFEE_CLEAN c
      ON c.ROW_ID = r.ROW_ID
    ORDER BY r.ROW_ID
)
WHERE ROWNUM <= 15;

PROMPT === Cleaning audit timestamp ===
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS audit_time
FROM dual;
