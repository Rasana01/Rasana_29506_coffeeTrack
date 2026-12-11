-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 03 - Phase V: PACKAGE pkg_coffee_quality (cursor/bulk job, public and private subprograms)
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK OFF VERIFY OFF LINESIZE 220 PAGESIZE 100 TRIMSPOOL ON
-- Run from the repository root:  @tests/03_test_package.sql
SPOOL tests/results/03_test_package.log
SHOW USER
SHOW CON_NAME
PROMPT
PROMPT === TEST 03: PACKAGE ===
PROMPT Columns: test id | type | PASS/FAIL | description | expected | actual
PROMPT (an error test expects the Oracle error NUMBER, e.g. -20004)
DECLARE
  v_pass   PLS_INTEGER := 0;
  v_fail   PLS_INTEGER := 0;
  v_actual VARCHAR2(400);
  v_created PLS_INTEGER;
  v_exp VARCHAR2(40);
  v_country country.country_name%TYPE;

  PROCEDURE report (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2,
                    p_expected VARCHAR2, p_actual VARCHAR2) IS
    v_ok BOOLEAN := (p_expected = p_actual) OR (p_expected IS NULL AND p_actual IS NULL);
  BEGIN
    IF v_ok THEN v_pass := v_pass + 1; ELSE v_fail := v_fail + 1; END IF;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 7) || RPAD(p_type, 9) || RPAD(CASE WHEN v_ok THEN 'PASS' ELSE 'FAIL' END, 6) ||
                         p_desc || ' | expected=[' || p_expected || '] actual=[' || p_actual || ']');
  END report;

  -- temporary lot (rolled back at the end of the script)
  FUNCTION new_lot (p_bags NUMBER, p_weight NUMBER) RETURN NUMBER IS
    v_id NUMBER;
  BEGIN
    INSERT INTO lot (region_id, species_id, number_of_bags, bag_weight_kg)
    VALUES ((SELECT MIN(region_id) FROM region), (SELECT MIN(species_id) FROM species), p_bags, p_weight)
    RETURNING lot_id INTO v_id;
    RETURN v_id;
  END new_lot;

  -- list of p_n scores of p_val; optionally position p_pos is replaced by p_other
  FUNCTION mk (p_val NUMBER, p_n PLS_INTEGER, p_pos PLS_INTEGER DEFAULT NULL,
               p_other NUMBER DEFAULT NULL) RETURN SYS.ODCINUMBERLIST IS
    v SYS.ODCINUMBERLIST := SYS.ODCINUMBERLIST();
  BEGIN
    v.EXTEND(p_n);
    FOR i IN 1 .. p_n LOOP v(i) := p_val; END LOOP;
    IF p_pos IS NOT NULL THEN v(p_pos) := p_other; END IF;
    RETURN v;
  END mk;

  FUNCTION gname (p_points NUMBER) RETURN VARCHAR2 IS
    v_name grade.grade_name%TYPE;
  BEGIN
    SELECT g.grade_name INTO v_name FROM grade g WHERE g.grade_id = fn_get_grade_id(p_points);
    RETURN v_name;
  END gname;

  FUNCTION cnt (p_sql VARCHAR2) RETURN VARCHAR2 IS
    v_n NUMBER;
  BEGIN
    EXECUTE IMMEDIATE p_sql INTO v_n;
    RETURN TO_CHAR(v_n);
  END cnt;

BEGIN
  DBMS_OUTPUT.PUT_LINE('--- count_alerts');
  report('P-01','Normal','count_alerts() = all alerts', cnt('SELECT COUNT(*) FROM quality_alert'), TO_CHAR(pkg_coffee_quality.count_alerts));
  report('P-02','Normal','count_alerts(Open)', cnt('SELECT COUNT(*) FROM quality_alert WHERE status = ''Open'''), TO_CHAR(pkg_coffee_quality.count_alerts('Open')));
  report('P-03','Edge','count_alerts(Closed) (may be 0)', cnt('SELECT COUNT(*) FROM quality_alert WHERE status = ''Closed'''), TO_CHAR(pkg_coffee_quality.count_alerts('Closed')));
  BEGIN v_actual := TO_CHAR(pkg_coffee_quality.count_alerts('Bogus')); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-04','Invalid','unknown status Bogus','-20005', v_actual);
  BEGIN v_actual := TO_CHAR(pkg_coffee_quality.count_alerts('open')); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-05','Invalid','lower-case status is not accepted','-20005', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- refresh_quality_alerts (explicit cursor + BULK COLLECT + FORALL)');
  DELETE FROM quality_alert WHERE alert_id IN (SELECT alert_id FROM quality_alert ORDER BY alert_id FETCH FIRST 2 ROWS ONLY);
  v_exp := cnt('SELECT COUNT(*) FROM cupping_assessment ca WHERE ca.total_cup_points < fn_quality_threshold AND NOT EXISTS (SELECT 1 FROM quality_alert q WHERE q.assessment_id = ca.assessment_id)');
  BEGIN pkg_coffee_quality.refresh_quality_alerts(v_created); v_actual := TO_CHAR(v_created); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-06','Normal','2 alerts were deleted: they are re-created (plus any others missing)', v_exp, v_actual);
  report('P-07','Normal','no assessment below the threshold is left without an alert', '0', cnt('SELECT COUNT(*) FROM cupping_assessment ca WHERE ca.total_cup_points < fn_quality_threshold AND NOT EXISTS (SELECT 1 FROM quality_alert q WHERE q.assessment_id = ca.assessment_id)'));
  BEGIN pkg_coffee_quality.refresh_quality_alerts(v_created); v_actual := TO_CHAR(v_created); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-08','Edge','second run has nothing to do (idempotent)', '0', v_actual);
  UPDATE quality_alert SET status = 'Closed' WHERE alert_id = (SELECT MIN(alert_id) FROM quality_alert);
  BEGIN pkg_coffee_quality.refresh_quality_alerts(v_created); v_actual := TO_CHAR(v_created); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-09','Edge','an alert closed on purpose is not re-created', '0', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- report_country_quality (RANK window function)');
  SELECT country_name INTO v_country FROM (SELECT c.country_name FROM country c JOIN region r ON r.country_id = c.country_id JOIN lot l ON l.region_id = r.region_id GROUP BY c.country_name ORDER BY COUNT(*) DESC) WHERE ROWNUM = 1;
  BEGIN pkg_coffee_quality.report_country_quality(v_country); v_actual := 'OK'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-10','Normal','report for the biggest country (' || v_country || ')', 'OK', v_actual);
  BEGIN pkg_coffee_quality.report_country_quality(LOWER(v_country)); v_actual := 'OK'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-11','Edge','country name in lower case still works', 'OK', v_actual);
  BEGIN pkg_coffee_quality.report_country_quality('Atlantis'); v_actual := 'OK'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-12','Invalid','country Atlantis does not exist', '-20008', v_actual);
  BEGIN pkg_coffee_quality.report_country_quality(NULL); v_actual := 'OK'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-13','Invalid','country NULL', '-20008', v_actual);
  DBMS_OUTPUT.PUT_LINE('--- private subprograms are hidden');
  BEGIN EXECUTE IMMEDIATE 'BEGIN pkg_coffee_quality.log_msg(''x''); END;'; v_actual := 'callable'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('P-14','Invalid','log_msg is private: calling it from outside fails (PLS-00302)', '-6550', v_actual);

  DBMS_OUTPUT.PUT_LINE('--- passed: ' || v_pass || '   failed: ' || v_fail);
  ROLLBACK;     -- every test leaves the data exactly as it found it
END;
/
SPOOL OFF
