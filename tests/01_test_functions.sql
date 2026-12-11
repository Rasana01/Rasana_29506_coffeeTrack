-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 01 - Phase V: the five FUNCTIONS (normal, edge and invalid inputs)
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK OFF VERIFY OFF LINESIZE 220 PAGESIZE 100 TRIMSPOOL ON
-- Run from the repository root:  @tests/01_test_functions.sql
SPOOL tests/results/01_test_functions.log
SHOW USER
SHOW CON_NAME
PROMPT
PROMPT === TEST 01: FUNCTIONS ===
PROMPT Columns: test id | type | PASS/FAIL | description | expected | actual
PROMPT (an error test expects the Oracle error NUMBER, e.g. -20004)
DECLARE
  v_pass   PLS_INTEGER := 0;
  v_fail   PLS_INTEGER := 0;
  v_actual VARCHAR2(400);

  v_w1         NUMBER;
  v_lot_nullw  lot.lot_id%TYPE;
  v_empty_aid  NUMBER;
  v_zero_lot   NUMBER;
  v_null_list  SYS.ODCINUMBERLIST;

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

  FUNCTION new_empty_assessment RETURN NUMBER IS
    v_id  NUMBER;
    v_lot NUMBER := new_lot(1, 1);
  BEGIN
    INSERT INTO cupping_assessment (lot_id, cert_body_id, grading_date, expiration_date, total_cup_points)
    VALUES (v_lot, (SELECT MIN(cert_body_id) FROM certification_body), DATE '2026-01-15', DATE '2027-01-14', 0)
    RETURNING assessment_id INTO v_id;
    RETURN v_id;
  END new_empty_assessment;

BEGIN
  SELECT number_of_bags * bag_weight_kg INTO v_w1 FROM lot WHERE lot_id = 1;
  SELECT MIN(lot_id) INTO v_lot_nullw FROM lot WHERE bag_weight_kg IS NULL;
  v_empty_aid := new_empty_assessment;
  v_zero_lot  := new_lot(0, 69);
  DBMS_OUTPUT.PUT_LINE('--- fn_quality_threshold');
  BEGIN v_actual := TO_CHAR(fn_quality_threshold); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-01', 'Normal', 'threshold read from GRADE table', '80', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- fn_get_grade_id (grade name shown)');
  BEGIN v_actual := TO_CHAR(gname(85.5)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-02', 'Normal', 'grade for 85.5 points', 'Excellent', v_actual);
  BEGIN v_actual := TO_CHAR(gname(82)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-03', 'Normal', 'grade for 82 points', 'Very Good', v_actual);
  BEGIN v_actual := TO_CHAR(gname(95)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-04', 'Normal', 'grade for 95 points', 'Outstanding', v_actual);
  BEGIN v_actual := TO_CHAR(gname(70)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-05', 'Normal', 'grade for 70 points', 'Below Specialty', v_actual);
  BEGIN v_actual := TO_CHAR(gname(0)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-06', 'Edge', 'grade for 0 points', 'Below Specialty', v_actual);
  BEGIN v_actual := TO_CHAR(gname(79.99)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-07', 'Edge', 'grade for 79.99 points', 'Below Specialty', v_actual);
  BEGIN v_actual := TO_CHAR(gname(80)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-08', 'Edge', 'grade for 80 points', 'Very Good', v_actual);
  BEGIN v_actual := TO_CHAR(gname(84.99)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-09', 'Edge', 'grade for 84.99 points', 'Very Good', v_actual);
  BEGIN v_actual := TO_CHAR(gname(85)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-10', 'Edge', 'grade for 85 points', 'Excellent', v_actual);
  BEGIN v_actual := TO_CHAR(gname(89.99)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-11', 'Edge', 'grade for 89.99 points', 'Excellent', v_actual);
  BEGIN v_actual := TO_CHAR(gname(90)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-12', 'Edge', 'grade for 90 points', 'Outstanding', v_actual);
  BEGIN v_actual := TO_CHAR(gname(100)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-13', 'Edge', 'grade for 100 points', 'Outstanding', v_actual);
  BEGIN v_actual := TO_CHAR(gname(-0.01)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-14', 'Invalid', 'grade for -0.01 points rejected', '-20011', v_actual);
  BEGIN v_actual := TO_CHAR(gname(100.01)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-15', 'Invalid', 'grade for 100.01 points rejected', '-20011', v_actual);
  BEGIN v_actual := TO_CHAR(gname(NULL)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-16', 'Invalid', 'grade for NULL points rejected', '-20011', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- fn_total_points (the four assessments with the largest differences, README 11.4)');
  BEGIN v_actual := TO_CHAR(fn_total_points(1230)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-17', 'Normal', 'sum of the scores of assessment 1230', '78.83', v_actual);
  BEGIN v_actual := TO_CHAR(fn_total_points(626)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-18', 'Normal', 'sum of the scores of assessment 626', '82.64', v_actual);
  BEGIN v_actual := TO_CHAR(fn_total_points(962)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-19', 'Normal', 'sum of the scores of assessment 962', '81.23', v_actual);
  BEGIN v_actual := TO_CHAR(fn_total_points(1193)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-20', 'Normal', 'sum of the scores of assessment 1193', '79.11', v_actual);
  BEGIN v_actual := TO_CHAR(fn_total_points(v_empty_aid)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-21', 'Edge', 'assessment with no scores returns 0', '0', v_actual);
  BEGIN v_actual := TO_CHAR(fn_total_points(0)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-22', 'Invalid', 'assessment 0 does not exist', '-20004', v_actual);
  BEGIN v_actual := TO_CHAR(fn_total_points(NULL)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-23', 'Invalid', 'assessment NULL', '-20004', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- fn_lot_weight_kg');
  BEGIN v_actual := TO_CHAR(fn_lot_weight_kg(1)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-24', 'Normal', 'weight of lot 1 = bags x bag weight', TO_CHAR(v_w1), v_actual);
  BEGIN v_actual := TO_CHAR(fn_lot_weight_kg(v_lot_nullw)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-25', 'Edge', 'lot with unknown bag weight returns NULL', NULL, v_actual);
  BEGIN v_actual := TO_CHAR(fn_lot_weight_kg(v_zero_lot)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-26', 'Edge', 'lot with 0 bags weighs 0', '0', v_actual);
  BEGIN v_actual := TO_CHAR(fn_lot_weight_kg(0)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-27', 'Invalid', 'lot 0 does not exist', '-20001', v_actual);
  BEGIN v_actual := TO_CHAR(fn_lot_weight_kg(NULL)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-28', 'Invalid', 'lot NULL', '-20001', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- fn_validate_scores');
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,10))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-29', 'Normal', 'ten scores of 8', 'Y', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(0,10))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-30', 'Edge', 'ten scores of 0 (lower boundary)', 'Y', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(10,10))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-31', 'Edge', 'ten scores of 10 (upper boundary)', 'Y', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,10,1,0))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-32', 'Edge', 'mixed 0 and 10 at the ends', 'Y', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,10,10,10))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-33', 'Edge', 'last score exactly 10', 'Y', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,9))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-34', 'Invalid', 'only 9 scores', 'N', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,11))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-35', 'Invalid', '11 scores', 'N', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,0))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-36', 'Invalid', 'empty list', 'N', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,10,3,10.01))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-37', 'Invalid', 'one score 10.01 (above maximum)', 'N', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,10,3,-0.01))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-38', 'Invalid', 'one score -0.01 (below minimum)', 'N', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(mk(8,10,3,NULL))); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-39', 'Invalid', 'one score NULL', 'N', v_actual);
  BEGIN v_actual := TO_CHAR(fn_validate_scores(v_null_list)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-40', 'Invalid', 'NULL list', 'N', v_actual);
  BEGIN
    SELECT fn_validate_scores(SYS.ODCINUMBERLIST(8,8,8,8,8,8,8,8,8,8)) INTO v_actual FROM dual;
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('F-41', 'Normal', 'fn_validate_scores can be called from SQL', 'Y', v_actual);

  DBMS_OUTPUT.PUT_LINE('--- passed: ' || v_pass || '   failed: ' || v_fail);
  ROLLBACK;     -- every test leaves the data exactly as it found it
END;
/
SPOOL OFF
