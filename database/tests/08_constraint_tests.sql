-- =========================================================
-- Project: CoffeeTrack
-- Student ID: 29506
-- Phase IV - Task 3: Constraint Rejection Tests
-- Database: WED_29506_RASANA_COFFEE_DB
-- File: 08_constraint_tests.sql
-- =========================================================

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 120
SET PAGESIZE 100
SET TRIMSPOOL ON

PROMPT
SHOW USER
PROMPT
SHOW CON_NAME
PROMPT
PROMPT === Phase IV - Task 3: Constraint rejection tests ===
PROMPT

PROMPT === 1. PRIMARY KEY constraint (duplicate assessment score) ===

BEGIN
    INSERT INTO ASSESSMENT_SCORE
        (ASSESSMENT_ID, ATTRIBUTE_ID, SCORE_VALUE)
    VALUES
        (132, 2, 7.83);

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate primary key was accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED ORACLE ERROR: ' || SQLERRM);
END;
/

PROMPT
PROMPT === 2. UNIQUE constraint (duplicate cupper code) ===

DECLARE
    v_id NUMBER;
BEGIN
    SELECT NVL(MAX(CUPPER_ID), 0) + 1
    INTO v_id
    FROM CUPPER;

    INSERT INTO CUPPER (CUPPER_ID, CUPPER_CODE)
    VALUES (v_id, 'CUP-0001');

    DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate unique value was accepted.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED ORACLE ERROR: ' || SQLERRM);
END;
/

PROMPT
PROMPT === 3. FOREIGN KEY constraint (nonexistent score attribute) ===

BEGIN
    UPDATE ASSESSMENT_SCORE
    SET ATTRIBUTE_ID = 9999999999
    WHERE ASSESSMENT_ID = 132
      AND ATTRIBUTE_ID = 2;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('TEST NOT RUN: Sample score row was not found.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Invalid foreign key was accepted.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED ORACLE ERROR: ' || SQLERRM);
END;
/

PROMPT
PROMPT === 4. NOT NULL constraint (NULL score value) ===

BEGIN
    UPDATE ASSESSMENT_SCORE
    SET SCORE_VALUE = NULL
    WHERE ASSESSMENT_ID = 132
      AND ATTRIBUTE_ID = 2;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('TEST NOT RUN: Sample score row was not found.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: NULL value was accepted.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED ORACLE ERROR: ' || SQLERRM);
END;
/

PROMPT
PROMPT === 5. CHECK constraint (score above permitted range) ===

BEGIN
    UPDATE ASSESSMENT_SCORE
    SET SCORE_VALUE = 11
    WHERE ASSESSMENT_ID = 132
      AND ATTRIBUTE_ID = 2;

    IF SQL%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('TEST NOT RUN: Sample score row was not found.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Invalid score was accepted.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EXPECTED ORACLE ERROR: ' || SQLERRM);
END;
/

PROMPT
PROMPT === Constraint test summary ===
PROMPT Expected: ORA-00001, ORA-00001, ORA-02291, ORA-01407, ORA-02290
PROMPT No COMMIT is issued by this test script.
PROMPT

COLUMN RUN_TIME FORMAT A25
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS RUN_TIME
FROM DUAL;

PROMPT
PROMPT === END OF CONSTRAINT TESTS ===
