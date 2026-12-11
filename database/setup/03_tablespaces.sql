-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 03 - Task 3: Configure tablespaces inside the PDB
-- Run as SYSDBA.
-- Safe to re-run: each tablespace is only created if it does not exist yet.
-- Datafiles are placed in the same folder as the PDB's SYSTEM datafile.

ALTER SESSION SET CONTAINER = wed_29506_rasana_coffee_db;
SET SERVEROUTPUT ON
SHOW CON_NAME

DECLARE
  v_file VARCHAR2(512);
  v_dir  VARCHAR2(512);
  v_pos  NUMBER;

  FUNCTION ts_exists(p_name VARCHAR2) RETURN BOOLEAN IS
    n NUMBER;
  BEGIN
    SELECT COUNT(*) INTO n FROM dba_tablespaces WHERE tablespace_name = p_name;
    RETURN n > 0;
  END;
BEGIN
  SELECT name INTO v_file
  FROM  (SELECT name FROM v$datafile ORDER BY file#)
  WHERE ROWNUM = 1;
  v_pos := GREATEST(INSTR(v_file, '\', -1), INSTR(v_file, '/', -1));
  v_dir := SUBSTR(v_file, 1, v_pos);

  IF NOT ts_exists('COFFEE_DATA') THEN
    EXECUTE IMMEDIATE 'CREATE TABLESPACE coffee_data DATAFILE ''' || v_dir
      || 'coffee_data01.dbf'' SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G';
    DBMS_OUTPUT.PUT_LINE('Tablespace COFFEE_DATA created.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Tablespace COFFEE_DATA already exists.');
  END IF;

  IF NOT ts_exists('COFFEE_IDX') THEN
    EXECUTE IMMEDIATE 'CREATE TABLESPACE coffee_idx DATAFILE ''' || v_dir
      || 'coffee_idx01.dbf'' SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';
    DBMS_OUTPUT.PUT_LINE('Tablespace COFFEE_IDX created.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Tablespace COFFEE_IDX already exists.');
  END IF;

  IF NOT ts_exists('COFFEE_TEMP') THEN
    EXECUTE IMMEDIATE 'CREATE TEMPORARY TABLESPACE coffee_temp TEMPFILE ''' || v_dir
      || 'coffee_temp01.dbf'' SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';
    DBMS_OUTPUT.PUT_LINE('Tablespace COFFEE_TEMP created.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('Tablespace COFFEE_TEMP already exists.');
  END IF;
END;
/

-- Defaults and quotas for the admin user
ALTER USER rasana_admin
  DEFAULT TABLESPACE coffee_data
  TEMPORARY TABLESPACE coffee_temp
  QUOTA UNLIMITED ON coffee_data
  QUOTA UNLIMITED ON coffee_idx;
