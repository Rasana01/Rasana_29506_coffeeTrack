-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- queries/01_joins_groupby_subqueries.sql - Phase IV Task 10: test queries
-- Run as RASANA_ADMIN after 07_load_tables.sql. Read-only (SELECT only).
-- 1-2 joins, 3-6 GROUP BY, 7-10 subqueries.

SET LINESIZE 200 PAGESIZE 60
SHOW USER
SHOW CON_NAME
COL country_name FORMAT A24
COL region_name FORMAT A22
COL species_name FORMAT A9
COL variety FORMAT A14
COL grade_name FORMAT A16
COL attribute_name FORMAT A15
COL body_name FORMAT A45
COL status FORMAT A8

PROMPT
PROMPT === 1. JOIN (6 tables): the 10 highest-scoring lots with origin, variety and grade ===
SELECT *
FROM  (SELECT l.lot_id, c.country_name, r.region_name, s.species_name,
              NVL(v.variety_name, '-') AS variety, g.grade_name, a.total_cup_points
       FROM   lot l
       JOIN   region r ON r.region_id = l.region_id
       JOIN   country c ON c.country_id = r.country_id
       JOIN   species s ON s.species_id = l.species_id
       LEFT JOIN variety v ON v.variety_id = l.variety_id
       JOIN   cupping_assessment a ON a.lot_id = l.lot_id
       JOIN   grade g ON g.grade_id = a.grade_id
       ORDER  BY a.total_cup_points DESC, l.lot_id)
WHERE ROWNUM <= 10;

PROMPT
PROMPT === 2. JOIN: open quality alerts per country (top 10) ===
SELECT c.country_name, COUNT(*) AS open_alerts
FROM   quality_alert q
JOIN   cupping_assessment a ON a.assessment_id = q.assessment_id
JOIN   lot l ON l.lot_id = a.lot_id
JOIN   region r ON r.region_id = l.region_id
JOIN   country c ON c.country_id = r.country_id
WHERE  q.status = 'Open'
GROUP  BY c.country_name
ORDER  BY open_alerts DESC, c.country_name
FETCH FIRST 10 ROWS ONLY;

PROMPT
PROMPT === 3. GROUP BY + HAVING: countries with at least 20 lots, by average score ===
SELECT c.country_name, COUNT(*) AS lots, ROUND(AVG(a.total_cup_points), 2) AS avg_points,
       MIN(a.total_cup_points) AS min_points, MAX(a.total_cup_points) AS max_points
FROM   lot l
JOIN   region r ON r.region_id = l.region_id
JOIN   country c ON c.country_id = r.country_id
JOIN   cupping_assessment a ON a.lot_id = l.lot_id
GROUP  BY c.country_name
HAVING COUNT(*) >= 20
ORDER  BY avg_points DESC;

PROMPT
PROMPT === 4. GROUP BY: number of lots and share per grade ===
SELECT g.grade_name, COUNT(*) AS lots, ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent_of_lots
FROM   cupping_assessment a
JOIN   grade g ON g.grade_id = a.grade_id
GROUP  BY g.grade_name, g.min_total_points
ORDER  BY g.min_total_points DESC;

PROMPT
PROMPT === 5. GROUP BY: average score of each of the ten attributes ===
SELECT sa.attribute_name, COUNT(*) AS scores, ROUND(AVG(s.score_value), 2) AS avg_score
FROM   assessment_score s
JOIN   score_attribute sa ON sa.attribute_id = s.attribute_id
GROUP  BY sa.attribute_name
ORDER  BY avg_score DESC;

PROMPT
PROMPT === 6. GROUP BY: average points and lots per species ===
SELECT s.species_name, COUNT(*) AS lots, ROUND(AVG(a.total_cup_points), 2) AS avg_points
FROM   lot l
JOIN   species s ON s.species_id = l.species_id
JOIN   cupping_assessment a ON a.lot_id = l.lot_id
GROUP  BY s.species_name;

PROMPT
PROMPT === 7. Scalar subquery: lots scoring above the overall average ===
SELECT COUNT(*) AS lots_above_average,
       (SELECT ROUND(AVG(total_cup_points), 2) FROM cupping_assessment) AS overall_average
FROM   cupping_assessment
WHERE  total_cup_points > (SELECT AVG(total_cup_points) FROM cupping_assessment);

PROMPT
PROMPT === 8. Correlated subquery: the best lot of each country (first 10 countries) ===
SELECT c.country_name, l.lot_id, a.total_cup_points
FROM   lot l
JOIN   region r ON r.region_id = l.region_id
JOIN   country c ON c.country_id = r.country_id
JOIN   cupping_assessment a ON a.lot_id = l.lot_id
WHERE  a.total_cup_points = (SELECT MAX(a2.total_cup_points)
                             FROM   cupping_assessment a2
                             JOIN   lot l2 ON l2.lot_id = a2.lot_id
                             JOIN   region r2 ON r2.region_id = l2.region_id
                             WHERE  r2.country_id = r.country_id)
ORDER  BY c.country_name, l.lot_id
FETCH FIRST 10 ROWS ONLY;

PROMPT
PROMPT === 9. IN subquery: certification bodies that certified an Outstanding lot ===
SELECT body_name
FROM   certification_body
WHERE  cert_body_id IN (SELECT a.cert_body_id
                        FROM   cupping_assessment a
                        JOIN   grade g ON g.grade_id = a.grade_id
                        WHERE  g.grade_name = 'Outstanding');

PROMPT
PROMPT === 10. NOT EXISTS subquery: countries with no lot scoring 85 or more ===
SELECT COUNT(*) AS countries_without_a_85_plus_lot
FROM   country c
WHERE  NOT EXISTS (SELECT 1
                   FROM   region r
                   JOIN   lot l ON l.region_id = r.region_id
                   JOIN   cupping_assessment a ON a.lot_id = l.lot_id
                   WHERE  r.country_id = c.country_id AND a.total_cup_points >= 85);

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
