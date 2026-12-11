-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 04 - Phase V: FUNCTION fn_total_points  (CALCULATION)
-- Adds up the attribute scores of one assessment, rounded to 2 decimals.
-- An assessment that exists but has no scores returns 0.
-- Called from: proc_correct_score, analytics checks, tests.
-- Errors: -20004 assessment not found (also when the id is NULL).

CREATE OR REPLACE FUNCTION fn_total_points (
  p_assessment_id IN cupping_assessment.assessment_id%TYPE
) RETURN cupping_assessment.total_cup_points%TYPE
IS
  v_exists PLS_INTEGER;
  v_total  NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_exists
  FROM   cupping_assessment ca
  WHERE  ca.assessment_id = p_assessment_id;

  IF v_exists = 0 THEN
    RAISE_APPLICATION_ERROR(-20004,
      'Assessment ' || NVL(TO_CHAR(p_assessment_id), 'NULL') || ' does not exist.');
  END IF;

  SELECT NVL(SUM(s.score_value), 0)
  INTO   v_total
  FROM   assessment_score s
  WHERE  s.assessment_id = p_assessment_id;

  RETURN ROUND(v_total, 2);
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_total_points failed: ' || SQLERRM);
END fn_total_points;
/
SHOW ERRORS FUNCTION fn_total_points
