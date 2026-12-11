-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Tests 03 - Phase VI: SQL INJECTION - an attack on an unsafe search, and the same attack on the safe one
-- Run from the repository root as RASANA_ADMIN:  @tests/phase6/03_test_sql_injection.sql
-- proc_search_lots_unsafe is created only for this demonstration, never granted, and dropped at the end.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET FEEDBACK OFF VERIFY OFF LINESIZE 220 PAGESIZE 100 TRIMSPOOL ON
SPOOL tests/phase6/results/03_test_sql_injection.log
SHOW USER
SHOW CON_NAME
PROMPT
PROMPT === TEST 03: SQL INJECTION ===
PROMPT Columns: test id | PASS/FAIL | description | expected | actual

-- UNSAFE on purpose: the user's text is glued into the statement
CREATE OR REPLACE PROCEDURE proc_search_lots_unsafe (p_text IN VARCHAR2, p_cursor OUT SYS_REFCURSOR) IS
BEGIN
  OPEN p_cursor FOR 'SELECT lot_id, lot_number FROM lot WHERE lot_number = ''' || p_text || '''';
END;
/

DECLARE
  v_pass PLS_INTEGER := 0;
  v_fail PLS_INTEGER := 0;
  v_total NUMBER;
  v_one   NUMBER;
  v_name  lot.lot_number%TYPE;

  PROCEDURE t(p_id VARCHAR2, p_desc VARCHAR2, p_exp VARCHAR2, p_act VARCHAR2) IS
    v_ok BOOLEAN := (p_exp = p_act);
  BEGIN
    IF v_ok THEN v_pass := v_pass + 1; ELSE v_fail := v_fail + 1; END IF;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id,6) || '| ' || CASE WHEN v_ok THEN 'PASS' ELSE 'FAIL' END
      || ' | ' || p_desc || ' | expected: ' || p_exp || ' | actual: ' || p_act);
  END;

  FUNCTION rows_of(p_proc VARCHAR2, p_text VARCHAR2) RETURN VARCHAR2 IS
    c SYS_REFCURSOR; v_id NUMBER; v_nm VARCHAR2(200); n NUMBER := 0;
  BEGIN
    IF p_proc = 'UNSAFE' THEN proc_search_lots_unsafe(p_text, c); ELSE proc_search_lots(p_text, 'LOT_ID', c); END IF;
    LOOP FETCH c INTO v_id, v_nm; EXIT WHEN c%NOTFOUND; n := n + 1; END LOOP;
    CLOSE c;
    RETURN TO_CHAR(n);
  EXCEPTION WHEN OTHERS THEN RETURN 'ERROR ' || SQLCODE;
  END;
BEGIN
  SELECT COUNT(*) INTO v_total FROM lot;
  SELECT lot_number INTO v_name FROM (SELECT lot_number FROM lot WHERE lot_number IS NOT NULL
         AND lot_number NOT LIKE '%''%' ORDER BY lot_id) WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('Lots in the table: ' || v_total || '. A real lot number used as a normal search: ' || v_name);

  DBMS_OUTPUT.PUT_LINE('--- A. Normal use works in both versions ---');
  SELECT COUNT(*) INTO v_one FROM lot WHERE lot_number = v_name;
  t('A-01','Unsafe search with a normal value returns the right rows', TO_CHAR(v_one), rows_of('UNSAFE', v_name));
  t('A-02','Safe search with a normal value returns the right rows', TO_CHAR(v_one), rows_of('SAFE', v_name));

  DBMS_OUTPUT.PUT_LINE('--- B. Attack 1: always-true condition  x'' OR ''1''=''1 ---');
  t('B-01','UNSAFE version: the attack returns EVERY lot (data leak)', TO_CHAR(v_total), rows_of('UNSAFE', 'x'' OR ''1''=''1'));
  t('B-02','SAFE version: the same text is just data, 0 lots found', '0', rows_of('SAFE', 'x'' OR ''1''=''1'));

  DBMS_OUTPUT.PUT_LINE('--- C. Attack 2: UNION to read other tables  x'' UNION SELECT user_id, username FROM all_users -- ---');
  t('C-01','UNSAFE version: the attack returns database user names (leak)', 'Y',
    CASE WHEN rows_of('UNSAFE', 'x'' UNION SELECT user_id, username FROM all_users --') NOT IN ('0') AND rows_of('UNSAFE', 'x'' UNION SELECT user_id, username FROM all_users --') NOT LIKE 'ERROR%' THEN 'Y' ELSE 'N' END);
  t('C-02','SAFE version: 0 rows', '0', rows_of('SAFE', 'x'' UNION SELECT user_id, username FROM all_users --'));

  DBMS_OUTPUT.PUT_LINE('--- D. Attack 3: a second statement  x''; DROP TABLE lot; -- ---');
  t('D-01','UNSAFE version: Oracle refuses two statements in one call (syntax error), nothing is dropped', 'REFUSED',
    CASE WHEN rows_of('UNSAFE', 'x''; DROP TABLE lot; --') LIKE 'ERROR%' THEN 'REFUSED' ELSE 'EXECUTED' END);
  t('D-02','SAFE version: 0 rows, nothing executed', '0', rows_of('SAFE', 'x''; DROP TABLE lot; --'));
  SELECT COUNT(*) INTO v_one FROM lot;
  t('D-03','The LOT table still has all its rows', TO_CHAR(v_total), TO_CHAR(v_one));

  DBMS_OUTPUT.PUT_LINE('--- E. Attack 4: injection through the ORDER BY column (cannot be a bind variable) ---');
  DECLARE c SYS_REFCURSOR; v_code NUMBER := 0;
  BEGIN
    BEGIN proc_search_lots('x', 'lot_id; DROP TABLE lot', c); EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
    t('E-01','SAFE version rejects an injected sort column (whitelist)', '-20910', TO_CHAR(v_code));
    v_code := 0;
    BEGIN proc_search_lots('x', '(SELECT 1 FROM dual)', c); EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
    t('E-02','SAFE version rejects a sub-query as sort column', '-20910', TO_CHAR(v_code));
    v_code := 0;
    BEGIN proc_search_lots('x', 'lot_number', c); CLOSE c; EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
    t('E-03','SAFE version accepts a valid sort column', '0', TO_CHAR(v_code));
  END;

  DBMS_OUTPUT.PUT_LINE('--- F. The dynamic SQL in the project ---');
  SELECT COUNT(*) INTO v_one FROM user_source
   WHERE UPPER(text) LIKE '%EXECUTE IMMEDIATE%' AND name IN ('PKG_SECURITY','PKG_TEST_CLOCK','FN_DAY_STATUS','FN_HOLIDAY_NAME',
     'PROC_REGISTER_ASSESSMENT','PROC_CORRECT_SCORE','PROC_REVIEW_ALERT','PROC_SHIP_BAGS','PROC_SYNC_ALERT','PKG_COFFEE_QUALITY');
  t('F-01','Production code (Phase V and VI) contains no EXECUTE IMMEDIATE', '0', TO_CHAR(v_one));
  DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
  DBMS_OUTPUT.PUT_LINE('TEST 03 TOTAL: passed ' || v_pass || ', failed ' || v_fail);
END;
/
DROP PROCEDURE proc_search_lots_unsafe;
SPOOL OFF
