-- =========================================================
-- Project: CoffeeTrack
-- Student ID: 29506
-- Phase IV - Task 5: Index creation and execution plans
-- Database: WED_29506_RASANA_COFFEE_DB
-- File: 03_indexes.sql
--
-- Existing-index audit found 15 FK columns without leading
-- index coverage. REGION_ID is covered by the composite LOT
-- index created below. The other 14 FK columns receive
-- single-column indexes.
--
-- All new indexes are placed in COFFEE_IDX.
-- Existing PK/UK indexes in COFFEE_DATA are not duplicated.
-- =========================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON
SET LINESIZE 180
SET PAGESIZE 100
SET TRIMSPOOL ON

PROMPT
SHOW USER
PROMPT
SHOW CON_NAME
PROMPT

PROMPT === Phase IV - Task 5: Index creation ===
PROMPT

PROMPT === A. Execution plan BEFORE new indexes ===
PROMPT The hint names the planned composite index. Before creation,
PROMPT Oracle cannot use it; the plan shows the pre-index access path.

DELETE FROM PLAN_TABLE
WHERE statement_id = 'LOT_BEFORE_IDX';

EXPLAIN PLAN
SET STATEMENT_ID = 'LOT_BEFORE_IDX'
FOR
SELECT /*+ INDEX(l IDX_LOT_REGION_HYEAR) */
       l.LOT_ID,
       l.REGION_ID,
       l.HARVEST_YEAR,
       l.NUMBER_OF_BAGS
FROM LOT l
WHERE l.REGION_ID = 1
  AND l.HARVEST_YEAR IS NOT NULL;

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY(
    'PLAN_TABLE',
    'LOT_BEFORE_IDX',
    'BASIC +PREDICATE'
));

PROMPT
PROMPT === B. Create missing foreign-key indexes ===
PROMPT Each index supports joins and parent-key delete/update checks.

CREATE INDEX IDX_AS_SCORE_ATTR
ON ASSESSMENT_SCORE (ATTRIBUTE_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_CA_CERT_BODY
ON CUPPING_ASSESSMENT (CERT_BODY_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_CA_CUPPER
ON CUPPING_ASSESSMENT (CUPPER_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_CA_GRADE
ON CUPPING_ASSESSMENT (GRADE_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_CA_LOT
ON CUPPING_ASSESSMENT (LOT_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_COMPANY
ON LOT (COMPANY_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_FARM
ON LOT (FARM_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_MILL
ON LOT (MILL_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_OWNER
ON LOT (OWNER_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_PROCESS
ON LOT (PROCESS_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_PRODUCER
ON LOT (PRODUCER_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_SPECIES
ON LOT (SPECIES_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_LOT_VARIETY
ON LOT (VARIETY_ID)
TABLESPACE COFFEE_IDX;

CREATE INDEX IDX_QA_ASSESSMENT
ON QUALITY_ALERT (ASSESSMENT_ID)
TABLESPACE COFFEE_IDX;

PROMPT
PROMPT === C. Composite index ===
PROMPT Leading REGION_ID covers FK_LOT_REGION; HARVEST_YEAR
PROMPT supports combined region/year filtering and reporting.

CREATE INDEX IDX_LOT_REGION_HYEAR
ON LOT (REGION_ID, HARVEST_YEAR)
TABLESPACE COFFEE_IDX;

PROMPT
PROMPT === D. Function-based index ===
PROMPT Supports case-insensitive searches on LOT_NUMBER using UPPER().

CREATE INDEX IDX_LOT_UPPER_NUMBER
ON LOT (UPPER(LOT_NUMBER))
TABLESPACE COFFEE_IDX;

PROMPT
PROMPT === E. Gather table statistics ===

BEGIN
    DBMS_STATS.GATHER_TABLE_STATS(
        ownname => USER,
        tabname => 'LOT',
        cascade => TRUE
    );
END;
/

PROMPT
PROMPT === F. Execution plan AFTER new indexes ===

DELETE FROM PLAN_TABLE
WHERE statement_id = 'LOT_AFTER_IDX';

EXPLAIN PLAN
SET STATEMENT_ID = 'LOT_AFTER_IDX'
FOR
SELECT /*+ INDEX(l IDX_LOT_REGION_HYEAR) */
       l.LOT_ID,
       l.REGION_ID,
       l.HARVEST_YEAR,
       l.NUMBER_OF_BAGS
FROM LOT l
WHERE l.REGION_ID = 1
  AND l.HARVEST_YEAR IS NOT NULL;

SELECT *
FROM TABLE(DBMS_XPLAN.DISPLAY(
    'PLAN_TABLE',
    'LOT_AFTER_IDX',
    'BASIC +PREDICATE'
));

PROMPT
PROMPT === G. Verify foreign-key index coverage ===

COLUMN FK_TABLE FORMAT A25
COLUMN FK_NAME FORMAT A32
COLUMN FK_COLUMN FORMAT A25
COLUMN INDEX_STATUS FORMAT A12

SELECT c.table_name AS fk_table,
       c.constraint_name AS fk_name,
       cc.column_name AS fk_column,
       CASE
           WHEN EXISTS (
               SELECT 1
               FROM user_ind_columns ic
               WHERE ic.table_name = c.table_name
                 AND ic.column_name = cc.column_name
                 AND ic.column_position = 1
           )
           THEN 'COVERED'
           ELSE 'MISSING'
       END AS index_status
FROM user_constraints c
JOIN user_cons_columns cc
  ON cc.constraint_name = c.constraint_name
 AND cc.table_name = c.table_name
WHERE c.constraint_type = 'R'
ORDER BY c.table_name, c.constraint_name, cc.position;

PROMPT
PROMPT === H. Verify newly created indexes and tablespace ===

COLUMN INDEX_NAME FORMAT A30
COLUMN TABLE_NAME FORMAT A25
COLUMN TABLESPACE_NAME FORMAT A20
COLUMN UNIQUENESS FORMAT A10

SELECT index_name,
       table_name,
       uniqueness,
       tablespace_name
FROM user_indexes
WHERE tablespace_name = 'COFFEE_IDX'
ORDER BY table_name, index_name;

PROMPT
PROMPT === I. Index creation summary ===

SELECT COUNT(*) AS NEW_INDEX_COUNT
FROM user_indexes
WHERE tablespace_name = 'COFFEE_IDX';

PROMPT
PROMPT === J. Execution timestamp ===

COLUMN RUN_TIME FORMAT A25
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS RUN_TIME
FROM DUAL;

PROMPT
PROMPT === END OF INDEX CREATION ===
