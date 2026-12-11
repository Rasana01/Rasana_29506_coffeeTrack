-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Analytics 01 - RANK / DENSE_RANK  (ranking inside a group)
-- BUSINESS QUESTION: Which are the three best lots of each country?
-- WHY IT MATTERS: the export team wants flagship lots per origin for buyers' samples.
-- HOW TO READ: rank_in_country 1 = best lot of that country. RANK leaves a gap after a
--   tie (1,1,3); DENSE_RANK does not (1,1,2). Two lots with the same rank have exactly
--   the same score, so both should be offered.
-- DECISION: send samples of every lot with rank_in_country <= 3 to buyers; a country
--   whose best score is under 80 has no specialty lot to promote.
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 200
COLUMN country_name FORMAT A22 TRUNCATED
COLUMN lot_number   FORMAT A16 TRUNCATED

SELECT *
FROM  (SELECT c.country_name,
              l.lot_id,
              NVL(l.lot_number, 'n/a')                                   AS lot_number,
              ca.total_cup_points,
              RANK()       OVER (PARTITION BY c.country_name
                                 ORDER BY ca.total_cup_points DESC)      AS rank_in_country,
              DENSE_RANK() OVER (PARTITION BY c.country_name
                                 ORDER BY ca.total_cup_points DESC)      AS dense_rank_in_country
       FROM   lot l
       JOIN   region r              ON r.region_id  = l.region_id
       JOIN   country c             ON c.country_id = r.country_id
       JOIN   cupping_assessment ca ON ca.lot_id    = l.lot_id)
WHERE rank_in_country <= 3
ORDER BY country_name, rank_in_country, lot_id;
