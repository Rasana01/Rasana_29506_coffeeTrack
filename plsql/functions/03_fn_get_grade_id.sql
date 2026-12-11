-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 03 - Phase V: FUNCTION fn_get_grade_id  (LOOKUP + validation of the input)
-- Finds the grade band for a number of total cup points: the band with the highest
-- minimum that is not above the points (79.99 -> Below Specialty, 80 -> Very Good ...).
-- Called from: proc_register_assessment, proc_correct_score.
-- Errors: -20011 points NULL or outside 0..100, -20012 no band covers the points.

CREATE OR REPLACE FUNCTION fn_get_grade_id (
  p_points IN cupping_assessment.total_cup_points%TYPE
) RETURN grade.grade_id%TYPE
IS
  v_grade_id grade.grade_id%TYPE;
BEGIN
  IF p_points IS NULL
     OR p_points < pkg_coffee_quality.gc_min_total_points
     OR p_points > pkg_coffee_quality.gc_max_total_points THEN
    RAISE_APPLICATION_ERROR(-20011,
      'Total points must be between ' || pkg_coffee_quality.gc_min_total_points ||
      ' and ' || pkg_coffee_quality.gc_max_total_points ||
      '. Received: ' || NVL(TO_CHAR(p_points), 'NULL'));
  END IF;

  SELECT g.grade_id
  INTO   v_grade_id
  FROM   grade g
  WHERE  g.min_total_points = (SELECT MAX(g2.min_total_points)
                               FROM   grade g2
                               WHERE  g2.min_total_points <= p_points);
  RETURN v_grade_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20012,
      'No grade band covers ' || p_points || ' points. Check the GRADE table.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20012,
      'Two grade bands share the same minimum points. Check the GRADE table.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_get_grade_id failed: ' || SQLERRM);
END fn_get_grade_id;
/
SHOW ERRORS FUNCTION fn_get_grade_id
