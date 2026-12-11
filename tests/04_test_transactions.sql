-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 04 - Phase V: TRANSACTIONS - proof that a failure part-way leaves the data unchanged
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK OFF VERIFY OFF LINESIZE 220 PAGESIZE 100 TRIMSPOOL ON
-- Run from the repository root:  @tests/04_test_transactions.sql
SPOOL tests/results/04_test_transactions.log
SHOW USER
SHOW CON_NAME
PROMPT
PROMPT === TEST 04: TRANSACTIONS ===
PROMPT Columns: test id | type | PASS/FAIL | description | expected | actual
PROMPT (an error test expects the Oracle error NUMBER, e.g. -20004)

PROMPT
PROMPT PART A: a failure AFTER some rows were already written must undo them all.
PROMPT A temporary trigger makes every INSERT into QUALITY_ALERT fail (ORA-20999).
PROMPT The procedures write the assessment/score rows FIRST and the alert LAST,
PROMPT so the failure happens part-way through the unit of work.

-- remove a trigger left by an interrupted earlier run (ignore the error if it does not exist)
BEGIN EXECUTE IMMEDIATE 'DROP TRIGGER trg_test_block_alert'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE OR REPLACE TRIGGER trg_test_block_alert
  BEFORE INSERT ON quality_alert
BEGIN
  RAISE_APPLICATION_ERROR(-20999, 'TEST: alert insert blocked on purpose');
END;
/
DECLARE
  v_pass   PLS_INTEGER := 0;
  v_fail   PLS_INTEGER := 0;
  v_actual VARCHAR2(400);

  v_before VARCHAR2(300);
  v_cb     NUMBER;
  v_lot    NUMBER;
  v_aid    NUMBER;
  v_attr   NUMBER;
  v_old    NUMBER; v_tot NUMBER; v_gr VARCHAR2(50); v_al VARCHAR2(1);
  v_t0     NUMBER; v_g0 NUMBER; v_s0 NUMBER;
  v_t1     NUMBER; v_g1 NUMBER; v_s1 NUMBER;

  PROCEDURE report (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2,
                    p_expected VARCHAR2, p_actual VARCHAR2) IS
    v_ok BOOLEAN := (p_expected = p_actual) OR (p_expected IS NULL AND p_actual IS NULL);
  BEGIN
    IF v_ok THEN v_pass := v_pass + 1; ELSE v_fail := v_fail + 1; END IF;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 7) || RPAD(p_type, 9) || RPAD(CASE WHEN v_ok THEN 'PASS' ELSE 'FAIL' END, 6) ||
                         p_desc || ' | expected=[' || p_expected || '] actual=[' || p_actual || ']');
  END report;

  -- temporary lot (rolled back at the end of the script)
  FUNCTION new_lot (p_bags NUMBER, p_weight NUMBER) RETURN NUMBER IS
    v_id NUMBER;
  BEGIN
    INSERT INTO lot (region_id, species_id, number_of_bags, bag_weight_kg)
    VALUES ((SELECT MIN(region_id) FROM region), (SELECT MIN(species_id) FROM species), p_bags, p_weight)
    RETURNING lot_id INTO v_id;
    RETURN v_id;
  END new_lot;

  -- list of p_n scores of p_val; optionally position p_pos is replaced by p_other
  FUNCTION mk (p_val NUMBER, p_n PLS_INTEGER, p_pos PLS_INTEGER DEFAULT NULL,
               p_other NUMBER DEFAULT NULL) RETURN SYS.ODCINUMBERLIST IS
    v SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
  BEGIN
    v.EXTEND(p_n);
    FOR i IN 1 .. p_n LOOP v(i) := p_val; END LOOP;
    IF p_pos IS NOT NULL THEN v(p_pos) := p_other; END IF;
    RETURN v;
  END mk;

  FUNCTION gname (p_points NUMBER) RETURN VARCHAR2 IS
    v_name grade.grade_name%TYPE;
  BEGIN
    SELECT g.grade_name INTO v_name FROM grade g WHERE g.grade_id = fn_get_grade_id(p_points);
    RETURN v_name;
  END gname;

  FUNCTION snap RETURN VARCHAR2 IS      -- row counts + a checksum of the data the procedures touch
    v_a NUMBER; v_s NUMBER; v_q NUMBER; v_c NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_a FROM cupping_assessment;
    SELECT COUNT(*), NVL(SUM(score_value),0) INTO v_s, v_c FROM assessment_score;
    SELECT COUNT(*) INTO v_q FROM quality_alert;
    RETURN v_a || ' assessments, ' || v_s || ' scores (sum ' || v_c || '), ' || v_q || ' alerts';
  END snap;

  FUNCTION cnt (p_sql VARCHAR2) RETURN VARCHAR2 IS
    v_n NUMBER;
  BEGIN
    EXECUTE IMMEDIATE p_sql INTO v_n;
    RETURN TO_CHAR(v_n);
  END cnt;

BEGIN

  DBMS_OUTPUT.PUT_LINE('--- A1: proc_register_assessment fails at the alert step');
  SELECT MIN(cert_body_id) INTO v_cb FROM certification_body;
  v_lot    := new_lot(100, 69);
  v_before := snap;
  DBMS_OUTPUT.PUT_LINE('before call : ' || v_before);
  BEGIN
    proc_register_assessment(v_lot, v_cb, DATE '2026-01-15',
                             NULL, mk(7.9, 10), v_aid, v_tot, v_gr, v_al);
    v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('X-01', 'Invalid', 'the call fails with the blocked-alert error', '-20999', v_actual);
  DBMS_OUTPUT.PUT_LINE('after call  : ' || snap);
  report('X-02', 'Normal', 'assessment, score and alert counts are unchanged', v_before, snap);
  report('X-03', 'Normal', 'the lot has no assessment', '0', cnt('SELECT COUNT(*) FROM cupping_assessment WHERE lot_id = ' || v_lot));

  DBMS_OUTPUT.PUT_LINE('--- A2: proc_correct_score fails at the alert step');
  -- the weakest assessment that is still at or above the threshold, and its strongest attribute
  SELECT assessment_id INTO v_aid FROM (SELECT assessment_id FROM cupping_assessment
         WHERE total_cup_points >= fn_quality_threshold ORDER BY total_cup_points, assessment_id) WHERE ROWNUM = 1;
  SELECT attribute_id INTO v_attr FROM (SELECT attribute_id FROM assessment_score
         WHERE assessment_id = v_aid ORDER BY score_value DESC, attribute_id) WHERE ROWNUM = 1;
  SELECT s.score_value, ca.total_cup_points, ca.grade_id INTO v_s0, v_t0, v_g0
  FROM assessment_score s JOIN cupping_assessment ca ON ca.assessment_id = s.assessment_id
  WHERE s.assessment_id = v_aid AND s.attribute_id = v_attr;
  v_before := snap;
  BEGIN
    proc_correct_score(v_aid, v_attr, 0, v_old, v_tot, v_gr);   -- total falls below 80 -> alert insert -> blocked
    v_actual := 'no error';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('X-04', 'Invalid', 'the correction fails with the blocked-alert error', '-20999', v_actual);
  SELECT s.score_value, ca.total_cup_points, ca.grade_id INTO v_s1, v_t1, v_g1
  FROM assessment_score s JOIN cupping_assessment ca ON ca.assessment_id = s.assessment_id
  WHERE s.assessment_id = v_aid AND s.attribute_id = v_attr;
  report('X-05', 'Normal', 'score, total and grade are exactly as before',
         v_s0 || '|' || v_t0 || '|' || v_g0, v_s1 || '|' || v_t1 || '|' || v_g1);
  report('X-06', 'Normal', 'row counts are unchanged', v_before, snap);

  DBMS_OUTPUT.PUT_LINE('--- passed: ' || v_pass || '   failed: ' || v_fail);
  ROLLBACK;     -- every test leaves the data exactly as it found it
END;
/

DROP TRIGGER trg_test_block_alert;

PROMPT
PROMPT PART B: the caller controls COMMIT, ROLLBACK and SAVEPOINT (procedures never commit).
DECLARE
  v_pass   PLS_INTEGER := 0;
  v_fail   PLS_INTEGER := 0;
  v_actual VARCHAR2(400);

  v_n0     VARCHAR2(300);
  v_lotA   NUMBER;
  v_lotB   NUMBER;
  v_aid    NUMBER; v_tot NUMBER; v_gr VARCHAR2(50); v_al VARCHAR2(1);
  v_cb     NUMBER;
  v_lots0  NUMBER;

  PROCEDURE report (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2,
                    p_expected VARCHAR2, p_actual VARCHAR2) IS
    v_ok BOOLEAN := (p_expected = p_actual) OR (p_expected IS NULL AND p_actual IS NULL);
  BEGIN
    IF v_ok THEN v_pass := v_pass + 1; ELSE v_fail := v_fail + 1; END IF;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 7) || RPAD(p_type, 9) || RPAD(CASE WHEN v_ok THEN 'PASS' ELSE 'FAIL' END, 6) ||
                         p_desc || ' | expected=[' || p_expected || '] actual=[' || p_actual || ']');
  END report;

  -- temporary lot (rolled back at the end of the script)
  FUNCTION new_lot (p_bags NUMBER, p_weight NUMBER) RETURN NUMBER IS
    v_id NUMBER;
  BEGIN
    INSERT INTO lot (region_id, species_id, number_of_bags, bag_weight_kg)
    VALUES ((SELECT MIN(region_id) FROM region), (SELECT MIN(species_id) FROM species), p_bags, p_weight)
    RETURNING lot_id INTO v_id;
    RETURN v_id;
  END new_lot;

  -- list of p_n scores of p_val; optionally position p_pos is replaced by p_other
  FUNCTION mk (p_val NUMBER, p_n PLS_INTEGER, p_pos PLS_INTEGER DEFAULT NULL,
               p_other NUMBER DEFAULT NULL) RETURN SYS.ODCINUMBERLIST IS
    v SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
  BEGIN
    v.EXTEND(p_n);
    FOR i IN 1 .. p_n LOOP v(i) := p_val; END LOOP;
    IF p_pos IS NOT NULL THEN v(p_pos) := p_other; END IF;
    RETURN v;
  END mk;

  FUNCTION gname (p_points NUMBER) RETURN VARCHAR2 IS
    v_name grade.grade_name%TYPE;
  BEGIN
    SELECT g.grade_name INTO v_name FROM grade g WHERE g.grade_id = fn_get_grade_id(p_points);
    RETURN v_name;
  END gname;

  FUNCTION snap RETURN VARCHAR2 IS      -- row counts + a checksum of the data the procedures touch
    v_a NUMBER; v_s NUMBER; v_q NUMBER; v_c NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v_a FROM cupping_assessment;
    SELECT COUNT(*), NVL(SUM(score_value),0) INTO v_s, v_c FROM assessment_score;
    SELECT COUNT(*) INTO v_q FROM quality_alert;
    RETURN v_a || ' assessments, ' || v_s || ' scores (sum ' || v_c || '), ' || v_q || ' alerts';
  END snap;

  FUNCTION cnt (p_sql VARCHAR2) RETURN VARCHAR2 IS
    v_n NUMBER;
  BEGIN
    EXECUTE IMMEDIATE p_sql INTO v_n;
    RETURN TO_CHAR(v_n);
  END cnt;

BEGIN

  SELECT MIN(cert_body_id) INTO v_cb FROM certification_body;
  SELECT COUNT(*) INTO v_lots0 FROM lot;
  v_n0 := snap;
  DBMS_OUTPUT.PUT_LINE('baseline    : ' || v_n0);

  DBMS_OUTPUT.PUT_LINE('--- B1: successful call, then ROLLBACK by the caller');
  v_lotA := new_lot(100, 69);
  proc_register_assessment(v_lotA, v_cb, DATE '2026-01-15', NULL, mk(7.9, 10), v_aid, v_tot, v_gr, v_al);
  DBMS_OUTPUT.PUT_LINE('after call  : ' || snap);
  report('X-07', 'Normal', 'before the rollback the new rows are visible', 'changed', CASE WHEN snap <> v_n0 THEN 'changed' ELSE 'same' END);
  ROLLBACK;
  report('X-08', 'Normal', 'after ROLLBACK the data is back to the baseline', v_n0, snap);

  DBMS_OUTPUT.PUT_LINE('--- B2: successful call, then COMMIT (and clean-up)');
  v_lotA := new_lot(100, 69);
  proc_register_assessment(v_lotA, v_cb, DATE '2026-01-15', NULL, mk(8.5, 10), v_aid, v_tot, v_gr, v_al);
  COMMIT;
  ROLLBACK;                       -- nothing to undo: the COMMIT already made the rows permanent
  report('X-09', 'Normal', 'after COMMIT a later ROLLBACK does not remove the assessment', '1',
         cnt('SELECT COUNT(*) FROM cupping_assessment WHERE assessment_id = ' || v_aid));
  DELETE FROM lot WHERE lot_id = v_lotA;      -- CASCADE removes its assessment, scores and alerts
  COMMIT;
  report('X-10', 'Normal', 'clean-up (delete lot, CASCADE) returns the data to the baseline', v_n0, snap);

  DBMS_OUTPUT.PUT_LINE('--- B3: caller SAVEPOINT, rollback of the second call only');
  v_lotA := new_lot(100, 69);
  proc_register_assessment(v_lotA, v_cb, DATE '2026-01-15', NULL, mk(8.5, 10), v_aid, v_tot, v_gr, v_al);
  SAVEPOINT sp_after_first_assessment;
  v_lotB := new_lot(100, 69);
  proc_register_assessment(v_lotB, v_cb, DATE '2026-01-15', NULL, mk(8.5, 10), v_aid, v_tot, v_gr, v_al);
  ROLLBACK TO SAVEPOINT sp_after_first_assessment;
  report('X-11', 'Normal', 'the first assessment survived the rollback to the savepoint', '1',
         cnt('SELECT COUNT(*) FROM cupping_assessment WHERE lot_id = ' || v_lotA));
  report('X-12', 'Normal', 'the second lot and its assessment are gone', '0',
         cnt('SELECT COUNT(*) FROM lot WHERE lot_id = ' || v_lotB));
  ROLLBACK;
  report('X-13', 'Normal', 'after the final ROLLBACK the data equals the baseline', v_n0, snap);

  DBMS_OUTPUT.PUT_LINE('--- passed: ' || v_pass || '   failed: ' || v_fail);
  ROLLBACK;     -- every test leaves the data exactly as it found it
END;
/
SPOOL OFF
