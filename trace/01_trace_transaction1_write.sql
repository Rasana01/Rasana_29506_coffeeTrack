-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Trace 01 - Phase VI Task 5: SQL TRACE of TRANSACTION 1 (a WRITE transaction)
-- Transaction 1 = register one cupping assessment (proc_register_assessment) on a simulated
-- Saturday: it fires the compound trigger, the simple triggers and the autonomous audit
-- writes. It is rolled back at the end, so no data is left behind.
-- Run from the repository root as RASANA_ADMIN:  @trace/01_trace_transaction1_write.sql
-- Then format the trace file with TKPROF (see trace/README.md).
SET SERVEROUTPUT ON FEEDBACK ON VERIFY OFF LINESIZE 200
SHOW USER
SHOW CON_NAME
COLUMN cb_id NEW_VALUE v_cb NOPRINT
SELECT MIN(cert_body_id) AS cb_id FROM certification_body;
VARIABLE lotid NUMBER
VARIABLE aid NUMBER
VARIABLE tot NUMBER
VARIABLE gr VARCHAR2(60)
VARIABLE al VARCHAR2(5)

-- preparation (NOT traced): simulated Saturday and one new lot
EXEC pkg_test_clock.set_test_date(DATE '2026-12-12', 30)
INSERT INTO lot (region_id, species_id, number_of_bags, lot_number)
VALUES ((SELECT MIN(region_id) FROM region), (SELECT MIN(species_id) FROM species), 1, 'P6-TRACE-LOT')
RETURNING lot_id INTO :lotid;
COMMIT;

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'TXN1_WRITE';
ALTER SESSION SET EVENTS '10046 trace name context forever, level 12';

-- ===== TRANSACTION 1 (traced) =====
EXEC proc_register_assessment(:lotid, &v_cb, DATE '2026-12-12', NULL, SYS.ODCINUMBERLIST(8,8,8,8,8,8,8,8,8,8), :aid, :tot, :gr, :al);
UPDATE cupping_assessment SET moisture_pct = 0.1 WHERE assessment_id = :aid;
ROLLBACK;
-- ===== end of transaction 1 =====

ALTER SESSION SET EVENTS '10046 trace name context off';

-- cleanup (NOT traced): remove the temporary lot, then switch the test clock off
DELETE FROM lot WHERE lot_id = :lotid;
COMMIT;
EXEC pkg_test_clock.clear_test_date
PROMPT Trace file of transaction 1 (copy this path for TKPROF):
COLUMN value FORMAT A110
SELECT value FROM v$diag_info WHERE name = 'Default Trace File';
