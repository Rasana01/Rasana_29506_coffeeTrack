-- =========================================================
-- Project: CoffeeTrack
-- Student ID: 29506
-- Phase IV - Task 4: Referential action tests
-- Database: WED_29506_RASANA_COFFEE_DB
-- File: 09_cascade_tests.sql
-- =========================================================

SET ECHO OFF
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 140
SET PAGESIZE 100
SET TRIMSPOOL ON

PROMPT
SHOW USER
PROMPT
SHOW CON_NAME
PROMPT
PROMPT === Phase IV - Task 4: Referential action tests ===
PROMPT

PROMPT === 1. ON DELETE CASCADE ===
PROMPT Delete a LOT and verify dependent assessments, scores and alerts are cascaded.
PROMPT

DECLARE
    v_lot_id          LOT.LOT_ID%TYPE;
    v_assess_before   NUMBER;
    v_assess_after    NUMBER;
    v_scores_before   NUMBER;
    v_scores_after    NUMBER;
    v_alerts_before   NUMBER;
    v_alerts_after    NUMBER;
BEGIN
    SAVEPOINT cascade_test_start;

    SELECT MIN(l.LOT_ID)
    INTO v_lot_id
    FROM LOT l
    WHERE EXISTS (
        SELECT 1
        FROM CUPPING_ASSESSMENT a
        WHERE a.LOT_ID = l.LOT_ID
    );

    IF v_lot_id IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'TEST NOT RUN: No LOT with a dependent assessment was found.'
        );
    ELSE
        SELECT COUNT(*)
        INTO v_assess_before
        FROM CUPPING_ASSESSMENT
        WHERE LOT_ID = v_lot_id;

        SELECT COUNT(*)
        INTO v_scores_before
        FROM ASSESSMENT_SCORE s
        WHERE EXISTS (
            SELECT 1
            FROM CUPPING_ASSESSMENT a
            WHERE a.ASSESSMENT_ID = s.ASSESSMENT_ID
              AND a.LOT_ID = v_lot_id
        );

        SELECT COUNT(*)
        INTO v_alerts_before
        FROM QUALITY_ALERT q
        WHERE EXISTS (
            SELECT 1
            FROM CUPPING_ASSESSMENT a
            WHERE a.ASSESSMENT_ID = q.ASSESSMENT_ID
              AND a.LOT_ID = v_lot_id
        );

        DELETE FROM LOT
        WHERE LOT_ID = v_lot_id;

        SELECT COUNT(*)
        INTO v_assess_after
        FROM CUPPING_ASSESSMENT
        WHERE LOT_ID = v_lot_id;

        SELECT COUNT(*)
        INTO v_scores_after
        FROM ASSESSMENT_SCORE s
        WHERE EXISTS (
            SELECT 1
            FROM CUPPING_ASSESSMENT a
            WHERE a.ASSESSMENT_ID = s.ASSESSMENT_ID
              AND a.LOT_ID = v_lot_id
        );

        SELECT COUNT(*)
        INTO v_alerts_after
        FROM QUALITY_ALERT q
        WHERE EXISTS (
            SELECT 1
            FROM CUPPING_ASSESSMENT a
            WHERE a.ASSESSMENT_ID = q.ASSESSMENT_ID
              AND a.LOT_ID = v_lot_id
        );

        DBMS_OUTPUT.PUT_LINE('Test LOT_ID: ' || v_lot_id);
        DBMS_OUTPUT.PUT_LINE(
            'Assessments before/after: ' ||
            v_assess_before || ' / ' || v_assess_after
        );
        DBMS_OUTPUT.PUT_LINE(
            'Scores before/after: ' ||
            v_scores_before || ' / ' || v_scores_after
        );
        DBMS_OUTPUT.PUT_LINE(
            'Alerts before/after: ' ||
            v_alerts_before || ' / ' || v_alerts_after
        );

        IF v_assess_before > 0
           AND v_assess_after = 0
           AND v_scores_after = 0
           AND v_alerts_after = 0 THEN
            DBMS_OUTPUT.PUT_LINE('PASS: ON DELETE CASCADE worked.');
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'CHECK: Cascade results did not match the expected counts.'
            );
        END IF;
    END IF;

    ROLLBACK TO cascade_test_start;
    DBMS_OUTPUT.PUT_LINE(
        'ROLLBACK completed: original LOT and dependent rows restored.'
    );
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO cascade_test_start;
        DBMS_OUTPUT.PUT_LINE('CASCADE TEST ERROR: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('ROLLBACK completed.');
END;
/

PROMPT
PROMPT === 2. ON DELETE SET NULL ===
PROMPT Delete a GRADE referenced by assessments and verify GRADE_ID becomes NULL.
PROMPT A grade with the fewest dependent assessments is selected for this test.
PROMPT

DECLARE
    v_grade_id        GRADE.GRADE_ID%TYPE;
    v_refs_before     NUMBER;
    v_nulls_before    NUMBER;
    v_nulls_after     NUMBER;
BEGIN
    SAVEPOINT setnull_test_start;

    SELECT grade_id
    INTO v_grade_id
    FROM (
        SELECT g.GRADE_ID AS grade_id,
               COUNT(a.ASSESSMENT_ID) AS assessment_count
        FROM GRADE g
        JOIN CUPPING_ASSESSMENT a
          ON a.GRADE_ID = g.GRADE_ID
        GROUP BY g.GRADE_ID
        ORDER BY assessment_count ASC, g.GRADE_ID
    )
    WHERE ROWNUM = 1;

    SELECT COUNT(*)
    INTO v_refs_before
    FROM CUPPING_ASSESSMENT
    WHERE GRADE_ID = v_grade_id;

    SELECT COUNT(*)
    INTO v_nulls_before
    FROM CUPPING_ASSESSMENT
    WHERE GRADE_ID IS NULL;

    DELETE FROM GRADE
    WHERE GRADE_ID = v_grade_id;

    SELECT COUNT(*)
    INTO v_nulls_after
    FROM CUPPING_ASSESSMENT
    WHERE GRADE_ID IS NULL;

    DBMS_OUTPUT.PUT_LINE('Test GRADE_ID: ' || v_grade_id);
    DBMS_OUTPUT.PUT_LINE(
        'Assessments referencing grade before delete: ' || v_refs_before
    );
    DBMS_OUTPUT.PUT_LINE(
        'NULL GRADE_ID count before/after: ' ||
        v_nulls_before || ' / ' || v_nulls_after
    );

    IF v_refs_before > 0
       AND v_nulls_after = v_nulls_before + v_refs_before THEN
        DBMS_OUTPUT.PUT_LINE('PASS: ON DELETE SET NULL worked.');
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'CHECK: SET NULL results did not match the expected counts.'
        );
    END IF;

    ROLLBACK TO setnull_test_start;
    DBMS_OUTPUT.PUT_LINE(
        'ROLLBACK completed: original GRADE and foreign keys restored.'
    );
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO setnull_test_start;
        DBMS_OUTPUT.PUT_LINE(
            'TEST NOT RUN: No grade with a dependent assessment was found.'
        );
        DBMS_OUTPUT.PUT_LINE('ROLLBACK completed.');
    WHEN OTHERS THEN
        ROLLBACK TO setnull_test_start;
        DBMS_OUTPUT.PUT_LINE('SET NULL TEST ERROR: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('ROLLBACK completed.');
END;
/

PROMPT
PROMPT === 3. NO ACTION (Oracle restrictive delete) ===
PROMPT Attempt to delete a REGION that is referenced by LOT records.
PROMPT

DECLARE
    v_region_id       REGION.REGION_ID%TYPE;
    v_child_count     NUMBER;
BEGIN
    SAVEPOINT noaction_test_start;

    SELECT MIN(r.REGION_ID)
    INTO v_region_id
    FROM REGION r
    WHERE EXISTS (
        SELECT 1
        FROM LOT l
        WHERE l.REGION_ID = r.REGION_ID
    );

    IF v_region_id IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(
            'TEST NOT RUN: No REGION with dependent LOT records was found.'
        );
    ELSE
        SELECT COUNT(*)
        INTO v_child_count
        FROM LOT
        WHERE REGION_ID = v_region_id;

        DBMS_OUTPUT.PUT_LINE('Test REGION_ID: ' || v_region_id);
        DBMS_OUTPUT.PUT_LINE(
            'Dependent LOT records: ' || v_child_count
        );

        BEGIN
            DELETE FROM REGION
            WHERE REGION_ID = v_region_id;

            DBMS_OUTPUT.PUT_LINE(
                'FAIL: REGION delete unexpectedly succeeded.'
            );
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -2292 THEN
                    DBMS_OUTPUT.PUT_LINE(
                        'EXPECTED ORACLE ERROR: ' || SQLERRM
                    );
                    DBMS_OUTPUT.PUT_LINE(
                        'PASS: NO ACTION prevented deletion of the parent.'
                    );
                ELSE
                    RAISE;
                END IF;
        END;
    END IF;

    ROLLBACK TO noaction_test_start;
    DBMS_OUTPUT.PUT_LINE(
        'ROLLBACK completed: no existing records were removed.'
    );
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO noaction_test_start;
        DBMS_OUTPUT.PUT_LINE('NO ACTION TEST ERROR: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('ROLLBACK completed.');
END;
/

PROMPT
PROMPT === Referential action test summary ===
PROMPT Expected: CASCADE removes dependent rows; SET NULL clears GRADE_ID;
PROMPT NO ACTION rejects parent deletion with ORA-02292.
PROMPT All tests are rolled back; this script issues no COMMIT.
PROMPT

COLUMN RUN_TIME FORMAT A25
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS RUN_TIME
FROM DUAL;

PROMPT
PROMPT === END OF REFERENTIAL ACTION TESTS ===
