-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- 10b_validation_orphans_constraints.sql
-- Parts B and C of 10_validation.sql on their own: orphan check for the 17 foreign keys and constraint status.
-- Run as RASANA_ADMIN. Read-only.

SET LINESIZE 200 PAGESIZE 100
CL SCR
SHOW USER
SHOW CON_NAME
COL table_name FORMAT A22
COL why FORMAT A52
COL foreign_key FORMAT A28
COL check_name FORMAT A62
COL result FORMAT A6
COL assessment_id FORMAT 99999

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

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
