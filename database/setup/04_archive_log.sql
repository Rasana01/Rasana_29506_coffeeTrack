-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 04 - Task 4: Archive logging
-- Run as SYSDBA in CDB$ROOT (NOT inside the PDB).

-- Why archive logging cannot be enabled for a single PDB: all PDBs in a CDB
-- share one set of redo logs and one control file, and those belong to the
-- CDB (root). ARCHIVELOG is therefore a CDB-wide setting. Changing it needs
-- SYSDBA access and a restart of the whole CDB (mount state), which would
-- affect every PDB at once, so it cannot be set per PDB.

ALTER SESSION SET CONTAINER = CDB$ROOT;

-- Check the current mode (safe on the shared lab server)
ARCHIVE LOG LIST;
SELECT name, log_mode FROM v$database;

-- ------------------------------------------------------------
-- LOCAL INSTALLATION ONLY - do NOT run on the shared lab server
-- (These steps were run on my own local Oracle 21c XE on 2026-11-29;
--  result: Archive Mode / ARCHIVELOG. See screenshots/05_archive_enabled.png)
-- ------------------------------------------------------------
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;
-- ALTER PLUGGABLE DATABASE wed_29506_rasana_coffee_db SAVE STATE;
-- ARCHIVE LOG LIST;
-- SELECT log_mode FROM v$database;
