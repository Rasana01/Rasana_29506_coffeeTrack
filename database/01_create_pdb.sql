-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 01 - Task 1: Create and open the pluggable database
-- Run as SYSDBA in the root container (CDB$ROOT).
-- PDB name: wed_29506_rasana_coffee_db (26 chars, limit is 30)
-- Safe to re-run: the PDB is only created if it does not exist yet.
-- Datafile folders are worked out from the seed PDB, so no path needs editing.

SET SERVEROUTPUT ON
SHOW CON_NAME

DECLARE
  c_pdb      CONSTANT VARCHAR2(30) := 'WED_29506_RASANA_COFFEE_DB';
  v_mode     VARCHAR2(20);
  v_file     VARCHAR2(512);
  v_seed_dir VARCHAR2(512);
  v_new_dir  VARCHAR2(512);
  v_pos      NUMBER;
BEGIN
  BEGIN
    SELECT open_mode INTO v_mode FROM v$pdbs WHERE name = c_pdb;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN v_mode := NULL;
  END;

  IF v_mode IS NULL THEN
    SELECT f.name INTO v_file
    FROM   v$datafile f JOIN v$pdbs p ON p.con_id = f.con_id
    WHERE  p.name = 'PDB$SEED' AND ROWNUM = 1;
    v_pos      := GREATEST(INSTR(v_file, '\', -1), INSTR(v_file, '/', -1));
    v_seed_dir := SUBSTR(v_file, 1, v_pos);
    v_new_dir  := REGEXP_REPLACE(v_seed_dir, 'pdbseed', c_pdb, 1, 1, 'i');

    EXECUTE IMMEDIATE 'CREATE PLUGGABLE DATABASE ' || c_pdb
      || ' ADMIN USER pdbseed_admin IDENTIFIED BY "Temp#Admin2026"'
      || ' FILE_NAME_CONVERT = (''' || v_seed_dir || ''', ''' || v_new_dir || ''')';
    v_mode := 'MOUNTED';
    DBMS_OUTPUT.PUT_LINE('PDB ' || c_pdb || ' created.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('PDB ' || c_pdb || ' already exists - not created again.');
  END IF;

  IF v_mode = 'MOUNTED' THEN
    EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE ' || c_pdb || ' OPEN';
  END IF;

  -- Save state so the PDB opens automatically after a CDB restart
  EXECUTE IMMEDIATE 'ALTER PLUGGABLE DATABASE ' || c_pdb || ' SAVE STATE';
END;
/

SELECT name, open_mode FROM v$pdbs WHERE name = 'WED_29506_RASANA_COFFEE_DB';
