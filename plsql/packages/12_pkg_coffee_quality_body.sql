-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 12 - Phase V: PACKAGE BODY  pkg_coffee_quality
-- Run LAST (after scripts 01-11): the body calls fn_quality_threshold.
-- Private subprograms (not in the spec, so no other user can call them):
--   log_msg         - prints one DBMS_OUTPUT line (no timestamp)
--   status_is_valid - checks a status against the three allowed values

CREATE OR REPLACE PACKAGE BODY pkg_coffee_quality AS

  ---------------------------------------------------------------
  -- PRIVATE
  ---------------------------------------------------------------
  PROCEDURE log_msg (p_text IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(p_text);
  END log_msg;

  FUNCTION status_is_valid (p_status IN quality_alert.status%TYPE) RETURN BOOLEAN IS
  BEGIN
    RETURN p_status IN (gc_status_open, gc_status_reviewed, gc_status_closed);
  END status_is_valid;

  ---------------------------------------------------------------
  -- PUBLIC: bulk job with explicit cursor, BULK COLLECT and FORALL
  ---------------------------------------------------------------
  PROCEDURE refresh_quality_alerts (
    p_alerts_created OUT PLS_INTEGER
  )
  IS
    v_threshold grade.min_total_points%TYPE;
    v_failed    PLS_INTEGER;
    v_code      PLS_INTEGER;
    v_msg       VARCHAR2(4000);
    v_note      quality_alert.review_note%TYPE :=
      'Auto-flagged by refresh_quality_alerts: below the quality threshold';

    e_bulk_errors EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_bulk_errors, -24381);          -- ORA-24381 from SAVE EXCEPTIONS

    -- assessments below the threshold that have NO alert of any status
    -- (a manager who closed an alert on purpose is not nagged again)
    CURSOR cur_unflagged (p_threshold IN grade.min_total_points%TYPE) IS
      SELECT ca.assessment_id
      FROM   cupping_assessment ca
      WHERE  ca.total_cup_points < p_threshold
      AND    NOT EXISTS (SELECT 1
                         FROM   quality_alert qa
                         WHERE  qa.assessment_id = ca.assessment_id)
      ORDER  BY ca.assessment_id;

    TYPE t_unflagged IS TABLE OF cur_unflagged%ROWTYPE;
    v_rows t_unflagged;
  BEGIN
    SAVEPOINT sp_refresh_alerts;
    p_alerts_created := 0;
    v_threshold      := fn_quality_threshold;

    OPEN cur_unflagged(v_threshold);
    LOOP
      FETCH cur_unflagged BULK COLLECT INTO v_rows LIMIT gc_batch_size;
      EXIT WHEN v_rows.COUNT = 0;

      BEGIN
        FORALL i IN 1 .. v_rows.COUNT SAVE EXCEPTIONS
          INSERT INTO quality_alert (assessment_id, alert_date, status, review_note)
          VALUES (v_rows(i).assessment_id, SYSDATE, gc_status_open, v_note);

        p_alerts_created := p_alerts_created + v_rows.COUNT;
      EXCEPTION
        WHEN e_bulk_errors THEN
          v_failed := SQL%BULK_EXCEPTIONS.COUNT;
          p_alerts_created := p_alerts_created + (v_rows.COUNT - v_failed);
          FOR j IN 1 .. v_failed LOOP
            log_msg('Skipped assessment ' ||
                    v_rows(SQL%BULK_EXCEPTIONS(j).ERROR_INDEX).assessment_id ||
                    ': ' || SQLERRM(-SQL%BULK_EXCEPTIONS(j).ERROR_CODE));
          END LOOP;
      END;
    END LOOP;
    CLOSE cur_unflagged;

    log_msg('refresh_quality_alerts: ' || p_alerts_created || ' alert(s) created.');
  EXCEPTION
    WHEN OTHERS THEN
      v_code := SQLCODE;
      v_msg  := SQLERRM;
      IF cur_unflagged%ISOPEN THEN
        CLOSE cur_unflagged;
      END IF;
      ROLLBACK TO SAVEPOINT sp_refresh_alerts;
      p_alerts_created := 0;
      IF v_code BETWEEN -20999 AND -20000 THEN
        RAISE;
      ELSE
        RAISE_APPLICATION_ERROR(-20099, 'refresh_quality_alerts failed: ' || v_msg);
      END IF;
  END refresh_quality_alerts;

  ---------------------------------------------------------------
  -- PUBLIC: count alerts
  ---------------------------------------------------------------
  FUNCTION count_alerts (
    p_status IN quality_alert.status%TYPE DEFAULT NULL
  ) RETURN PLS_INTEGER
  IS
    v_count PLS_INTEGER;
  BEGIN
    IF p_status IS NOT NULL AND NOT status_is_valid(p_status) THEN
      RAISE_APPLICATION_ERROR(-20005,
        'Status must be Open, Reviewed or Closed. Received: ' || p_status);
    END IF;

    SELECT COUNT(*)
    INTO   v_count
    FROM   quality_alert qa
    WHERE  p_status IS NULL OR qa.status = p_status;

    RETURN v_count;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'count_alerts failed: ' || SQLERRM);
  END count_alerts;

  ---------------------------------------------------------------
  -- PUBLIC: country report with a RANK() window function
  ---------------------------------------------------------------
  PROCEDURE report_country_quality (
    p_country_name IN country.country_name%TYPE
  )
  IS
    v_found PLS_INTEGER;

    CURSOR cur_top_lots (p_country IN country.country_name%TYPE,
                         p_top_n   IN PLS_INTEGER) IS
      SELECT t.lot_id, t.lot_number, t.region_name, t.total_cup_points, t.rnk
      FROM  (SELECT l.lot_id,
                    NVL(l.lot_number, 'n/a') AS lot_number,
                    r.region_name,
                    ca.total_cup_points,
                    RANK() OVER (ORDER BY ca.total_cup_points DESC) AS rnk
             FROM   lot l
             JOIN   region r             ON r.region_id  = l.region_id
             JOIN   country c            ON c.country_id = r.country_id
             JOIN   cupping_assessment ca ON ca.lot_id   = l.lot_id
             WHERE  UPPER(c.country_name) = UPPER(p_country)) t
      WHERE  t.rnk <= p_top_n
      ORDER  BY t.rnk, t.lot_id;
  BEGIN
    SELECT COUNT(*) INTO v_found
    FROM   country c
    WHERE  UPPER(c.country_name) = UPPER(p_country_name);

    IF v_found = 0 THEN
      RAISE_APPLICATION_ERROR(-20008,
        'Country "' || NVL(p_country_name, 'NULL') || '" does not exist.');
    END IF;

    log_msg('Top ' || gc_report_top_n || ' lots in ' || p_country_name);
    FOR r IN cur_top_lots(p_country_name, gc_report_top_n) LOOP
      log_msg('#' || r.rnk || '  lot ' || r.lot_id || '  ' || RPAD(r.lot_number, 14) ||
              RPAD(r.region_name, 28) || r.total_cup_points || ' pts');
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099, 'report_country_quality failed: ' || SQLERRM);
  END report_country_quality;

END pkg_coffee_quality;
/
SHOW ERRORS PACKAGE BODY pkg_coffee_quality
