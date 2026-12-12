-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 00 - Phase V: install everything in the right order.
-- Run from the repository root, connected as RASANA_ADMIN:
--   sqlplus rasana_admin/<your_password>@//localhost:1521/wed_29506_rasana_coffee_db
--   SQL> @plsql/00_run_all.sql
-- Paths are relative to the repository root, so run it from there.
-- Order: the spec first (constants/exceptions), then functions, then procedures,
-- the package body last, then the compile check.

SET ECHO OFF FEEDBACK ON SERVEROUTPUT ON
@plsql/packages/01_pkg_coffee_quality_spec.sql
@plsql/functions/02_fn_quality_threshold.sql
@plsql/functions/03_fn_get_grade_id.sql
@plsql/functions/04_fn_total_points.sql
@plsql/functions/05_fn_lot_weight_kg.sql
@plsql/functions/06_fn_validate_scores.sql
@plsql/procedures/07_proc_sync_alert.sql
@plsql/procedures/08_proc_register_assessment.sql
@plsql/procedures/09_proc_correct_score.sql
@plsql/procedures/10_proc_review_alert.sql
@plsql/procedures/11_proc_ship_bags.sql
@plsql/packages/12_pkg_coffee_quality_body.sql
@plsql/13_verify_compilation.sql
