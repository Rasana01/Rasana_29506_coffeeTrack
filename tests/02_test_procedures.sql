-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 02 - Phase V: the five PROCEDURES (normal, edge and invalid inputs)
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK OFF VERIFY OFF LINESIZE 220 PAGESIZE 100 TRIMSPOOL ON
-- Run from the repository root:  @tests/02_test_procedures.sql
SPOOL tests/results/02_test_procedures.log
SHOW USER
SHOW CON_NAME
PROMPT
PROMPT === TEST 02: PROCEDURES ===
PROMPT Columns: test id | type | PASS/FAIL | description | expected | actual
PROMPT (an error test expects the Oracle error NUMBER, e.g. -20004)
DECLARE
  v_pass   PLS_INTEGER := 0;
  v_fail   PLS_INTEGER := 0;
  v_actual VARCHAR2(400);

  v_last_aid NUMBER;
  v_cb      certification_body.cert_body_id%TYPE;
  v_cup     cupper.cupper_id%TYPE;
  v_lot     NUMBER;
  v_aid     NUMBER;
  v_attr1   score_attribute.attribute_id%TYPE;
  v_al1     quality_alert.alert_id%TYPE;
  v_al2     quality_alert.alert_id%TYPE;
  v_al3     quality_alert.alert_id%TYPE;
  v_maxlen  NUMBER;
  v_note    quality_alert.review_note%TYPE;
  v_date    DATE := DATE '2026-01-15';
  v_null_list SYS.ODCINUMBERLIST;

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

  PROCEDURE reg (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2, p_lot NUMBER, p_cb NUMBER,
                 p_date DATE, p_cupper NUMBER, p_scores SYS.ODCINUMBERLIST, p_expected VARCHAR2) IS
    v_aid NUMBER; v_tot NUMBER; v_gr VARCHAR2(50); v_al VARCHAR2(1);
  BEGIN
    proc_register_assessment(p_lot, p_cb, p_date, p_cupper, p_scores, v_aid, v_tot, v_gr, v_al);
    v_last_aid := v_aid;
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(v_tot) || '|' || v_gr || '|' || v_al);
  EXCEPTION WHEN OTHERS THEN
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(SQLCODE));
  END reg;

  PROCEDURE cor (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2, p_aid NUMBER, p_attr NUMBER,
                 p_score NUMBER, p_expected VARCHAR2) IS
    v_old NUMBER; v_tot NUMBER; v_gr VARCHAR2(50);
  BEGIN
    proc_correct_score(p_aid, p_attr, p_score, v_old, v_tot, v_gr);
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(v_old) || '|' || TO_CHAR(v_tot) || '|' || v_gr);
  EXCEPTION WHEN OTHERS THEN
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(SQLCODE));
  END cor;

  PROCEDURE rev (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2, p_alert NUMBER,
                 p_status VARCHAR2, p_note VARCHAR2, p_expected VARCHAR2) IS
    v_n  quality_alert.review_note%TYPE := p_note;
    v_st quality_alert.status%TYPE;
  BEGIN
    proc_review_alert(p_alert, p_status, v_n);
    SELECT status INTO v_st FROM quality_alert WHERE alert_id = p_alert;
    report(p_id, p_type, p_desc, p_expected,
           v_st || '|' || CASE WHEN p_note IS NULL OR INSTR(v_n, TRIM(p_note)) > 0 THEN 'Y' ELSE 'N' END);
  EXCEPTION WHEN OTHERS THEN
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(SQLCODE));
  END rev;

  PROCEDURE ship (p_id VARCHAR2, p_type VARCHAR2, p_desc VARCHAR2, p_lot NUMBER, p_bags NUMBER,
                  p_expected VARCHAR2) IS
    v_rem NUMBER; v_w NUMBER;
  BEGIN
    proc_ship_bags(p_lot, p_bags, v_rem, v_w);
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(v_rem) || '|' || TO_CHAR(v_w));
  EXCEPTION WHEN OTHERS THEN
    report(p_id, p_type, p_desc, p_expected, TO_CHAR(SQLCODE));
  END ship;

  FUNCTION cnt (p_sql VARCHAR2) RETURN VARCHAR2 IS
    v_n NUMBER;
  BEGIN
    EXECUTE IMMEDIATE p_sql INTO v_n;
    RETURN TO_CHAR(v_n);
  END cnt;

BEGIN
  SELECT MIN(cert_body_id) INTO v_cb FROM certification_body;
  SELECT MIN(cupper_id) INTO v_cup FROM cupper;
  SELECT MIN(attribute_id) INTO v_attr1 FROM score_attribute;
  SELECT char_length INTO v_maxlen FROM user_tab_columns WHERE table_name='QUALITY_ALERT' AND column_name='REVIEW_NOTE';
  DBMS_OUTPUT.PUT_LINE('--- proc_register_assessment');
  reg('R-01','Normal','ten scores of 8.5 -> Excellent, no alert',new_lot(100,69),v_cb,v_date,v_cup,mk(8.5,10),'85|Excellent|N');
  report('R-02','Normal','ten score rows written', '10', cnt('SELECT COUNT(*) FROM assessment_score WHERE assessment_id = ' || v_last_aid));
  report('R-03','Normal','expiration = grading date + 12 months - 1 day', TO_CHAR(ADD_MONTHS(v_date,12)-1,'YYYYMMDD'), cnt('SELECT TO_CHAR(expiration_date,''YYYYMMDD'') FROM cupping_assessment WHERE assessment_id = ' || v_last_aid) );
  reg('R-04','Normal','ten scores of 7.9 -> Below Specialty, alert raised',new_lot(100,69),v_cb,v_date,NULL,mk(7.9,10),'79|Below Specialty|Y');
  report('R-05','Normal','one Open alert exists for it', '1', cnt('SELECT COUNT(*) FROM quality_alert WHERE status = ''Open'' AND assessment_id = ' || v_last_aid));
  reg('R-06','Edge','total exactly 80 -> Very Good, no alert',new_lot(100,69),v_cb,v_date,NULL,mk(8,10),'80|Very Good|N');
  reg('R-07','Edge','total 79.99 -> Below Specialty, alert',new_lot(100,69),v_cb,v_date,NULL,mk(7.99,10,10,8.08),'79.99|Below Specialty|Y');
  reg('R-08','Edge','total 90 -> Outstanding',new_lot(100,69),v_cb,v_date,NULL,mk(9,10),'90|Outstanding|N');
  reg('R-09','Edge','maximum 100 -> Outstanding',new_lot(100,69),v_cb,v_date,NULL,mk(10,10),'100|Outstanding|N');
  reg('R-10','Edge','minimum 0 -> Below Specialty, alert',new_lot(100,69),v_cb,v_date,NULL,mk(0,10),'0|Below Specialty|Y');
  v_lot := new_lot(100,69);
  reg('R-11','Invalid','lot 0 does not exist',0,v_cb,v_date,NULL,mk(8,10),'-20001');
  reg('R-12','Invalid','lot 1 already has an assessment',1,v_cb,v_date,NULL,mk(8,10),'-20003');
  reg('R-13','Invalid','only 9 scores',v_lot,v_cb,v_date,NULL,mk(8,9),'-20002');
  reg('R-14','Invalid','a score of 10.01',v_lot,v_cb,v_date,NULL,mk(8,10,3,10.01),'-20002');
  reg('R-15','Invalid','a negative score',v_lot,v_cb,v_date,NULL,mk(8,10,3,-1),'-20002');
  reg('R-16','Invalid','NULL score list',v_lot,v_cb,v_date,NULL,v_null_list,'-20002');
  reg('R-17','Invalid','certification body 0 does not exist',v_lot,0,v_date,NULL,mk(8,10),'-20007');
  reg('R-18','Invalid','grading date NULL',v_lot,v_cb,NULL,NULL,mk(8,10),'-20008');
  reg('R-19','Invalid','cupper 0 does not exist',v_lot,v_cb,v_date,0,mk(8,10),'-20009');
  reg('R-20','Invalid','lot NULL',NULL,v_cb,v_date,NULL,mk(8,10),'-20008');
  report('R-21','Invalid','rejected calls wrote nothing for the lot', '0', cnt('SELECT COUNT(*) FROM cupping_assessment WHERE lot_id = ' || v_lot));
  DBMS_OUTPUT.PUT_LINE('--- proc_correct_score');
  v_lot := new_lot(100,69);
  reg('C-00','Setup','assessment of 8.5 x 10 for the correction tests', v_lot, v_cb, v_date, NULL, mk(8.5,10), '85|Excellent|N');
  v_aid := v_last_aid;
  cor('C-01','Normal','8.5 -> 7.5 (total 84, Very Good)',v_aid,v_attr1,7.5,'8.5|84|Very Good');
  cor('C-02','Edge','7.5 -> 3.5 gives exactly 80, still Very Good',v_aid,v_attr1,3.5,'7.5|80|Very Good');
  cor('C-03','Edge','3.5 -> 3.49 gives 79.99, Below Specialty',v_aid,v_attr1,3.49,'3.5|79.99|Below Specialty');
  report('C-04','Normal','an Open alert was created by the correction', '1', cnt('SELECT COUNT(*) FROM quality_alert WHERE status = ''Open'' AND assessment_id = ' || v_aid));
  cor('C-05','Normal','3.49 -> 8.5 back to 85, Excellent',v_aid,v_attr1,8.5,'3.49|85|Excellent');
  report('C-06','Normal','the alert was closed automatically', '1', cnt('SELECT COUNT(*) FROM quality_alert WHERE status = ''Closed'' AND assessment_id = ' || v_aid));
  cor('C-07','Edge','same value again (no change)',v_aid,v_attr1,8.5,'8.5|85|Excellent');
  cor('C-08','Edge','lower boundary 0 (total 76.5)',v_aid,v_attr1,0,'8.5|76.5|Below Specialty');
  cor('C-09','Edge','upper boundary 10 (total 86.5)',v_aid,v_attr1,10,'0|86.5|Excellent');
  cor('C-10','Invalid','score 10.01',v_aid,v_attr1,10.01,'-20002');
  cor('C-11','Invalid','score -0.01',v_aid,v_attr1,-0.01,'-20002');
  cor('C-12','Invalid','score NULL',v_aid,v_attr1,NULL,'-20002');
  cor('C-13','Invalid','assessment 0 does not exist',0,v_attr1,8,'-20004');
  cor('C-14','Invalid','attribute 0 is not scored',v_aid,0,8,'-20008');
  report('C-15','Invalid','rejected corrections left the total unchanged', '86.5', TO_CHAR(fn_total_points(v_aid)));
  DBMS_OUTPUT.PUT_LINE('--- proc_review_alert');
  SELECT MIN(alert_id) INTO v_al1 FROM quality_alert WHERE status = 'Open';
  SELECT MIN(alert_id) INTO v_al2 FROM quality_alert WHERE status = 'Open' AND alert_id > v_al1;
  SELECT MIN(alert_id) INTO v_al3 FROM quality_alert WHERE status = 'Open' AND alert_id > v_al2;
  rev('A-01','Normal','Open -> Reviewed with a note',v_al1,'Reviewed','Checked at the farm','Reviewed|Y');
  rev('A-02','Normal','Reviewed -> Closed with a note',v_al1,'Closed','Defect fixed','Closed|Y');
  rev('A-03','Invalid','Closed -> Open (backwards)',v_al1,'Open','try again','-20005');
  rev('A-04','Invalid','Closed -> Closed (repeat)',v_al1,'Closed','again','-20005');
  rev('A-05','Invalid','unknown status Done',v_al2,'Done','x','-20005');
  rev('A-06','Invalid','status NULL',v_al2,NULL,'x','-20005');
  rev('A-07','Invalid','alert 0 does not exist',0,'Reviewed','x','-20013');
  rev('A-08','Invalid','closing without a note',v_al2,'Closed',NULL,'-20008');
  report('A-09','Invalid','the failed attempts left the alert Open', '1', cnt('SELECT COUNT(*) FROM quality_alert WHERE status = ''Open'' AND alert_id = ' || v_al2));
  rev('A-10','Edge','Open -> Closed directly with a note',v_al2,'Closed','Not a real defect','Closed|Y');
  v_note := RPAD('x', 500, 'x');
  BEGIN proc_review_alert(v_al3, 'Reviewed', v_note); v_actual := TO_CHAR(LENGTH(v_note)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  report('A-11','Edge','a note that fills the whole column is cut to the column length', TO_CHAR(v_maxlen), v_actual);
  DBMS_OUTPUT.PUT_LINE('--- proc_ship_bags');
  v_lot := new_lot(10,60);
  ship('S-01','Normal','ship 3 of 10 bags (180 kg)',v_lot,3,'7|180');
  ship('S-02','Edge','ship all remaining 7 bags -> 0 left',v_lot,7,'0|420');
  ship('S-03','Invalid','ship 1 bag from an empty lot',v_lot,1,'-20006');
  v_lot := new_lot(10,60);
  ship('S-04','Edge','ship the minimum, 1 bag',v_lot,1,'9|60');
  ship('S-05','Invalid','ship 10 when only 9 are left',v_lot,10,'-20006');
  report('S-06','Invalid','the failed shipment left the stock at 9', '9', cnt('SELECT number_of_bags FROM lot WHERE lot_id = ' || v_lot));
  ship('S-07','Invalid','0 bags',v_lot,0,'-20008');
  ship('S-08','Invalid','negative bags',v_lot,-5,'-20008');
  ship('S-09','Invalid','2.5 bags (not whole)',v_lot,2.5,'-20008');
  ship('S-10','Invalid','bags NULL',v_lot,NULL,'-20008');
  ship('S-11','Invalid','lot 0 does not exist',0,1,'-20001');
  v_lot := new_lot(5,NULL);
  ship('S-12','Edge','lot with unknown bag weight: weight is NULL',v_lot,2,'3|');

  DBMS_OUTPUT.PUT_LINE('--- passed: ' || v_pass || '   failed: ' || v_fail);
  ROLLBACK;     -- every test leaves the data exactly as it found it
END;
/
SPOOL OFF
