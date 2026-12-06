-- =========================================================
-- Project: CoffeeTrack
-- Student ID: 29506
-- Phase IV - Task 5: Existing index audit
-- Database: WED_29506_RASANA_COFFEE_DB
-- File: 00_index_audit.sql
-- Purpose: Inspect existing indexes and FK index coverage
-- before creating 03_indexes.sql.
-- =========================================================

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 180
SET PAGESIZE 100
SET TRIMSPOOL ON

PROMPT
SHOW USER
PROMPT
SHOW CON_NAME
PROMPT

PROMPT === A. Existing indexes ===

COLUMN INDEX_NAME FORMAT A30
COLUMN TABLE_NAME FORMAT A25
COLUMN UNIQUENESS FORMAT A10
COLUMN INDEX_TYPE FORMAT A18
COLUMN TABLESPACE_NAME FORMAT A20
COLUMN COLUMN_NAME FORMAT A25
COLUMN COLUMN_EXPRESSION FORMAT A45

SELECT i.index_name,
       i.table_name,
       i.uniqueness,
       i.index_type,
       i.tablespace_name,
       c.column_position,
       NVL(c.column_name, '(expression)') AS column_name,
       e.column_expression
FROM user_indexes i
LEFT JOIN user_ind_columns c
       ON c.index_name = i.index_name
      AND c.table_name = i.table_name
LEFT JOIN user_ind_expressions e
       ON e.index_name = c.index_name
      AND e.table_name = c.table_name
      AND e.column_position = c.column_position
ORDER BY i.table_name, i.index_name, c.column_position;

PROMPT
PROMPT === B. Foreign key index coverage ===
PROMPT COVERED means an index begins with the foreign-key column.
PROMPT MISSING means an index should be considered for that FK.

COLUMN FK_TABLE FORMAT A25
COLUMN FK_NAME FORMAT A30
COLUMN FK_COLUMN FORMAT A25
COLUMN INDEX_STATUS FORMAT A15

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
PROMPT === C. Foreign key count ===

SELECT COUNT(*) AS FOREIGN_KEY_COUNT
FROM user_constraints
WHERE constraint_type = 'R';

PROMPT
PROMPT === D. Index tablespace summary ===

SELECT tablespace_name,
       COUNT(*) AS INDEX_COUNT
FROM user_indexes
GROUP BY tablespace_name
ORDER BY tablespace_name;

PROMPT
PROMPT === E. Audit execution time ===

COLUMN RUN_TIME FORMAT A25
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS RUN_TIME
FROM DUAL;

PROMPT
PROMPT === END OF INDEX AUDIT ===
