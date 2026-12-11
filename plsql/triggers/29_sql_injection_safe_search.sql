-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 29 - Phase VI Task 6: SQL injection protection
-- proc_search_lots shows the SAFE way to build a search with user input:
--   * the search text is passed as a BIND VARIABLE, never concatenated, so it is always
--     data and can never change the SQL statement;
--   * the sort column is chosen from a WHITELIST (a CASE on fixed values), and only then
--     validated with DBMS_ASSERT.SIMPLE_SQL_NAME before being placed in the statement;
--   * the row limit is a number.
-- The unsafe version used for the demo is created and dropped inside the test script
-- (tests/phase6/05_test_sql_injection.sql) and is never granted to anyone.
-- The rest of the project (Phase V and VI) contains no concatenated dynamic SQL.

CREATE OR REPLACE PROCEDURE proc_search_lots (
  p_text     IN  VARCHAR2,
  p_order_by IN  VARCHAR2 DEFAULT 'LOT_ID',
  p_cursor   OUT SYS_REFCURSOR
) IS
  v_col VARCHAR2(30);
BEGIN
  v_col := CASE UPPER(TRIM(p_order_by))
             WHEN 'LOT_ID' THEN 'LOT_ID'
             WHEN 'LOT_NUMBER' THEN 'LOT_NUMBER'
             ELSE NULL
           END;
  IF v_col IS NULL THEN
    RAISE_APPLICATION_ERROR(-20910, 'Invalid sort column. Allowed: LOT_ID, LOT_NUMBER.');
  END IF;
  v_col := DBMS_ASSERT.SIMPLE_SQL_NAME(v_col);

  OPEN p_cursor FOR
    'SELECT lot_id, lot_number FROM lot WHERE lot_number = :1 ORDER BY ' || v_col
    USING p_text;
END proc_search_lots;
/
SHOW ERRORS PROCEDURE proc_search_lots

BEGIN
  EXECUTE IMMEDIATE 'GRANT EXECUTE ON proc_search_lots TO role_cupper';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
