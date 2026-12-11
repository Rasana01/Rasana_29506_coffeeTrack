-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 06 - Phase V: FUNCTION fn_validate_scores  (VALIDATION)
-- Checks a set of attribute scores BEFORE anything is written:
--   * the set exists and has exactly one score per row of SCORE_ATTRIBUTE (10 today),
--   * no score is NULL,
--   * every score is between the minimum and maximum score (0 and 10).
-- Returns 'Y' (valid) or 'N' (invalid). It returns text, not BOOLEAN, so it can
-- also be called from SQL.
-- Called from: proc_register_assessment.

CREATE OR REPLACE FUNCTION fn_validate_scores (
  p_scores IN SYS.ODCINUMBERLIST
) RETURN VARCHAR2
IS
  v_expected PLS_INTEGER;
BEGIN
  IF p_scores IS NULL THEN
    RETURN 'N';
  END IF;

  SELECT COUNT(*) INTO v_expected FROM score_attribute;   -- never hard-code "10"

  IF p_scores.COUNT <> v_expected THEN
    RETURN 'N';
  END IF;

  FOR i IN 1 .. p_scores.COUNT LOOP
    IF p_scores(i) IS NULL
       OR p_scores(i) < pkg_coffee_quality.gc_min_score
       OR p_scores(i) > pkg_coffee_quality.gc_max_score THEN
      RETURN 'N';
    END IF;
  END LOOP;

  RETURN 'Y';
EXCEPTION
  WHEN VALUE_ERROR THEN
    RETURN 'N';                                           -- a malformed value is simply invalid
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'fn_validate_scores failed: ' || SQLERRM);
END fn_validate_scores;
/
SHOW ERRORS FUNCTION fn_validate_scores
