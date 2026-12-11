-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 10 - Phase V: PROCEDURE proc_review_alert
-- Business task: the Quality Manager moves a quality alert forward and writes a note.
-- Allowed moves: Open -> Reviewed, Open -> Closed, Reviewed -> Closed. Nothing moves
-- backwards and a status cannot be repeated. Closing needs a note.
--
-- Parameters
--   IN     p_alert_id, p_new_status
--   IN OUT p_note   IN : the manager's new comment
--                   OUT: the full note now stored (old notes + dated new comment).
--                        When it would not fit the column, the OLDEST text is cut so
--                        the newest comment is always kept. The column length is read
--                        from the data dictionary, so it survives a column resize.
--
-- Transaction: SAVEPOINT + ROLLBACK TO SAVEPOINT on error; no COMMIT.
-- Errors: -20013 alert not found, -20005 invalid status or status move,
-- -20008 note required to close, -20099 unexpected.

CREATE OR REPLACE PROCEDURE proc_review_alert (
  p_alert_id   IN     quality_alert.alert_id%TYPE,
  p_new_status IN     quality_alert.status%TYPE,
  p_note       IN OUT quality_alert.review_note%TYPE
)
IS
  v_old_status quality_alert.status%TYPE;
  v_old_note   quality_alert.review_note%TYPE;
  v_max_len    PLS_INTEGER;
  v_full       VARCHAR2(4000);
  v_allowed    BOOLEAN := FALSE;
  v_code       PLS_INTEGER;
  v_msg        VARCHAR2(4000);
  v_in_note    quality_alert.review_note%TYPE := p_note;   -- to restore on failure
BEGIN
  SAVEPOINT sp_review_alert;

  IF p_new_status IS NULL OR p_new_status NOT IN
     (pkg_coffee_quality.gc_status_open, pkg_coffee_quality.gc_status_reviewed,
      pkg_coffee_quality.gc_status_closed) THEN
    RAISE_APPLICATION_ERROR(-20005,
      'Status must be Open, Reviewed or Closed. Received: ' || NVL(p_new_status, 'NULL'));
  END IF;

  BEGIN
    SELECT qa.status, qa.review_note
    INTO   v_old_status, v_old_note
    FROM   quality_alert qa
    WHERE  qa.alert_id = p_alert_id
    FOR UPDATE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20013,
        'Alert ' || NVL(TO_CHAR(p_alert_id), 'NULL') || ' does not exist.');
  END;

  IF v_old_status = pkg_coffee_quality.gc_status_open
     AND p_new_status IN (pkg_coffee_quality.gc_status_reviewed, pkg_coffee_quality.gc_status_closed) THEN
    v_allowed := TRUE;
  ELSIF v_old_status = pkg_coffee_quality.gc_status_reviewed
     AND p_new_status = pkg_coffee_quality.gc_status_closed THEN
    v_allowed := TRUE;
  END IF;

  IF NOT v_allowed THEN
    RAISE_APPLICATION_ERROR(-20005,
      'An alert cannot move from ' || v_old_status || ' to ' || p_new_status || '.');
  END IF;

  IF p_new_status = pkg_coffee_quality.gc_status_closed AND TRIM(p_note) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20008, 'A note is required to close an alert.');
  END IF;

  -- build the new note and keep it inside the column length
  SELECT c.char_length
  INTO   v_max_len
  FROM   user_tab_columns c
  WHERE  c.table_name  = 'QUALITY_ALERT'
  AND    c.column_name = 'REVIEW_NOTE';

  v_full := CASE WHEN v_old_note IS NULL THEN '' ELSE v_old_note || ' | ' END ||
            TO_CHAR(SYSDATE, 'YYYY-MM-DD') || ' ' || p_new_status || ': ' || TRIM(p_note);

  IF LENGTH(v_full) > v_max_len THEN
    v_full := SUBSTR(v_full, -v_max_len);   -- negative start = keep the END (newest text)
  END IF;

  UPDATE quality_alert qa
  SET    qa.status      = p_new_status,
         qa.review_note = v_full
  WHERE  qa.alert_id    = p_alert_id;

  p_note := v_full;
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    ROLLBACK TO SAVEPOINT sp_review_alert;
    p_note := v_in_note;
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSIF v_code = -2290 THEN
      RAISE_APPLICATION_ERROR(-20005, 'The status is not allowed (check constraint): ' || v_msg);
    ELSIF v_code = -6502 THEN
      RAISE_APPLICATION_ERROR(-20008, 'The note is too long or malformed: ' || v_msg);
    ELSE
      RAISE_APPLICATION_ERROR(-20099, 'proc_review_alert failed: ' || v_msg);
    END IF;
END proc_review_alert;
/
SHOW ERRORS PROCEDURE proc_review_alert
