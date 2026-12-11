-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 09 - Phase V: PROCEDURE proc_correct_score
-- Business task: a cupper corrects one attribute score of an existing assessment. In ONE
-- unit of work the procedure updates the score, recalculates the total, re-grades the
-- assessment and opens or closes the quality alert as the new total requires.
--
-- Parameters
--   IN  p_assessment_id, p_attribute_id, p_new_score
--   OUT p_old_score   the value that was replaced
--   OUT p_new_total   recalculated total points
--   OUT p_new_grade   grade name after the correction
--
-- Transaction: SAVEPOINT + ROLLBACK TO SAVEPOINT on any error; no COMMIT.
-- Errors: -20004 assessment, -20002 score NULL or outside the range, -20008 attribute
-- not scored for this assessment, -20099 unexpected.

CREATE OR REPLACE PROCEDURE proc_correct_score (
  p_assessment_id IN  cupping_assessment.assessment_id%TYPE,
  p_attribute_id  IN  assessment_score.attribute_id%TYPE,
  p_new_score     IN  assessment_score.score_value%TYPE,
  p_old_score     OUT assessment_score.score_value%TYPE,
  p_new_total     OUT cupping_assessment.total_cup_points%TYPE,
  p_new_grade     OUT grade.grade_name%TYPE
)
IS
  v_count    PLS_INTEGER;
  v_grade_id grade.grade_id%TYPE;
  v_code     PLS_INTEGER;
  v_msg      VARCHAR2(4000);
BEGIN
  SAVEPOINT sp_correct_score;

  p_old_score := NULL;
  p_new_total := NULL;
  p_new_grade := NULL;

  IF p_new_score IS NULL
     OR p_new_score < pkg_coffee_quality.gc_min_score
     OR p_new_score > pkg_coffee_quality.gc_max_score THEN
    RAISE_APPLICATION_ERROR(-20002,
      'A score must be between ' || pkg_coffee_quality.gc_min_score || ' and ' ||
      pkg_coffee_quality.gc_max_score || '. Received: ' || NVL(TO_CHAR(p_new_score), 'NULL'));
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM   cupping_assessment WHERE assessment_id = p_assessment_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20004,
      'Assessment ' || NVL(TO_CHAR(p_assessment_id), 'NULL') || ' does not exist.');
  END IF;

  -- lock the score row so nobody else changes it while we recalculate
  BEGIN
    SELECT s.score_value
    INTO   p_old_score
    FROM   assessment_score s
    WHERE  s.assessment_id = p_assessment_id
    AND    s.attribute_id  = p_attribute_id
    FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20008,
        'Assessment ' || p_assessment_id || ' has no score for attribute ' ||
        NVL(TO_CHAR(p_attribute_id), 'NULL') || '.');
  END;

  UPDATE assessment_score s
  SET    s.score_value = ROUND(p_new_score, 2)
  WHERE  s.assessment_id = p_assessment_id
  AND    s.attribute_id  = p_attribute_id;

  p_new_total := fn_total_points(p_assessment_id);
  v_grade_id  := fn_get_grade_id(p_new_total);

  UPDATE cupping_assessment ca
  SET    ca.total_cup_points = p_new_total,
         ca.grade_id         = v_grade_id
  WHERE  ca.assessment_id    = p_assessment_id;

  proc_sync_alert(p_assessment_id);

  SELECT g.grade_name INTO p_new_grade FROM grade g WHERE g.grade_id = v_grade_id;
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    ROLLBACK TO SAVEPOINT sp_correct_score;
    p_old_score := NULL;
    p_new_total := NULL;
    p_new_grade := NULL;
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSIF v_code = -2290 THEN
      RAISE_APPLICATION_ERROR(-20008,
        'The correction breaks a business rule (check constraint): ' || v_msg);
    ELSIF v_code = -6502 THEN
      RAISE_APPLICATION_ERROR(-20008, 'A value is too large or of the wrong type: ' || v_msg);
    ELSE
      RAISE_APPLICATION_ERROR(-20099, 'proc_correct_score failed: ' || v_msg);
    END IF;
END proc_correct_score;
/
SHOW ERRORS PROCEDURE proc_correct_score
