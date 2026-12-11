-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- 10a_validation_counts.sql
-- Part A of 10_validation.sql on its own (one clean screen for the screenshot): row counts, staging versus tables.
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

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
