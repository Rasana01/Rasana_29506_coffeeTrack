-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 13 - Phase V: PROOF THAT EVERY OBJECT COMPILED WITHOUT ERRORS
-- Run after scripts 01-12. Expected: every row VALID, "No compilation errors" printed,
-- invalid count = 0. Take a screenshot of the output (it also shows the PDB name).

SET LINESIZE 160 PAGESIZE 100 SERVEROUTPUT ON
COLUMN object_name FORMAT A30
COLUMN object_type FORMAT A14
COLUMN status      FORMAT A8
SHOW USER
SHOW CON_NAME

PROMPT === 1. Status of every Phase V object ===
SELECT object_name, object_type, status, TO_CHAR(last_ddl_time, 'YYYY-MM-DD HH24:MI:SS') AS compiled_at
FROM   user_objects
WHERE  object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
AND    (object_name LIKE 'PROC\_%' ESCAPE '\' OR object_name LIKE 'FN\_%' ESCAPE '\'
        OR object_name = 'PKG_COFFEE_QUALITY')
ORDER  BY object_type, object_name;

PROMPT === 2. Compilation errors (should return no rows) ===
SELECT name, type, line, position, text
FROM   user_errors
WHERE  name LIKE 'PROC\_%' ESCAPE '\' OR name LIKE 'FN\_%' ESCAPE '\' OR name = 'PKG_COFFEE_QUALITY'
ORDER  BY name, type, sequence;

PROMPT === 3. Summary ===
DECLARE
  v_total   PLS_INTEGER;
  v_invalid PLS_INTEGER;
  v_errors  PLS_INTEGER;
BEGIN
  SELECT COUNT(*), COUNT(CASE WHEN status <> 'VALID' THEN 1 END)
  INTO   v_total, v_invalid
  FROM   user_objects
  WHERE  object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE', 'PACKAGE BODY')
  AND    (object_name LIKE 'PROC\_%' ESCAPE '\' OR object_name LIKE 'FN\_%' ESCAPE '\'
          OR object_name = 'PKG_COFFEE_QUALITY');
  SELECT COUNT(*) INTO v_errors
  FROM   user_errors
  WHERE  name LIKE 'PROC\_%' ESCAPE '\' OR name LIKE 'FN\_%' ESCAPE '\' OR name = 'PKG_COFFEE_QUALITY';

  DBMS_OUTPUT.PUT_LINE('Objects checked      : ' || v_total || ' (expected 12: 5 functions, 5 procedures, package spec, package body)');
  DBMS_OUTPUT.PUT_LINE('Objects not VALID    : ' || v_invalid);
  DBMS_OUTPUT.PUT_LINE('Compilation errors   : ' || v_errors);
  IF v_total <> 12 THEN
    DBMS_OUTPUT.PUT_LINE('RESULT: PROBLEM - only ' || v_total || ' of 12 objects exist. Run @plsql/00_run_all.sql first.');
  ELSIF v_invalid = 0 AND v_errors = 0 THEN
    DBMS_OUTPUT.PUT_LINE('RESULT: No compilation errors - all objects are VALID.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('RESULT: PROBLEM - see the lists above.');
  END IF;
END;
/
