-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 02 - Task 2: Create the PDB admin user
-- Run as SYSDBA. Password = first name (lab-only convention; never do this on a real system).
-- Safe to re-run: the user is only created if it does not exist yet.

ALTER SESSION SET CONTAINER = wed_29506_rasana_coffee_db;
SET SERVEROUTPUT ON
SHOW CON_NAME

SET DEFINE ON
SET VERIFY OFF
ACCEPT admin_pw CHAR PROMPT 'Choose a password for RASANA_ADMIN (not stored anywhere): ' HIDE
DECLARE
  n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM dba_users WHERE username = 'RASANA_ADMIN';
  IF n = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER rasana_admin IDENTIFIED BY "&admin_pw"';
    DBMS_OUTPUT.PUT_LINE('User RASANA_ADMIN created.');
  ELSE
    DBMS_OUTPUT.PUT_LINE('User RASANA_ADMIN already exists - not created again.');
  END IF;
END;
/

GRANT DBA TO rasana_admin;
GRANT CREATE SESSION TO rasana_admin;

-- Default/temp tablespaces and quotas are assigned in 03_tablespaces.sql
-- (the tablespaces must exist first).

-- Connect as the new user and confirm (take the screenshot here):
-- CONNECT rasana_admin/<your_password>@//localhost:1521/wed_29506_rasana_coffee_db
-- SHOW USER
-- SHOW CON_NAME
-- SELECT SYSDATE FROM dual;
