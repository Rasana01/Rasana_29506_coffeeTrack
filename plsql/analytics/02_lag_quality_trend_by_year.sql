-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Analytics 02 - LAG  (comparison with the previous row)
-- BUSINESS QUESTION: Is the average quality of each major country going up or down from
--   one harvest year to the next?
-- WHY IT MATTERS: a falling average warns of a processing or weather problem before the
--   buyers notice it.
-- HOW TO READ: prev_avg is the average of the previous harvest year THAT HAS DATA for the
--   country (years with no lots are skipped). change_vs_prev < 0 means quality dropped.
--   The first year of each country has no previous year, so prev_avg and change are NULL.
-- DECISION: investigate (mill, processing method, region) where the change is clearly
--   negative for consecutive years. Only countries with at least 30 lots are shown.
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 200
COLUMN country_name FORMAT A22 TRUNCATED

WITH yearly AS (
  SELECT c.country_name,
         l.harvest_year,
         COUNT(*)                          AS lots,
         ROUND(AVG(ca.total_cup_points), 2) AS avg_points
  FROM   lot l
  JOIN   region r              ON r.region_id  = l.region_id
  JOIN   country c             ON c.country_id = r.country_id
  JOIN   cupping_assessment ca ON ca.lot_id    = l.lot_id
  WHERE  l.harvest_year IS NOT NULL
  AND    c.country_id IN (SELECT r2.country_id
                          FROM   region r2 JOIN lot l2 ON l2.region_id = r2.region_id
                          GROUP  BY r2.country_id
                          HAVING COUNT(*) >= 30)
  GROUP  BY c.country_name, l.harvest_year
)
SELECT country_name,
       harvest_year,
       lots,
       avg_points,
       LAG(avg_points) OVER (PARTITION BY country_name ORDER BY harvest_year)  AS prev_avg,
       ROUND(avg_points - LAG(avg_points) OVER (PARTITION BY country_name
                                                ORDER BY harvest_year), 2)     AS change_vs_prev
FROM   yearly
ORDER  BY country_name, harvest_year;
