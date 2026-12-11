-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 01 - Phase VI: the weekday / weekend / holiday RULE, the AUDIT LOG and the day function
-- Run from the repository root as RASANA_ADMIN:  @tests/phase6/01_test_rule.sql
-- Dates are simulated with pkg_test_clock so every case is repeatable on any real day.
-- All data changes are rolled back; the audit rows stay (autonomous transaction).
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK OFF VERIFY OFF LINESIZE 220 PAGESIZE 100 TRIMSPOOL ON
SPOOL tests/phase6/results/01_test_rule.log
SHOW USER
SHOW CON_NAME
PROMPT
PROMPT === TEST 01: RULE, AUDIT LOG, DAY FUNCTION ===
PROMPT Columns: test id | PASS/FAIL | description | expected | actual

COLUMN cb_id NEW_VALUE v_cb NOPRINT
SELECT MIN(cert_body_id) AS cb_id FROM certification_body;

DECLARE
  v_pass PLS_INTEGER := 0;
  v_fail PLS_INTEGER := 0;
  v_code NUMBER;
  v_msg  VARCHAR2(600);
  v_base NUMBER;
  v_n    NUMBER;
  v_id   NUMBER;
  v_tot  NUMBER;
  v_gr   VARCHAR2(60);
  v_al   VARCHAR2(5);
  v_lot  NUMBER;

  PROCEDURE t(p_id VARCHAR2, p_desc VARCHAR2, p_exp VARCHAR2, p_act VARCHAR2) IS
    v_ok BOOLEAN := (p_exp = p_act) OR (p_exp IS NULL AND p_act IS NULL);
  BEGIN
    IF v_ok THEN v_pass := v_pass + 1; ELSE v_fail := v_fail + 1; END IF;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id,6) || '| ' || CASE WHEN v_ok THEN 'PASS' ELSE 'FAIL' END
      || ' | ' || p_desc || ' | expected: ' || NVL(p_exp,'NULL') || ' | actual: ' || NVL(p_act,'NULL'));
  END;

  PROCEDURE day(p_date DATE) IS BEGIN pkg_test_clock.set_test_date(p_date, 30); END;
  FUNCTION maxid RETURN NUMBER IS v NUMBER; BEGIN SELECT NVL(MAX(audit_id),0) INTO v FROM audit_log; RETURN v; END;
  FUNCTION cnt(p_from NUMBER, p_tab VARCHAR2, p_op VARCHAR2, p_res VARCHAR2) RETURN NUMBER IS v NUMBER;
  BEGIN
    SELECT COUNT(*) INTO v FROM audit_log WHERE audit_id > p_from AND table_name = p_tab AND operation = p_op AND result = p_res;
    RETURN v;
  END;
BEGIN
  DBMS_OUTPUT.PUT_LINE('--- A. fn_day_status (reference day = simulated today) ---');
  day(DATE '2026-12-11');
  t('A-01','Fri 11-Dec-2026 is a weekday','WEEKDAY', fn_day_status(DATE '2026-12-11'));
  t('A-02','Mon 14-Dec-2026 is a weekday','WEEKDAY', fn_day_status(DATE '2026-12-14'));
  t('A-03','Sat 12-Dec-2026 is allowed','ALLOWED', fn_day_status(DATE '2026-12-12'));
  t('A-04','Sun 13-Dec-2026 is allowed','ALLOWED', fn_day_status(DATE '2026-12-13'));
  t('A-05','Fri 25-Dec-2026 Christmas is a holiday (holiday wins over weekday)','HOLIDAY', fn_day_status(DATE '2026-12-25'));
  t('A-06','Sat 02-Jan-2027 is a holiday in the UPCOMING month (next year)','HOLIDAY', fn_day_status(DATE '2027-01-02'));
  t('A-07','Fri 01-Jan-2027 is a holiday in the upcoming month','HOLIDAY', fn_day_status(DATE '2027-01-01'));
  t('A-08','Sat 01-May-2027 is a holiday but NOT in the window, so a normal Saturday','ALLOWED', fn_day_status(DATE '2027-05-01'));
  t('A-09','no argument = today = simulated Fri 11-Dec-2026','WEEKDAY', fn_day_status);
  t('A-10','fn_holiday_name of Christmas','Christmas Day', fn_holiday_name(DATE '2026-12-25'));
  t('A-11','fn_holiday_name of a normal day is NULL', NULL, fn_holiday_name(DATE '2026-12-12'));
  day(DATE '2026-12-31');
  t('A-12','Year end: from 31-Dec-2026 the window still reaches January 2027 (02-Jan-2027)','HOLIDAY', fn_day_status(DATE '2027-01-02'));
  SELECT COUNT(*) INTO v_n FROM vw_upcoming_holidays;
  t('A-13','Year end: vw_upcoming_holidays shows the 2 holidays of January 2027','2', TO_CHAR(v_n));
  day(DATE '2027-01-15');
  t('A-14','From 15-Jan-2027 the window is Jan-Feb 2027: Mon 01-Feb-2027 Heroes Day','HOLIDAY', fn_day_status(DATE '2027-02-01'));
  SELECT COUNT(*) INTO v_n FROM vw_upcoming_holidays;
  t('A-15','From 15-Jan-2027 the upcoming month is February: 1 holiday','1', TO_CHAR(v_n));
  day(DATE '2027-04-10');
  t('A-16','From 10-Apr-2027 the window includes May: Sat 01-May-2027 is now a holiday','HOLIDAY', fn_day_status(DATE '2027-05-01'));

  DBMS_OUTPUT.PUT_LINE('--- B. Weekday: INSERT, UPDATE, DELETE are DENIED (Fri 11-Dec-2026) ---');
  day(DATE '2026-12-11');
  v_base := maxid;
  FOR r IN (SELECT 'LOT' tb, 'INSERT' op FROM dual UNION ALL SELECT 'LOT','UPDATE' FROM dual UNION ALL SELECT 'LOT','DELETE' FROM dual
            UNION ALL SELECT 'CUPPING_ASSESSMENT','INSERT' FROM dual UNION ALL SELECT 'CUPPING_ASSESSMENT','UPDATE' FROM dual
            UNION ALL SELECT 'CUPPING_ASSESSMENT','DELETE' FROM dual UNION ALL SELECT 'ASSESSMENT_SCORE','INSERT' FROM dual
            UNION ALL SELECT 'ASSESSMENT_SCORE','UPDATE' FROM dual UNION ALL SELECT 'ASSESSMENT_SCORE','DELETE' FROM dual
            UNION ALL SELECT 'QUALITY_ALERT','INSERT' FROM dual UNION ALL SELECT 'QUALITY_ALERT','UPDATE' FROM dual
            UNION ALL SELECT 'QUALITY_ALERT','DELETE' FROM dual) LOOP
    v_code := 0;
    BEGIN
      IF r.tb = 'LOT' AND r.op = 'INSERT' THEN INSERT INTO lot (region_id, species_id, number_of_bags) VALUES (1, 1, 1);
      ELSIF r.tb = 'LOT' AND r.op = 'UPDATE' THEN UPDATE lot SET number_of_bags = number_of_bags WHERE lot_id = -1;
      ELSIF r.tb = 'LOT' THEN DELETE FROM lot WHERE lot_id = -1;
      ELSIF r.tb = 'CUPPING_ASSESSMENT' AND r.op = 'INSERT' THEN INSERT INTO cupping_assessment (lot_id, cert_body_id, grading_date, expiration_date, total_cup_points) VALUES (-1, -1, DATE '2026-12-11', DATE '2027-12-10', 80);
      ELSIF r.tb = 'CUPPING_ASSESSMENT' AND r.op = 'UPDATE' THEN UPDATE cupping_assessment SET moisture_pct = moisture_pct WHERE assessment_id = -1;
      ELSIF r.tb = 'CUPPING_ASSESSMENT' THEN DELETE FROM cupping_assessment WHERE assessment_id = -1;
      ELSIF r.tb = 'ASSESSMENT_SCORE' AND r.op = 'INSERT' THEN INSERT INTO assessment_score (assessment_id, attribute_id) VALUES (-1, -1);
      ELSIF r.tb = 'ASSESSMENT_SCORE' AND r.op = 'UPDATE' THEN UPDATE assessment_score SET attribute_id = attribute_id WHERE assessment_id = -1;
      ELSIF r.tb = 'ASSESSMENT_SCORE' THEN DELETE FROM assessment_score WHERE assessment_id = -1;
      ELSIF r.tb = 'QUALITY_ALERT' AND r.op = 'INSERT' THEN INSERT INTO quality_alert (assessment_id) VALUES (-1);
      ELSIF r.tb = 'QUALITY_ALERT' AND r.op = 'UPDATE' THEN UPDATE quality_alert SET assessment_id = assessment_id WHERE assessment_id = -1;
      ELSE DELETE FROM quality_alert WHERE assessment_id = -1;
      END IF;
    EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; v_msg := SQLERRM;
    END;
    ROLLBACK;
    t('B-' || SUBSTR(r.tb,1,3) || SUBSTR(r.op,1,1), r.op || ' on ' || r.tb || ' on a weekday is denied (error code)', '-20901', TO_CHAR(v_code));
  END LOOP;
  t('B-MSG','The error text is clear (says weekdays and the day)','Y',
    CASE WHEN v_msg LIKE '%not allowed on weekdays%Friday 11-Dec-2026%' THEN 'Y' ELSE 'N' END);
  DBMS_OUTPUT.PUT_LINE('       message shown to the user: ' || v_msg);
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_base AND result = 'DENIED' AND reason = 'Weekday';
  t('B-LOG','12 denied attempts survive the ROLLBACK in the audit log','12', TO_CHAR(v_n));

  DBMS_OUTPUT.PUT_LINE('--- C. Holiday: INSERT is DENIED ---');
  day(DATE '2027-01-02');   -- Saturday AND a public holiday: only the holiday rule can deny it
  v_base := maxid; v_code := 0;
  BEGIN INSERT INTO lot (region_id, species_id, number_of_bags) VALUES (1, 1, 1);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; v_msg := SQLERRM; END;
  ROLLBACK;
  t('C-01','INSERT on Sat 02-Jan-2027 (a holiday, not a weekday) is denied','-20902', TO_CHAR(v_code));
  t('C-02','The message names the holiday','Y', CASE WHEN v_msg LIKE '%public holidays%New Year (Presidential Order)%' THEN 'Y' ELSE 'N' END);
  DBMS_OUTPUT.PUT_LINE('       message shown to the user: ' || v_msg);
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_base AND result='DENIED' AND reason LIKE 'Public holiday:%';
  t('C-03','The denial is logged with the holiday as reason','1', TO_CHAR(v_n));
  day(DATE '2026-12-25'); v_code := 0;
  BEGIN DELETE FROM lot WHERE lot_id = -1; EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  ROLLBACK;
  t('C-04','DELETE on Fri 25-Dec-2026 (holiday AND weekday): holiday message wins','-20902', TO_CHAR(v_code));

  DBMS_OUTPUT.PUT_LINE('--- D. Weekend that is not a holiday: changes are ALLOWED ---');
  day(DATE '2026-12-12');
  v_base := maxid; v_code := 0;
  BEGIN
    INSERT INTO lot (region_id, species_id, number_of_bags, lot_number)
    VALUES ((SELECT MIN(region_id) FROM region), (SELECT MIN(species_id) FROM species), 1, 'P6-TEST-LOT')
    RETURNING lot_id INTO v_lot;
    proc_register_assessment(v_lot, &v_cb, DATE '2026-12-12', NULL,
      SYS.ODCINUMBERLIST(8,8,8,8,8,8,8,8,8,8), v_id, v_tot, v_gr, v_al);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; v_msg := SQLERRM; END;
  t('D-01','INSERT (a new lot, then register its assessment) on Sat 12-Dec-2026 is allowed','0', TO_CHAR(v_code));
  IF v_code != 0 THEN DBMS_OUTPUT.PUT_LINE('       ' || v_msg); END IF;
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_base AND table_name='CUPPING_ASSESSMENT'
              AND operation='INSERT' AND result='ALLOWED' AND rows_affected = 1;
  t('D-02','Audit: ONE allowed INSERT row for CUPPING_ASSESSMENT with rows = 1 (compound trigger)','1',
     TO_CHAR(v_n));
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_base AND table_name='ASSESSMENT_SCORE' AND operation='INSERT' AND result='ALLOWED';
  t('D-03','Audit: ASSESSMENT_SCORE inserts were logged as allowed (simple trigger)','Y', CASE WHEN v_n >= 1 THEN 'Y' ELSE 'N' END);
  v_base := maxid; v_code := 0;
  BEGIN UPDATE cupping_assessment SET moisture_pct = 0.1 WHERE assessment_id = v_id;
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  t('D-04','UPDATE on Sat 12-Dec-2026 is allowed','0', TO_CHAR(v_code));
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_base AND table_name='CUPPING_ASSESSMENT'
              AND operation='UPDATE' AND result='ALLOWED' AND rows_affected = 1 AND message LIKE '%' || v_id || '%';
  t('D-05','Audit: allowed UPDATE of 1 row, with the changed id in the message','1',
     TO_CHAR(v_n));
  v_base := maxid; v_code := 0;
  BEGIN DELETE FROM assessment_score WHERE assessment_id = v_id; DELETE FROM quality_alert WHERE assessment_id = v_id;
        DELETE FROM cupping_assessment WHERE assessment_id = v_id;
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  t('D-06','DELETE on Sat 12-Dec-2026 is allowed','0', TO_CHAR(v_code));
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE audit_id > v_base AND table_name='CUPPING_ASSESSMENT'
              AND operation='DELETE' AND result='ALLOWED' AND rows_affected = 1;
  t('D-07','Audit: allowed DELETE of 1 row on CUPPING_ASSESSMENT','1',
     TO_CHAR(v_n));
  ROLLBACK;
  SELECT COUNT(*) INTO v_n FROM cupping_assessment WHERE assessment_id = v_id;
  t('D-08','All test data was rolled back (no leftover assessment)','0', TO_CHAR(v_n));

  DBMS_OUTPUT.PUT_LINE('--- E. The audit log itself ---');
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE db_user IS NULL;
  t('E-01','No audit row is missing the user name (users other than the admin are shown in script 02)','0', TO_CHAR(v_n));
  SELECT COUNT(*) INTO v_n FROM audit_log WHERE simulated = 'Y';
  t('E-02','Simulated dates are always flagged simulated = Y','Y', CASE WHEN v_n > 0 THEN 'Y' ELSE 'N' END);
  v_code := 0;
  BEGIN UPDATE audit_log SET result = 'ALLOWED'; EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  t('E-03','UPDATE of the audit log is refused (append-only)','-20950', TO_CHAR(v_code));
  v_code := 0;
  BEGIN DELETE FROM audit_log; EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  t('E-04','DELETE from the audit log is refused (append-only)','-20950', TO_CHAR(v_code));
  v_code := 0;
  BEGIN pkg_test_clock.set_test_date(NULL); EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  t('E-05','A test date without a value is rejected','-20008', TO_CHAR(v_code));

  pkg_test_clock.clear_test_date;
  t('Z-01','Test date cleared: the simulated flag is off again','N', pkg_test_clock.is_simulated);
  DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
  DBMS_OUTPUT.PUT_LINE('TEST 01 TOTAL: passed ' || v_pass || ', failed ' || v_fail);
END;
/
SPOOL OFF
