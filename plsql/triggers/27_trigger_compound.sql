-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 27 - Phase VI Task 3: ONE COMPOUND trigger on CUPPING_ASSESSMENT
-- Four timing points in one trigger sharing the same variables:
--   BEFORE STATEMENT : apply the rule (deny + log DENIED, or let it through)
--   AFTER EACH ROW   : only count rows and remember up to 20 ids (no queries on the table,
--                      so no mutating-table error)
--   AFTER STATEMENT  : write ONE audit row "ALLOWED" with the real number of rows
-- WHY COMPOUND (report question 2): with simple triggers the row-level part cannot hand
-- information to the statement-level part except through a package variable that must be
-- reset by hand, and writing to or reading the same table inside a row trigger causes
-- ORA-04091 (mutating table). Logging in a row trigger would write one audit row per row
-- (1,000 rows = 1,000 audit rows). The compound trigger keeps the state in one place,
-- resets it automatically for every statement and logs once with the true row count.
-- Limitation: if the statement fails AFTER the BEFORE STATEMENT section, no ALLOWED row is
-- written (the statement did not complete); the DENIED path is always logged.

CREATE OR REPLACE TRIGGER trg_cupping_assessment_rule
  FOR INSERT OR UPDATE OR DELETE ON cupping_assessment
  COMPOUND TRIGGER

  TYPE t_ids IS TABLE OF VARCHAR2(40) INDEX BY PLS_INTEGER;
  g_ids   t_ids;
  g_rows  PLS_INTEGER := 0;
  g_op    VARCHAR2(10);

  BEFORE STATEMENT IS
  BEGIN
    g_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    g_rows := 0;
    g_ids.DELETE;
    pkg_security.enforce('CUPPING_ASSESSMENT', g_op, p_log_allowed => FALSE);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_rows := g_rows + 1;
    IF g_rows <= 20 THEN
      g_ids(g_rows) := TO_CHAR(NVL(:NEW.assessment_id, :OLD.assessment_id));
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    v_list VARCHAR2(400);
  BEGIN
    FOR i IN 1 .. g_ids.COUNT LOOP
      v_list := v_list || CASE WHEN i > 1 THEN ',' END || g_ids(i);
      EXIT WHEN LENGTH(v_list) > 300;
    END LOOP;
    pkg_security.log_attempt(
      'CUPPING_ASSESSMENT', g_op, 'ALLOWED', pkg_security.allowed_reason, g_rows,
      'ALLOWED: ' || g_op || ' on CUPPING_ASSESSMENT, ' || g_rows || ' row(s)'
      || CASE WHEN g_rows > 0 THEN ', ids: ' || v_list || CASE WHEN g_rows > 20 THEN ',...' END END);
  END AFTER STATEMENT;

END trg_cupping_assessment_rule;
/
SHOW ERRORS TRIGGER trg_cupping_assessment_rule
