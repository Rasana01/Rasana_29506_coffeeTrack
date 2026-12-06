-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 10 - Phase IV Task 10: Validate the loaded data
-- Run as RASANA_ADMIN after 07_load_tables.sql.
-- A. Row counts: staging versus tables, with the reason for every difference.
-- B. No orphans: every child row finds its parent (17 foreign keys).
-- C. Constraints: all ENABLED and VALIDATED.
-- D. Business checks: one assessment per lot, ten scores per assessment, alerts, grades, totals.
-- Joins, GROUP BY and subquery tests are in queries/01_joins_groupby_subqueries.sql.
-- Read-only: this script changes no data.

SET LINESIZE 220 PAGESIZE 100
SHOW USER
SHOW CON_NAME
COL table_name FORMAT A22
COL why FORMAT A52
COL foreign_key FORMAT A28
COL check_name FORMAT A62
COL result FORMAT A6

PROMPT
PROMPT === A. Row counts: staging (raw) versus the 18 tables ===
SELECT table_name, source_rows, table_rows, diff,
       CASE WHEN diff = 0 THEN 'no difference' ELSE why END AS why
FROM (
SELECT 'LOT' AS table_name, (SELECT COUNT(*) FROM stg_coffee_raw) AS source_rows, (SELECT COUNT(*) FROM lot) AS table_rows,
       (SELECT COUNT(*) FROM stg_coffee_raw) - (SELECT COUNT(*) FROM lot) AS diff, 'one lot per raw row' AS why FROM dual
UNION ALL
SELECT 'CUPPING_ASSESSMENT' AS table_name, (SELECT COUNT(*) FROM stg_coffee_raw) AS source_rows, (SELECT COUNT(*) FROM cupping_assessment) AS table_rows,
       (SELECT COUNT(*) FROM stg_coffee_raw) - (SELECT COUNT(*) FROM cupping_assessment) AS diff, 'one assessment per raw row' AS why FROM dual
UNION ALL
SELECT 'ASSESSMENT_SCORE' AS table_name, (SELECT COUNT(*) * 10 FROM stg_coffee_raw) AS source_rows, (SELECT COUNT(*) FROM assessment_score) AS table_rows,
       (SELECT COUNT(*) * 10 FROM stg_coffee_raw) - (SELECT COUNT(*) FROM assessment_score) AS diff, 'ten scores per raw row' AS why FROM dual
UNION ALL
SELECT 'COUNTRY' AS table_name, (SELECT COUNT(DISTINCT NVL(country_of_origin,'Unspecified')) FROM stg_coffee_raw) AS source_rows, (SELECT COUNT(*) FROM country) AS table_rows,
       (SELECT COUNT(DISTINCT NVL(country_of_origin,'Unspecified')) FROM stg_coffee_raw) - (SELECT COUNT(*) FROM country) AS diff, 'step 4: three United States labels merged' AS why FROM dual
UNION ALL
SELECT 'REGION' AS table_name, (SELECT COUNT(*) FROM (SELECT DISTINCT NVL(country_of_origin,'Unspecified'), NVL(region,'Unspecified') FROM stg_coffee_raw)) AS source_rows, (SELECT COUNT(*) FROM region) AS table_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT NVL(country_of_origin,'Unspecified'), NVL(region,'Unspecified') FROM stg_coffee_raw)) - (SELECT COUNT(*) FROM region) AS diff, 'steps 3,4,7: placeholders, US labels, name variants' AS why FROM dual
UNION ALL
SELECT 'SPECIES' AS table_name, (SELECT COUNT(DISTINCT species) FROM stg_coffee_raw) AS source_rows, (SELECT COUNT(*) FROM species) AS table_rows,
       (SELECT COUNT(DISTINCT species) FROM stg_coffee_raw) - (SELECT COUNT(*) FROM species) AS diff, 'no change' AS why FROM dual
UNION ALL
SELECT 'FARM' AS table_name, (SELECT COUNT(DISTINCT farm_name) FROM stg_coffee_raw WHERE farm_name IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM farm) AS table_rows,
       (SELECT COUNT(DISTINCT farm_name) FROM stg_coffee_raw WHERE farm_name IS NOT NULL) - (SELECT COUNT(*) FROM farm) AS diff, 'steps 2,3,7: trim, placeholders, name variants' AS why FROM dual
UNION ALL
SELECT 'OWNER' AS table_name, (SELECT COUNT(DISTINCT owner) FROM stg_coffee_raw WHERE owner IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM owner) AS table_rows,
       (SELECT COUNT(DISTINCT owner) FROM stg_coffee_raw WHERE owner IS NOT NULL) - (SELECT COUNT(*) FROM owner) AS diff, 'steps 2,3,7' AS why FROM dual
UNION ALL
SELECT 'PRODUCER' AS table_name, (SELECT COUNT(DISTINCT producer) FROM stg_coffee_raw WHERE producer IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM producer) AS table_rows,
       (SELECT COUNT(DISTINCT producer) FROM stg_coffee_raw WHERE producer IS NOT NULL) - (SELECT COUNT(*) FROM producer) AS diff, 'steps 2,3,7: case, accent, spacing and spelling variants merged' AS why FROM dual
UNION ALL
SELECT 'MILL' AS table_name, (SELECT COUNT(DISTINCT mill) FROM stg_coffee_raw WHERE mill IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM mill) AS table_rows,
       (SELECT COUNT(DISTINCT mill) FROM stg_coffee_raw WHERE mill IS NOT NULL) - (SELECT COUNT(*) FROM mill) AS diff, 'steps 2,3,7' AS why FROM dual
UNION ALL
SELECT 'COMPANY' AS table_name, (SELECT COUNT(DISTINCT company) FROM stg_coffee_raw WHERE company IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM company) AS table_rows,
       (SELECT COUNT(DISTINCT company) FROM stg_coffee_raw WHERE company IS NOT NULL) - (SELECT COUNT(*) FROM company) AS diff, 'steps 2,3,7' AS why FROM dual
UNION ALL
SELECT 'VARIETY' AS table_name, (SELECT COUNT(DISTINCT variety) FROM stg_coffee_raw WHERE variety IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM variety) AS table_rows,
       (SELECT COUNT(DISTINCT variety) FROM stg_coffee_raw WHERE variety IS NOT NULL) - (SELECT COUNT(*) FROM variety) AS diff, 'steps 2,3' AS why FROM dual
UNION ALL
SELECT 'PROCESSING_METHOD' AS table_name, (SELECT COUNT(DISTINCT processing_method) FROM stg_coffee_raw WHERE processing_method IS NOT NULL) AS source_rows, (SELECT COUNT(*) FROM processing_method) AS table_rows,
       (SELECT COUNT(DISTINCT processing_method) FROM stg_coffee_raw WHERE processing_method IS NOT NULL) - (SELECT COUNT(*) FROM processing_method) AS diff, 'no change' AS why FROM dual
UNION ALL
SELECT 'CERTIFICATION_BODY' AS table_name, (SELECT COUNT(*) FROM (SELECT DISTINCT certification_body, certification_address, certification_contact FROM stg_coffee_raw WHERE certification_body IS NOT NULL)) AS source_rows, (SELECT COUNT(*) FROM certification_body) AS table_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT certification_body, certification_address, certification_contact FROM stg_coffee_raw WHERE certification_body IS NOT NULL)) - (SELECT COUNT(*) FROM certification_body) AS diff, 'step 1,2: line-break marker removed' AS why FROM dual
);

PROMPT
PROMPT === B. Orphan check: child rows without a parent (every value must be 0) ===
SELECT foreign_key, orphan_rows, CASE WHEN orphan_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM (
SELECT 'fk_region_country' AS foreign_key, COUNT(*) AS orphan_rows FROM region c WHERE NOT EXISTS (SELECT 1 FROM country p WHERE p.country_id = c.country_id)
UNION ALL SELECT 'fk_lot_region' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE NOT EXISTS (SELECT 1 FROM region p WHERE p.region_id = c.region_id)
UNION ALL SELECT 'fk_lot_species' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE NOT EXISTS (SELECT 1 FROM species p WHERE p.species_id = c.species_id)
UNION ALL SELECT 'fk_lot_farm' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.farm_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM farm p WHERE p.farm_id = c.farm_id)
UNION ALL SELECT 'fk_lot_owner' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.owner_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM owner p WHERE p.owner_id = c.owner_id)
UNION ALL SELECT 'fk_lot_producer' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.producer_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM producer p WHERE p.producer_id = c.producer_id)
UNION ALL SELECT 'fk_lot_mill' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.mill_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM mill p WHERE p.mill_id = c.mill_id)
UNION ALL SELECT 'fk_lot_company' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.company_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company p WHERE p.company_id = c.company_id)
UNION ALL SELECT 'fk_lot_variety' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.variety_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM variety p WHERE p.variety_id = c.variety_id)
UNION ALL SELECT 'fk_lot_processing_method' AS foreign_key, COUNT(*) AS orphan_rows FROM lot c WHERE c.process_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM processing_method p WHERE p.process_id = c.process_id)
UNION ALL SELECT 'fk_assessment_lot' AS foreign_key, COUNT(*) AS orphan_rows FROM cupping_assessment c WHERE NOT EXISTS (SELECT 1 FROM lot p WHERE p.lot_id = c.lot_id)
UNION ALL SELECT 'fk_assessment_cert_body' AS foreign_key, COUNT(*) AS orphan_rows FROM cupping_assessment c WHERE NOT EXISTS (SELECT 1 FROM certification_body p WHERE p.cert_body_id = c.cert_body_id)
UNION ALL SELECT 'fk_assessment_grade' AS foreign_key, COUNT(*) AS orphan_rows FROM cupping_assessment c WHERE c.grade_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM grade p WHERE p.grade_id = c.grade_id)
UNION ALL SELECT 'fk_assessment_cupper' AS foreign_key, COUNT(*) AS orphan_rows FROM cupping_assessment c WHERE c.cupper_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM cupper p WHERE p.cupper_id = c.cupper_id)
UNION ALL SELECT 'fk_score_assessment' AS foreign_key, COUNT(*) AS orphan_rows FROM assessment_score c WHERE NOT EXISTS (SELECT 1 FROM cupping_assessment p WHERE p.assessment_id = c.assessment_id)
UNION ALL SELECT 'fk_score_attribute' AS foreign_key, COUNT(*) AS orphan_rows FROM assessment_score c WHERE NOT EXISTS (SELECT 1 FROM score_attribute p WHERE p.attribute_id = c.attribute_id)
UNION ALL SELECT 'fk_alert_assessment' AS foreign_key, COUNT(*) AS orphan_rows FROM quality_alert c WHERE NOT EXISTS (SELECT 1 FROM cupping_assessment p WHERE p.assessment_id = c.assessment_id)
);

PROMPT
PROMPT === C. Constraints in the 18 design tables: status and validation ===
SELECT constraint_type, status, validated, COUNT(*) AS total
FROM   user_constraints
WHERE  table_name NOT IN ('CLEAN_LOG')
GROUP  BY constraint_type, status, validated
ORDER  BY constraint_type;

SELECT 'constraints not ENABLED and VALIDATED (must be 0)' AS check_name,
       COUNT(*) AS problems, CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM   user_constraints
WHERE  table_name NOT IN ('CLEAN_LOG') AND (status <> 'ENABLED' OR validated <> 'VALIDATED');

PROMPT
PROMPT === D. Business checks (problems must be 0 unless stated) ===
SELECT check_name, problems, CASE WHEN problems = 0 THEN 'PASS' ELSE 'FAIL' END AS result FROM (
  SELECT 'lots without an assessment' AS check_name, COUNT(*) AS problems
  FROM lot l WHERE NOT EXISTS (SELECT 1 FROM cupping_assessment a WHERE a.lot_id = l.lot_id)
  UNION ALL
  SELECT 'assessments without exactly 10 scores', COUNT(*) FROM (
    SELECT assessment_id FROM assessment_score GROUP BY assessment_id HAVING COUNT(*) <> 10)
  UNION ALL
  SELECT 'assessments with no scores at all', COUNT(*)
  FROM cupping_assessment a WHERE NOT EXISTS (SELECT 1 FROM assessment_score s WHERE s.assessment_id = a.assessment_id)
  UNION ALL
  SELECT 'assessments whose grade does not match the total points', COUNT(*)
  FROM cupping_assessment a JOIN grade g ON g.grade_id = a.grade_id
  WHERE  a.total_cup_points < g.min_total_points
     OR  EXISTS (SELECT 1 FROM grade g2 WHERE g2.min_total_points > g.min_total_points AND g2.min_total_points <= a.total_cup_points)
  UNION ALL
  SELECT 'alerts missing for lots below 80 points', COUNT(*)
  FROM cupping_assessment a
  WHERE a.total_cup_points < 80 AND NOT EXISTS (SELECT 1 FROM quality_alert q WHERE q.assessment_id = a.assessment_id)
  UNION ALL
  SELECT 'alerts raised for lots of 80 points or more', COUNT(*)
  FROM quality_alert q JOIN cupping_assessment a ON a.assessment_id = q.assessment_id WHERE a.total_cup_points >= 80
  UNION ALL
  SELECT 'lot ids that differ from assessment ids', COUNT(*) FROM cupping_assessment WHERE lot_id <> assessment_id
);

PROMPT
PROMPT === Known source difference: total points versus the sum of the ten scores (tolerance 0.02) ===
SELECT COUNT(*) AS assessments_total_differs_from_sum_by_more_than_0_02
FROM  (SELECT a.assessment_id, a.total_cup_points, SUM(s.score_value) AS score_sum
       FROM   cupping_assessment a JOIN assessment_score s ON s.assessment_id = a.assessment_id
       GROUP  BY a.assessment_id, a.total_cup_points)
WHERE ABS(total_cup_points - score_sum) > 0.02;

COL assessment_id FORMAT 99999
SELECT a.assessment_id, a.total_cup_points, SUM(s.score_value) AS score_sum,
       ABS(a.total_cup_points - SUM(s.score_value)) AS difference
FROM   cupping_assessment a JOIN assessment_score s ON s.assessment_id = a.assessment_id
GROUP  BY a.assessment_id, a.total_cup_points
HAVING ABS(a.total_cup_points - SUM(s.score_value)) > 0.02
ORDER  BY a.assessment_id;

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
