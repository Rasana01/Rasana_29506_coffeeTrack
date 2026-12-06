-- ============================================================
-- Phase IV - Task 6: View schema audit
-- Project: CoffeeTrack
-- Student ID: 29506
-- Purpose: Inspect columns before creating the required views.
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 180
SET FEEDBACK ON
SET VERIFY OFF

PROMPT === Connected user and database ===
SHOW USER
SHOW CON_NAME

PROMPT === Existing views ===
COLUMN VIEW_NAME FORMAT A35
SELECT view_name
FROM user_views
ORDER BY view_name;

PROMPT === Columns needed for CoffeeTrack views ===
COLUMN TABLE_NAME FORMAT A25
COLUMN COLUMN_NAME FORMAT A30
COLUMN DATA_TYPE FORMAT A18
COLUMN NULLABLE FORMAT A8

SELECT table_name,
       column_id,
       column_name,
       data_type,
       data_length,
       data_precision,
       data_scale,
       nullable
FROM user_tab_columns
WHERE table_name IN (
    'LOT',
    'REGION',
    'COUNTRY',
    'SPECIES',
    'FARM',
    'PRODUCER',
    'MILL',
    'VARIETY',
    'PROCESSING_METHOD',
    'CUPPING_ASSESSMENT',
    'ASSESSMENT_SCORE',
    'SCORE_ATTRIBUTE',
    'GRADE',
    'QUALITY_ALERT'
)
ORDER BY table_name, column_id;

PROMPT === End of view schema audit ===
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS audit_time
FROM dual;
