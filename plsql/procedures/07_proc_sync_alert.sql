-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 07 - Phase V: PROCEDURE proc_sync_alert
-- Keeps QUALITY_ALERT consistent with the total points of one assessment:
--   total below the threshold and no Open/Reviewed alert -> insert an Open alert
--   total at/above the threshold and an Open/Reviewed alert -> close it automatically
-- Parameters: p_assessment_id IN.
-- Called from: proc_register_assessment, proc_correct_score.
-- It does not COMMIT and has no savepoint of its own: it is always part of the
-- caller's unit of work, and the caller rolls back if this fails.
-- Errors: -20004 assessment not found.

CREATE OR REPLACE PROCEDURE proc_sync_alert (
  p_assessment_id IN cupping_assessment.assessment_id%TYPE
)
IS
  v_total     cupping_assessment.total_cup_points%TYPE;
  v_threshold grade.min_total_points%TYPE;
  v_active    PLS_INTEGER;
  v_note_open quality_alert.review_note%TYPE :=
    'Below the quality threshold; referred to the Quality Manager';
  v_note_auto quality_alert.review_note%TYPE :=
    'Auto-closed: the corrected score now meets the quality threshold';
BEGIN
  v_threshold := fn_quality_threshold;

  SELECT ca.total_cup_points
  INTO   v_total
  FROM   cupping_assessment ca
  WHERE  ca.assessment_id = p_assessment_id;

  SELECT COUNT(*)
  INTO   v_active
  FROM   quality_alert qa
  WHERE  qa.assessment_id = p_assessment_id
  AND    qa.status IN (pkg_coffee_quality.gc_status_open, pkg_coffee_quality.gc_status_reviewed);

  IF v_total < v_threshold AND v_active = 0 THEN
    INSERT INTO quality_alert (assessment_id, alert_date, status, review_note)
    VALUES (p_assessment_id, SYSDATE, pkg_coffee_quality.gc_status_open, v_note_open);
  ELSIF v_total >= v_threshold AND v_active > 0 THEN
    UPDATE quality_alert qa
    SET    qa.status      = pkg_coffee_quality.gc_status_closed,
           qa.review_note = v_note_auto
    WHERE  qa.assessment_id = p_assessment_id
    AND    qa.status IN (pkg_coffee_quality.gc_status_open, pkg_coffee_quality.gc_status_reviewed);
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004,
      'Assessment ' || NVL(TO_CHAR(p_assessment_id), 'NULL') || ' does not exist.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'proc_sync_alert failed: ' || SQLERRM);
END proc_sync_alert;
/
SHOW ERRORS PROCEDURE proc_sync_alert
