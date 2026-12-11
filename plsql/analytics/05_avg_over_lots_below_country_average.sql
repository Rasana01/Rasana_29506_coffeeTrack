-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Analytics 05 - AVG() OVER (PARTITION BY) + ROW_NUMBER  (comparison with a group average)
-- BUSINESS QUESTION: Which lots score furthest below the average of their own country?
-- WHY IT MATTERS: a lot that is weak compared with its neighbours points to a problem at
--   that farm or mill rather than to the whole origin.
-- HOW TO READ: diff_from_country_avg is the lot's score minus its country's average;
--   the most negative values come first (worst_rank = 1). Only countries with at least
--   10 lots are used, so the average is meaningful.
-- DECISION: send a quality advisor to the farms and mills of the 10 lots listed.
-- (Two nested levels: Oracle does not allow one window function inside another, so the
--  average is computed in the inner query and ranked in the middle query.)
SET FEEDBACK ON
SET LINESIZE 160 PAGESIZE 200
COLUMN country_name FORMAT A22 TRUNCATED
COLUMN farm_name    FORMAT A28 TRUNCATED

SELECT country_name, lot_id, farm_name, total_cup_points, country_avg,
       diff_from_country_avg, worst_rank
FROM  (SELECT d.*,
              ROW_NUMBER() OVER (ORDER BY d.diff_from_country_avg, d.lot_id) AS worst_rank
       FROM  (SELECT c.country_name,
                     l.lot_id,
                     f.farm_name,
                     ca.total_cup_points,
                     ROUND(AVG(ca.total_cup_points) OVER (PARTITION BY c.country_id), 2) AS country_avg,
                     ROUND(ca.total_cup_points
                           - AVG(ca.total_cup_points) OVER (PARTITION BY c.country_id), 2) AS diff_from_country_avg
              FROM   lot l
              JOIN   region r              ON r.region_id  = l.region_id
              JOIN   country c             ON c.country_id = r.country_id
              JOIN   cupping_assessment ca ON ca.lot_id    = l.lot_id
              LEFT   JOIN farm f           ON f.farm_id    = l.farm_id
              WHERE  c.country_id IN (SELECT r2.country_id
                                      FROM   region r2 JOIN lot l2 ON l2.region_id = r2.region_id
                                      GROUP  BY r2.country_id
                                      HAVING COUNT(*) >= 10)) d)
WHERE worst_rank <= 10
ORDER BY worst_rank;
