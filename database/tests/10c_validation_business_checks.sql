-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- 10c_validation_business_checks.sql
-- Part D and the known source difference of 10_validation.sql on their own.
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

PROMPT === D. Business checks (problems must be 0) ===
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

PROMPT === Known source difference: total points versus the sum of the ten scores (tolerance 0.02) ===
SELECT COUNT(*) AS assessments_total_differs_from_sum_by_more_than_0_02
FROM  (SELECT a.assessment_id, a.total_cup_points, SUM(s.score_value) AS score_sum
       FROM   cupping_assessment a JOIN assessment_score s ON s.assessment_id = a.assessment_id
       GROUP  BY a.assessment_id, a.total_cup_points)
WHERE ABS(total_cup_points - score_sum) > 0.02;

SELECT a.assessment_id, a.total_cup_points, SUM(s.score_value) AS score_sum,
       ABS(a.total_cup_points - SUM(s.score_value)) AS difference
FROM   cupping_assessment a JOIN assessment_score s ON s.assessment_id = a.assessment_id
GROUP  BY a.assessment_id, a.total_cup_points
HAVING ABS(a.total_cup_points - SUM(s.score_value)) > 0.02
ORDER  BY a.assessment_id;

SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
