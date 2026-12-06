-- ============================================================
-- Phase IV - Task 6: Create and test views
-- Project: CoffeeTrack
-- Student ID: 29506
-- Schema: RASANA_ADMIN
-- PDB: WED_29506_RASANA_COFFEE_DB
--
-- Views:
-- 1. VW_COFFEE_LOT_REPORT   - multi-table reporting join
-- 2. VW_COFFEE_SCORE_SUMMARY - GROUP BY summary
-- 3. VW_COFFEE_LOT_READONLY - protected read-only view
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 200
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON

PROMPT === Phase IV - Task 6: Create CoffeeTrack views ===
SHOW USER
SHOW CON_NAME

-- ------------------------------------------------------------
-- VIEW 1: Multi-table reporting view
-- Combines lot details with region, country, species and
-- optional farm, producer, mill, variety and processing method.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW VW_COFFEE_LOT_REPORT AS
SELECT
    l.LOT_ID,
    l.LOT_NUMBER,
    l.ICO_NUMBER,
    l.HARVEST_YEAR,
    l.NUMBER_OF_BAGS,
    l.BAG_WEIGHT_KG,
    l.ALTITUDE_LOW_M,
    l.ALTITUDE_HIGH_M,
    r.REGION_NAME,
    c.COUNTRY_NAME,
    s.SPECIES_NAME,
    f.FARM_NAME,
    p.PRODUCER_CODE,
    m.MILL_NAME,
    v.VARIETY_NAME,
    pm.METHOD_NAME
FROM LOT l
JOIN REGION r
    ON r.REGION_ID = l.REGION_ID
JOIN COUNTRY c
    ON c.COUNTRY_ID = r.COUNTRY_ID
JOIN SPECIES s
    ON s.SPECIES_ID = l.SPECIES_ID
LEFT JOIN FARM f
    ON f.FARM_ID = l.FARM_ID
LEFT JOIN PRODUCER p
    ON p.PRODUCER_ID = l.PRODUCER_ID
LEFT JOIN MILL m
    ON m.MILL_ID = l.MILL_ID
LEFT JOIN VARIETY v
    ON v.VARIETY_ID = l.VARIETY_ID
LEFT JOIN PROCESSING_METHOD pm
    ON pm.PROCESS_ID = l.PROCESS_ID;

PROMPT === View 1 created: VW_COFFEE_LOT_REPORT ===

-- ------------------------------------------------------------
-- VIEW 2: GROUP BY summary view
-- Summarizes lots and cupping results by country, region,
-- and coffee species.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW VW_COFFEE_SCORE_SUMMARY AS
SELECT
    c.COUNTRY_NAME,
    r.REGION_NAME,
    s.SPECIES_NAME,
    COUNT(DISTINCT l.LOT_ID) AS LOT_COUNT,
    COUNT(DISTINCT ca.ASSESSMENT_ID) AS ASSESSMENT_COUNT,
    SUM(l.NUMBER_OF_BAGS) AS TOTAL_BAGS,
    ROUND(AVG(ca.TOTAL_CUP_POINTS), 2) AS AVG_CUP_POINTS,
    MIN(ca.TOTAL_CUP_POINTS) AS LOWEST_CUP_POINTS,
    MAX(ca.TOTAL_CUP_POINTS) AS HIGHEST_CUP_POINTS
FROM LOT l
JOIN REGION r
    ON r.REGION_ID = l.REGION_ID
JOIN COUNTRY c
    ON c.COUNTRY_ID = r.COUNTRY_ID
JOIN SPECIES s
    ON s.SPECIES_ID = l.SPECIES_ID
LEFT JOIN CUPPING_ASSESSMENT ca
    ON ca.LOT_ID = l.LOT_ID
GROUP BY
    c.COUNTRY_NAME,
    r.REGION_NAME,
    s.SPECIES_NAME;

PROMPT === View 2 created: VW_COFFEE_SCORE_SUMMARY ===

-- ------------------------------------------------------------
-- VIEW 3: Protected read-only view
-- Exposes selected lot details for reading without allowing
-- INSERT, UPDATE or DELETE through this view.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW VW_COFFEE_LOT_READONLY AS
SELECT
    l.LOT_ID,
    l.LOT_NUMBER,
    l.HARVEST_YEAR,
    l.NUMBER_OF_BAGS,
    r.REGION_NAME,
    c.COUNTRY_NAME,
    s.SPECIES_NAME
FROM LOT l
JOIN REGION r
    ON r.REGION_ID = l.REGION_ID
JOIN COUNTRY c
    ON c.COUNTRY_ID = r.COUNTRY_ID
JOIN SPECIES s
    ON s.SPECIES_ID = l.SPECIES_ID
WITH READ ONLY;

PROMPT === View 3 created: VW_COFFEE_LOT_READONLY ===

-- ------------------------------------------------------------
-- TEST 1: Query the multi-table reporting view
-- ------------------------------------------------------------
PROMPT === Test 1: Multi-table reporting view ===
SELECT *
FROM (
    SELECT LOT_ID, LOT_NUMBER, HARVEST_YEAR, REGION_NAME,
           COUNTRY_NAME, SPECIES_NAME, FARM_NAME, MILL_NAME
    FROM VW_COFFEE_LOT_REPORT
    ORDER BY LOT_ID
)
WHERE ROWNUM <= 10;

-- ------------------------------------------------------------
-- TEST 2: Query the GROUP BY summary view
-- ------------------------------------------------------------
PROMPT === Test 2: GROUP BY summary view ===
SELECT *
FROM (
    SELECT COUNTRY_NAME, REGION_NAME, SPECIES_NAME,
           LOT_COUNT, ASSESSMENT_COUNT, TOTAL_BAGS,
           AVG_CUP_POINTS, LOWEST_CUP_POINTS, HIGHEST_CUP_POINTS
    FROM VW_COFFEE_SCORE_SUMMARY
    ORDER BY COUNTRY_NAME, REGION_NAME, SPECIES_NAME
)
WHERE ROWNUM <= 10;

-- ------------------------------------------------------------
-- TEST 3: Query the protected read-only view
-- ------------------------------------------------------------
PROMPT === Test 3: Protected read-only view ===
SELECT *
FROM (
    SELECT LOT_ID, LOT_NUMBER, HARVEST_YEAR, NUMBER_OF_BAGS,
           REGION_NAME, COUNTRY_NAME, SPECIES_NAME
    FROM VW_COFFEE_LOT_READONLY
    ORDER BY LOT_ID
)
WHERE ROWNUM <= 10;

-- ------------------------------------------------------------
-- VERIFY: Confirm all three views exist and are valid
-- ------------------------------------------------------------
PROMPT === Verify created views ===
COLUMN VIEW_NAME FORMAT A35
SELECT view_name
FROM user_views
WHERE view_name IN (
    'VW_COFFEE_LOT_REPORT',
    'VW_COFFEE_SCORE_SUMMARY',
    'VW_COFFEE_LOT_READONLY'
)
ORDER BY view_name;

PROMPT === Verify view compilation errors ===
SELECT name, type, line, position, text
FROM user_errors
WHERE type = 'VIEW'
  AND name IN (
      'VW_COFFEE_LOT_REPORT',
      'VW_COFFEE_SCORE_SUMMARY',
      'VW_COFFEE_LOT_READONLY'
  )
ORDER BY name, sequence;

PROMPT === View row counts ===
SELECT 'VW_COFFEE_LOT_REPORT' AS view_name, COUNT(*) AS row_count
FROM VW_COFFEE_LOT_REPORT
UNION ALL
SELECT 'VW_COFFEE_SCORE_SUMMARY', COUNT(*)
FROM VW_COFFEE_SCORE_SUMMARY
UNION ALL
SELECT 'VW_COFFEE_LOT_READONLY', COUNT(*)
FROM VW_COFFEE_LOT_READONLY;

PROMPT === Task 6 completed ===
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM dual;
