-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Analytics 03 - SUM() OVER  (running total) and RATIO_TO_REPORT
-- BUSINESS QUESTION: How many bags of each species were harvested year by year, how many
--   have accumulated so far, and what share of the species total is each year?
-- WHY IT MATTERS: logistics plans storage and shipping capacity from the cumulative volume.
-- HOW TO READ: running_bags grows each year and ends at the species total. share_pct
--   shows which harvest years carry the volume (a few big years = supply concentration).
-- DECISION: plan warehouse space for the years with the highest share_pct.
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 200
COLUMN species_name FORMAT A12 TRUNCATED

WITH yearly AS (
  SELECT s.species_name,
         l.harvest_year,
         SUM(l.number_of_bags) AS bags
  FROM   lot l
  JOIN   species s ON s.species_id = l.species_id
  WHERE  l.harvest_year IS NOT NULL
  GROUP  BY s.species_name, l.harvest_year
)
SELECT species_name,
       harvest_year,
       bags,
       SUM(bags) OVER (PARTITION BY species_name
                       ORDER BY harvest_year
                       ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_bags,
       ROUND(100 * RATIO_TO_REPORT(bags) OVER (PARTITION BY species_name), 1) AS share_pct
FROM   yearly
ORDER  BY species_name, harvest_year;
