-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Trace 02 - Phase VI Task 5: SQL TRACE of TRANSACTION 2 (a READ transaction)
-- Transaction 2 = analytics query 05 (lots furthest below their country average): one
-- large SELECT with window functions over all lots. Nothing is changed.
-- Run from the repository root as RASANA_ADMIN:  @trace/02_trace_transaction2_read.sql
SET SERVEROUTPUT ON VERIFY OFF
SHOW USER
SHOW CON_NAME
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'TXN2_READ';
ALTER SESSION SET EVENTS '10046 trace name context forever, level 12';

-- ===== TRANSACTION 2 (traced) =====
@plsql/analytics/05_avg_over_lots_below_country_average.sql
-- ===== end of transaction 2 =====

ALTER SESSION SET EVENTS '10046 trace name context off';
PROMPT Trace file of transaction 2 (copy this path for TKPROF):
COLUMN value FORMAT A110
SELECT value FROM v$diag_info WHERE name = 'Default Trace File';
