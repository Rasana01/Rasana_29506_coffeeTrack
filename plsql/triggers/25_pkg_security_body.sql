-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 25 - Phase VI Tasks 3-4: PACKAGE BODY pkg_security
-- HOW A DENIED ATTEMPT STILL REACHES THE AUDIT LOG:
--   log_attempt is an AUTONOMOUS_TRANSACTION. It runs in its own transaction and commits
--   by itself. The DML that caused the error is rolled back, but the audit row was already
--   committed in the separate transaction, so it stays.
-- FAIL CLOSED: if the audit row cannot be written, the change is refused too (-20903),
--   so there is never an unaudited change.
-- The user name comes from SYS_CONTEXT('USERENV','SESSION_USER'): it is set by the
-- database at login and cannot be changed by the application or the user.

CREATE OR REPLACE PACKAGE BODY pkg_security AS

  PROCEDURE log_attempt (
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2,
    p_result     IN VARCHAR2,
    p_reason     IN VARCHAR2,
    p_rows       IN NUMBER   DEFAULT NULL,
    p_message    IN VARCHAR2 DEFAULT NULL
  ) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO audit_log
      (db_user, os_user, host, table_name, operation, result, reason,
       effective_date, simulated, rows_affected, message)
    VALUES
      (SYS_CONTEXT('USERENV','SESSION_USER'),
       SYS_CONTEXT('USERENV','OS_USER'),
       SYS_CONTEXT('USERENV','HOST'),
       UPPER(p_table_name), UPPER(p_operation), p_result, p_reason,
       TRUNC(pkg_test_clock.get_date), pkg_test_clock.is_simulated,
       p_rows, SUBSTR(p_message, 1, 500));
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE_APPLICATION_ERROR(c_err_audit,
        'Change refused: the audit log could not be written (' || SQLERRM || ').');
  END log_attempt;

  FUNCTION allowed_reason RETURN VARCHAR2 IS
  BEGIN
    RETURN 'Weekend that is not a public holiday';
  END allowed_reason;

  PROCEDURE enforce (
    p_table_name  IN VARCHAR2,
    p_operation   IN VARCHAR2,
    p_log_allowed IN BOOLEAN DEFAULT TRUE
  ) IS
    v_today  DATE := TRUNC(pkg_test_clock.get_date);
    v_status VARCHAR2(10);
    v_when   VARCHAR2(40);
    v_msg    VARCHAR2(500);
  BEGIN
    v_status := fn_day_status(v_today);
    v_when   := TO_CHAR(v_today, 'FMDay DD-Mon-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH');

    IF v_status = 'WEEKDAY' THEN
      v_msg := 'DENIED: ' || UPPER(p_operation) || ' on ' || UPPER(p_table_name)
            || ' is not allowed on weekdays (Monday to Friday). Today is ' || v_when
            || '. Changes are allowed on weekends that are not public holidays.';
      log_attempt(p_table_name, p_operation, 'DENIED', 'Weekday', NULL, v_msg);
      RAISE_APPLICATION_ERROR(c_err_weekday, v_msg);

    ELSIF v_status = 'HOLIDAY' THEN
      v_msg := 'DENIED: ' || UPPER(p_operation) || ' on ' || UPPER(p_table_name)
            || ' is not allowed on public holidays. ' || v_when || ' is '
            || fn_holiday_name(v_today) || '.';
      log_attempt(p_table_name, p_operation, 'DENIED', 'Public holiday: ' || fn_holiday_name(v_today), NULL, v_msg);
      RAISE_APPLICATION_ERROR(c_err_holiday, v_msg);

    ELSIF p_log_allowed THEN
      log_attempt(p_table_name, p_operation, 'ALLOWED', allowed_reason, NULL,
                  'ALLOWED: ' || UPPER(p_operation) || ' on ' || UPPER(p_table_name) || ' on ' || v_when || '.');
    END IF;
  END enforce;

END pkg_security;
/
SHOW ERRORS PACKAGE BODY pkg_security
