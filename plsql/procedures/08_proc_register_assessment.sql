-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 08 - Phase V: PROCEDURE proc_register_assessment
-- Business task: a cupper submits the ten attribute scores of a lot. In ONE unit of work
-- the procedure validates the input, inserts the CUPPING_ASSESSMENT row (total = sum of
-- the scores, grade looked up, expiration = grading date + 12 months - 1 day), inserts the
-- ten ASSESSMENT_SCORE rows and opens a quality alert when the total is below the threshold.
--
-- Parameters
--   IN  p_lot_id, p_cert_body_id, p_grading_date, p_cupper_id (may be NULL)
--   IN  p_scores         ten scores, in the order of SCORE_ATTRIBUTE.attribute_id
--   OUT p_assessment_id  id of the new assessment
--   OUT p_total_points   calculated total
--   OUT p_grade_name     grade given
--   OUT p_alert_raised   'Y' when an Open alert exists after the call, else 'N'
--
-- Transaction: SAVEPOINT at the start; any failure rolls back to it, so either everything
-- is written or nothing is. No COMMIT here: the caller commits.
-- Errors: -20001 lot, -20007 certification body, -20009 cupper not found; -20003 lot already
-- assessed; -20002 invalid scores; -20008 missing input / rule broken; -20099 unexpected.

CREATE OR REPLACE PROCEDURE proc_register_assessment (
  p_lot_id         IN  lot.lot_id%TYPE,
  p_cert_body_id   IN  certification_body.cert_body_id%TYPE,
  p_grading_date   IN  cupping_assessment.grading_date%TYPE,
  p_cupper_id      IN  cupping_assessment.cupper_id%TYPE,
  p_scores         IN  SYS.ODCINUMBERLIST,
  p_assessment_id  OUT cupping_assessment.assessment_id%TYPE,
  p_total_points   OUT cupping_assessment.total_cup_points%TYPE,
  p_grade_name     OUT grade.grade_name%TYPE,
  p_alert_raised   OUT VARCHAR2
)
IS
  v_count      PLS_INTEGER;
  v_total      NUMBER := 0;
  v_score      NUMBER;
  v_grade_id   grade.grade_id%TYPE;
  v_expiration cupping_assessment.expiration_date%TYPE;
  v_attr_no    PLS_INTEGER := 0;
  v_code       PLS_INTEGER;
  v_msg        VARCHAR2(4000);
BEGIN
  SAVEPOINT sp_register_assessment;

  p_assessment_id := NULL;
  p_total_points  := NULL;
  p_grade_name    := NULL;
  p_alert_raised  := 'N';

  -- 1. Required input
  IF p_lot_id IS NULL OR p_cert_body_id IS NULL OR p_grading_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20008,
      'Lot, certification body and grading date are required.');
  END IF;

  -- 2. Parents must exist
  SELECT COUNT(*) INTO v_count FROM lot WHERE lot_id = p_lot_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Lot ' || p_lot_id || ' does not exist.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM certification_body WHERE cert_body_id = p_cert_body_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20007,
      'Certification body ' || p_cert_body_id || ' does not exist.');
  END IF;

  IF p_cupper_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_count FROM cupper WHERE cupper_id = p_cupper_id;
    IF v_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20009, 'Cupper ' || p_cupper_id || ' does not exist.');
    END IF;
  END IF;

  -- 3. Duplicate check (Phase I rule: one assessment per lot)
  SELECT COUNT(*) INTO v_count FROM cupping_assessment WHERE lot_id = p_lot_id;
  IF v_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Lot ' || p_lot_id || ' already has an assessment.');
  END IF;

  -- 4. Score validation (validation function)
  IF fn_validate_scores(p_scores) = 'N' THEN
    RAISE_APPLICATION_ERROR(-20002,
      'The scores are invalid: send one score for each of the ' ||
      'cupping attributes, each between ' || pkg_coffee_quality.gc_min_score ||
      ' and ' || pkg_coffee_quality.gc_max_score || '.');
  END IF;

  -- 5. Calculate: round each score as it will be stored, then add
  FOR i IN 1 .. p_scores.COUNT LOOP
    v_total := v_total + ROUND(p_scores(i), 2);
  END LOOP;
  v_total      := ROUND(v_total, 2);
  v_grade_id   := fn_get_grade_id(v_total);
  v_expiration := ADD_MONTHS(p_grading_date, pkg_coffee_quality.gc_validity_months) - 1;

  -- 6. Write the assessment, then its scores
  INSERT INTO cupping_assessment
         (lot_id, cert_body_id, grade_id, cupper_id, grading_date, expiration_date, total_cup_points)
  VALUES (p_lot_id, p_cert_body_id, v_grade_id, p_cupper_id, p_grading_date, v_expiration, v_total)
  RETURNING assessment_id INTO p_assessment_id;

  FOR a IN (SELECT attribute_id FROM score_attribute ORDER BY attribute_id) LOOP
    v_attr_no := v_attr_no + 1;
    v_score   := ROUND(p_scores(v_attr_no), 2);
    INSERT INTO assessment_score (assessment_id, attribute_id, score_value)
    VALUES (p_assessment_id, a.attribute_id, v_score);
  END LOOP;

  -- 7. Alert when below the threshold
  proc_sync_alert(p_assessment_id);

  -- 8. OUT values
  p_total_points := v_total;
  SELECT g.grade_name INTO p_grade_name FROM grade g WHERE g.grade_id = v_grade_id;
  SELECT CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END
  INTO   p_alert_raised
  FROM   quality_alert qa
  WHERE  qa.assessment_id = p_assessment_id
  AND    qa.status = pkg_coffee_quality.gc_status_open;
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;                     -- read first: later statements may change them
    v_msg  := SQLERRM;
    ROLLBACK TO SAVEPOINT sp_register_assessment;
    p_assessment_id := NULL;
    p_total_points  := NULL;
    p_grade_name    := NULL;
    p_alert_raised  := 'N';
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;                               -- a message we wrote: show it as it is
    ELSIF v_code = -2290 THEN
      RAISE_APPLICATION_ERROR(-20008,
        'A value breaks a business rule (check constraint): ' || v_msg);
    ELSIF v_code = -2291 THEN
      RAISE_APPLICATION_ERROR(-20008,
        'A related record does not exist (foreign key): ' || v_msg);
    ELSIF v_code = -1 THEN
      RAISE_APPLICATION_ERROR(-20003, 'This assessment already exists: ' || v_msg);
    ELSIF v_code = -6502 THEN
      RAISE_APPLICATION_ERROR(-20008, 'A value is too large or of the wrong type: ' || v_msg);
    ELSE
      RAISE_APPLICATION_ERROR(-20099, 'proc_register_assessment failed: ' || v_msg);
    END IF;
END proc_register_assessment;
/
SHOW ERRORS PROCEDURE proc_register_assessment
