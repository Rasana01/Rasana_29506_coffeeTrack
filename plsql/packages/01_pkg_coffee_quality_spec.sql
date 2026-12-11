-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 01 - Phase V: PACKAGE SPECIFICATION  pkg_coffee_quality
-- Run as RASANA_ADMIN in the PDB wed_29506_rasana_coffee_db.
-- Run FIRST: the standalone functions and procedures use the constants and
-- exceptions declared here, so this spec must exist before they are compiled.
-- The package BODY (script 12) is compiled last because it calls them.
--
-- What is public (this spec) and what is hidden (the body only):
--   PUBLIC : constants, user-defined exceptions, refresh_quality_alerts,
--            count_alerts, report_country_quality
--   PRIVATE: log_msg and status_is_valid (declared only in the body)
--
-- Error-code map (RAISE_APPLICATION_ERROR, range -20000 .. -20999):
--   -20001 lot not found              -20002 invalid score set
--   -20003 lot already assessed       -20004 assessment not found
--   -20005 invalid alert status       -20006 not enough bags
--   -20007 certification body missing -20008 missing / invalid input
--   -20009 cupper not found           -20010 quality threshold not configured
--   -20011 points out of range        -20012 no grade band for the points
--   -20013 alert not found            -20099 unexpected error (wrapped)

CREATE OR REPLACE PACKAGE pkg_coffee_quality AS

  ---------------------------------------------------------------
  -- Constants: values that may change are written once, here.
  ---------------------------------------------------------------
  gc_status_open      CONSTANT quality_alert.status%TYPE := 'Open';
  gc_status_reviewed  CONSTANT quality_alert.status%TYPE := 'Reviewed';
  gc_status_closed    CONSTANT quality_alert.status%TYPE := 'Closed';

  gc_min_score        CONSTANT NUMBER       := 0;    -- lowest attribute score  (ck_score_value)
  gc_max_score        CONSTANT NUMBER       := 10;   -- highest attribute score (ck_score_value)
  gc_min_total_points CONSTANT NUMBER       := 0;    -- lowest total            (ck_assessment_total)
  gc_max_total_points CONSTANT NUMBER       := 100;  -- highest total           (ck_assessment_total)
  gc_validity_months  CONSTANT PLS_INTEGER  := 12;   -- a grading is valid 12 months (matches the data)
  gc_batch_size       CONSTANT PLS_INTEGER  := 500;  -- rows per BULK COLLECT fetch
  gc_report_top_n     CONSTANT PLS_INTEGER  := 5;    -- lots shown by report_country_quality

  ---------------------------------------------------------------
  -- User-defined exceptions (mapped to the error codes above)
  ---------------------------------------------------------------
  e_lot_not_found           EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_lot_not_found,           -20001);
  e_invalid_scores          EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_scores,          -20002);
  e_duplicate_assessment    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_duplicate_assessment,    -20003);
  e_assessment_not_found    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_assessment_not_found,    -20004);
  e_invalid_status_change   EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_status_change,   -20005);
  e_insufficient_bags       EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_insufficient_bags,       -20006);
  e_cert_body_not_found     EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cert_body_not_found,     -20007);
  e_invalid_input           EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_invalid_input,           -20008);
  e_cupper_not_found        EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_cupper_not_found,        -20009);
  e_threshold_missing       EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_threshold_missing,       -20010);
  e_points_out_of_range     EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_points_out_of_range,     -20011);
  e_no_grade_band           EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_no_grade_band,           -20012);
  e_alert_not_found         EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_alert_not_found,         -20013);

  -- Oracle errors we translate into friendly messages
  e_check_violated          EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_check_violated,          -2290);  -- ORA-02290 check constraint
  e_parent_missing          EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_parent_missing,          -2291);  -- ORA-02291 parent key not found
  e_child_exists            EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_child_exists,            -2292);  -- ORA-02292 child record found

  ---------------------------------------------------------------
  -- Public subprograms
  ---------------------------------------------------------------
  -- Bulk job: opens an alert for every below-threshold assessment that has none.
  -- Uses an explicit cursor, BULK COLLECT ... LIMIT and FORALL ... SAVE EXCEPTIONS.
  -- Does NOT commit: the caller decides (see plsql/README.md, question 5).
  PROCEDURE refresh_quality_alerts (
    p_alerts_created OUT PLS_INTEGER
  );

  -- Number of alerts, all of them (NULL) or only one status.
  FUNCTION count_alerts (
    p_status IN quality_alert.status%TYPE DEFAULT NULL
  ) RETURN PLS_INTEGER;

  -- Prints the best lots of a country (RANK window function) with DBMS_OUTPUT.
  PROCEDURE report_country_quality (
    p_country_name IN country.country_name%TYPE
  );

END pkg_coffee_quality;
/
SHOW ERRORS PACKAGE pkg_coffee_quality
