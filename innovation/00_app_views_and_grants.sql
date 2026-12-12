-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Innovation setup: the views and grants that the Streamlit app uses.
-- Run once from the repository root as RASANA_ADMIN in wed_29506_rasana_coffee_db:
--   @innovation/00_app_views_and_grants.sql
-- Idea: the app users get READ access only through these small views (owner's rights), and
-- every change goes through the Phase V procedures. No table privileges are given.
SET FEEDBACK ON
SHOW USER
SHOW CON_NAME

CREATE OR REPLACE VIEW vw_app_lot_scores AS
SELECT ca.assessment_id, l.lot_id, l.lot_number, c.country_name, r.region_name,
       pm.method_name, l.harvest_year, l.number_of_bags, ca.total_cup_points, g.grade_name
FROM   cupping_assessment ca
JOIN   lot l             ON l.lot_id = ca.lot_id
JOIN   region r          ON r.region_id = l.region_id
JOIN   country c         ON c.country_id = r.country_id
LEFT   JOIN processing_method pm ON pm.process_id = l.process_id
LEFT   JOIN grade g      ON g.grade_id = ca.grade_id;

CREATE OR REPLACE VIEW vw_app_score_detail AS
SELECT s.assessment_id, s.attribute_id, a.attribute_name, s.score_value
FROM   assessment_score s
JOIN   score_attribute a ON a.attribute_id = s.attribute_id;

CREATE OR REPLACE VIEW vw_app_attributes AS
SELECT attribute_id, attribute_name FROM score_attribute;

CREATE OR REPLACE VIEW vw_app_cert_body AS
SELECT cert_body_id, body_name FROM certification_body;

CREATE OR REPLACE VIEW vw_app_unassessed_lots AS
SELECT l.lot_id, l.lot_number, c.country_name
FROM   lot l
JOIN   region r  ON r.region_id = l.region_id
JOIN   country c ON c.country_id = r.country_id
WHERE  NOT EXISTS (SELECT 1 FROM cupping_assessment ca WHERE ca.lot_id = l.lot_id);

CREATE OR REPLACE VIEW vw_app_open_alerts AS
SELECT qa.alert_id, qa.assessment_id, l.lot_id, l.lot_number, c.country_name,
       ca.total_cup_points, qa.alert_date, qa.status, qa.review_note
FROM   quality_alert qa
JOIN   cupping_assessment ca ON ca.assessment_id = qa.assessment_id
JOIN   lot l                 ON l.lot_id = ca.lot_id
JOIN   region r              ON r.region_id = l.region_id
JOIN   country c             ON c.country_id = r.country_id
WHERE  qa.status IN ('Open', 'Reviewed');

-- what day is it for the rule (real day or the admin's test date)?
CREATE OR REPLACE VIEW vw_app_day_status AS
SELECT TRUNC(pkg_test_clock.get_date) AS today_date,
       fn_day_status(NULL)            AS status,
       pkg_test_clock.is_simulated    AS simulated
FROM   dual;

-- grants to the Phase VI roles (least privilege)
GRANT SELECT ON vw_app_day_status     TO role_cupper, role_quality_mgr, role_auditor;
GRANT SELECT ON vw_app_lot_scores     TO role_cupper, role_quality_mgr;
GRANT SELECT ON vw_app_score_detail   TO role_cupper;
GRANT SELECT ON vw_app_attributes     TO role_cupper;
GRANT SELECT ON vw_app_cert_body      TO role_cupper;
GRANT SELECT ON vw_app_unassessed_lots TO role_cupper;
GRANT SELECT ON vw_app_open_alerts    TO role_quality_mgr;

SELECT view_name FROM user_views WHERE view_name LIKE 'VW\_APP\_%' ESCAPE '\' ORDER BY 1;
SELECT today_date, status, simulated FROM vw_app_day_status;
