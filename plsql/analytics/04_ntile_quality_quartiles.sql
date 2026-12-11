-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Analytics 04 - NTILE  (quartiles)
-- BUSINESS QUESTION: If all assessed lots are split into four equal groups by score, what
--   score range does each group cover and how many lots in each group sit below 80?
-- WHY IT MATTERS: gives management price tiers and shows where the quality problem sits.
-- HOW TO READ: quartile 1 = best 25 % of lots, quartile 4 = weakest 25 %. min/max points
--   show the score range of each tier; below_threshold counts alerts-to-be in that tier.
-- DECISION: price tier 1 as premium; focus quality-improvement support on tier 4.
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 200

WITH ranked AS (
  SELECT ca.assessment_id,
         ca.total_cup_points,
         NTILE(4) OVER (ORDER BY ca.total_cup_points DESC) AS quartile
  FROM   cupping_assessment ca
)
SELECT quartile,
       COUNT(*)                             AS lots,
       MIN(total_cup_points)                AS min_points,
       MAX(total_cup_points)                AS max_points,
       ROUND(AVG(total_cup_points), 2)      AS avg_points,
       COUNT(CASE WHEN total_cup_points < fn_quality_threshold THEN 1 END) AS below_threshold
FROM   ranked
GROUP  BY quartile
ORDER  BY quartile;
