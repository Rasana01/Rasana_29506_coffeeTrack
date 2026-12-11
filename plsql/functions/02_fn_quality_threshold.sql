-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 02 - Phase V: FUNCTION fn_quality_threshold  (LOOKUP)
-- Returns the quality threshold (80 points today) read from the GRADE table:
-- it is the lowest grade band that starts above zero. Nothing is hard-coded, so
-- if the Quality Manager adds or moves a band, the whole system follows.
-- Called from: proc_sync_alert, pkg_coffee_quality.refresh_quality_alerts.
-- Errors: -20010 when the GRADE table has no band above zero.

CREATE OR REPLACE FUNCTION fn_quality_threshold
  RETURN grade.min_total_points%TYPE
IS
  v_threshold grade.min_total_points%TYPE;
BEGIN
  SELECT MIN(g.min_total_points)
  INTO   v_threshold
  FROM   grade g
  WHERE  g.min_total_points > pkg_coffee_quality.gc_min_total_points;

  IF v_threshold IS NULL THEN              -- MIN() on no rows returns NULL, not NO_DATA_FOUND
    RAISE_APPLICATION_ERROR(-20010,
      'The quality threshold is not configured: the GRADE table has no band above 0 points.');
  END IF;

  RETURN v_threshold;
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;                               -- our own message: pass it on unchanged
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_quality_threshold failed: ' || SQLERRM);
END fn_quality_threshold;
/
SHOW ERRORS FUNCTION fn_quality_threshold
