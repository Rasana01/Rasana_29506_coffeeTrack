-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 24 - Phase VI Tasks 3-4: PACKAGE pkg_security (specification)
-- One place that applies the business rule and writes the audit log.
-- Triggers only call enforce(); they contain no rule logic of their own.

CREATE OR REPLACE PACKAGE pkg_security AS
  -- Error codes raised to the user
  c_err_weekday  CONSTANT PLS_INTEGER := -20901;  -- change attempted on a weekday
  c_err_holiday  CONSTANT PLS_INTEGER := -20902;  -- change attempted on a public holiday
  c_err_audit    CONSTANT PLS_INTEGER := -20903;  -- audit write failed (fail closed)

  -- Writes ONE audit row in an autonomous transaction (survives a ROLLBACK of the caller).
  PROCEDURE log_attempt (
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2,
    p_result     IN VARCHAR2,
    p_reason     IN VARCHAR2,
    p_rows       IN NUMBER   DEFAULT NULL,
    p_message    IN VARCHAR2 DEFAULT NULL
  );

  -- Checks the rule for today (or the test date). DENIED: logs and raises -20901/-20902.
  -- ALLOWED: logs (unless p_log_allowed = FALSE) and returns normally.
  PROCEDURE enforce (
    p_table_name  IN VARCHAR2,
    p_operation   IN VARCHAR2,
    p_log_allowed IN BOOLEAN DEFAULT TRUE
  );

  FUNCTION allowed_reason RETURN VARCHAR2;
END pkg_security;
/
SHOW ERRORS PACKAGE pkg_security
