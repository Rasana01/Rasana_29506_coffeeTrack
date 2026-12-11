-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 22 - Phase VI: PACKAGE pkg_test_clock  (the "clock" used by the rule)
-- The rule depends on today's date. To test weekends and holidays on a normal weekday,
-- the ADMIN can set a TEST_DATE that every session then uses instead of SYSDATE.
-- Safety: (1) only RASANA_ADMIN can run set_test_date (no EXECUTE is granted to anyone else),
-- (2) the test date EXPIRES after p_minutes (default 60), so it cannot stay on by accident,
-- (3) every audit row records effective_date and simulated = 'Y', so a simulated test is
-- always visible in the log.
-- The change is committed in an AUTONOMOUS transaction so other sessions see it at once.

CREATE OR REPLACE PACKAGE pkg_test_clock AS
  PROCEDURE set_test_date (p_date IN DATE, p_minutes IN PLS_INTEGER DEFAULT 60);
  PROCEDURE clear_test_date;
  FUNCTION  get_date RETURN DATE;          -- the date the rule uses (test date or SYSDATE)
  FUNCTION  is_simulated RETURN VARCHAR2;  -- 'Y' when a non-expired test date is active
END pkg_test_clock;
/
SHOW ERRORS PACKAGE pkg_test_clock

CREATE OR REPLACE PACKAGE BODY pkg_test_clock AS
  gc_key CONSTANT app_config.config_key%TYPE := 'TEST_DATE';

  PROCEDURE set_test_date (p_date IN DATE, p_minutes IN PLS_INTEGER DEFAULT 60) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    IF p_date IS NULL OR p_minutes IS NULL OR p_minutes < 1 THEN
      RAISE_APPLICATION_ERROR(-20008, 'A test date and a positive number of minutes are required.');
    END IF;
    MERGE INTO app_config c
    USING (SELECT gc_key AS k FROM dual) s
    ON (c.config_key = s.k)
    WHEN MATCHED THEN UPDATE SET c.config_date = TRUNC(p_date),
         c.expires_at = SYSTIMESTAMP + NUMTODSINTERVAL(p_minutes, 'MINUTE'),
         c.set_by = SYS_CONTEXT('USERENV','SESSION_USER'), c.set_at = SYSTIMESTAMP
    WHEN NOT MATCHED THEN INSERT (config_key, config_date, expires_at, set_by)
         VALUES (gc_key, TRUNC(p_date), SYSTIMESTAMP + NUMTODSINTERVAL(p_minutes, 'MINUTE'),
                 SYS_CONTEXT('USERENV','SESSION_USER'));
    COMMIT;
  END set_test_date;

  PROCEDURE clear_test_date IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    DELETE FROM app_config WHERE config_key = gc_key;
    COMMIT;
  END clear_test_date;

  FUNCTION get_date RETURN DATE IS
    v_date DATE;
  BEGIN
    SELECT c.config_date INTO v_date
    FROM   app_config c
    WHERE  c.config_key = gc_key AND c.expires_at > SYSTIMESTAMP;
    RETURN v_date;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN SYSDATE;
  END get_date;

  FUNCTION is_simulated RETURN VARCHAR2 IS
    v_n PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_n FROM app_config c
    WHERE  c.config_key = gc_key AND c.expires_at > SYSTIMESTAMP;
    RETURN CASE WHEN v_n > 0 THEN 'Y' ELSE 'N' END;
  END is_simulated;
END pkg_test_clock;
/
SHOW ERRORS PACKAGE BODY pkg_test_clock
