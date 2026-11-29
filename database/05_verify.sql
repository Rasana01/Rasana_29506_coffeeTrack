-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 05 - Tasks 5 and 6: EM Express port and verification
-- Run as SYSDBA unless noted.

-- ---------- Task 5: EM Express HTTPS port (55 + last two digits of 29506 = 5506)
-- For a per-PDB port, the CDB-level port must be 0 first (run in CDB$ROOT):
-- ALTER SESSION SET CONTAINER = CDB$ROOT;
-- EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(0);
ALTER SESSION SET CONTAINER = wed_29506_rasana_coffee_db;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5506);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT AS https_port FROM dual;
-- Then browse to https://localhost:5506/em and log in as rasana_admin
-- (leave the Container Name box empty).

-- ---------- Task 6: Verification
SET LINESIZE 200 PAGESIZE 100
COL name FORMAT A30
COL tablespace_name FORMAT A15
COL username FORMAT A15
COL default_tablespace FORMAT A18
COL temporary_tablespace FORMAT A18
COL file_name FORMAT A60

-- 1. PDB exists and is open (run in CDB$ROOT to see it as a PDB)
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT name, open_mode FROM v$pdbs WHERE name = UPPER('wed_29506_rasana_coffee_db');
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- 2. Admin user's default and temporary tablespaces
ALTER SESSION SET CONTAINER = wed_29506_rasana_coffee_db;
SHOW CON_NAME;
SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users WHERE username = 'RASANA_ADMIN';

-- 3. Tablespaces: size, autoextend, max size
SELECT tablespace_name, file_name, bytes/1024/1024 AS size_mb,
       autoextensible, maxbytes/1024/1024 AS max_mb
FROM   dba_data_files
WHERE  tablespace_name IN ('COFFEE_DATA','COFFEE_IDX')
UNION ALL
SELECT tablespace_name, file_name, bytes/1024/1024,
       autoextensible, maxbytes/1024/1024
FROM   dba_temp_files
WHERE  tablespace_name = 'COFFEE_TEMP';

-- 4. Archive log mode
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT name, log_mode FROM v$database;
