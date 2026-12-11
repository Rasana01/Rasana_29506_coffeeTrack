-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 07 - Phase IV Task 9: Load the 18 tables from the cleaned data
-- Run as RASANA_ADMIN after 01_create_tables.sql, 02_constraints.sql and 06_clean.sql.
-- Source: STG_COFFEE_TYPED (1,339 cleaned rows). Parent tables are loaded first, then the
-- child tables, so every foreign key finds its parent. All constraints stay ENABLED.
-- RE-RUNNABLE: the first block deletes all rows (children first) and loads again.
-- Privacy: owner and producer names are replaced by pseudonym codes (OWN-nnnn, PRD-nnnn);
-- the name-to-code lists are work tables that are dropped at the end of this script.

SET SERVEROUTPUT ON
SET LINESIZE 200 PAGESIZE 100
SHOW USER
SHOW CON_NAME

-- ---------- Step 0: empty the tables (children before parents) ----------
BEGIN
  FOR t IN (SELECT column_value AS tname FROM TABLE(sys.odcivarchar2list(
      'QUALITY_ALERT','ASSESSMENT_SCORE','CUPPING_ASSESSMENT','LOT','REGION',
      'CUPPER','GRADE','SCORE_ATTRIBUTE','CERTIFICATION_BODY','PROCESSING_METHOD',
      'VARIETY','COMPANY','MILL','PRODUCER','OWNER','FARM','SPECIES','COUNTRY'))) LOOP
    EXECUTE IMMEDIATE 'DELETE FROM ' || t.tname;
  END LOOP;
  COMMIT;
  FOR t IN (SELECT column_value AS tname FROM TABLE(sys.odcivarchar2list('MAP_OWNER','MAP_PRODUCER'))) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'DROP TABLE ' || t.tname || ' PURGE';
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE != -942 THEN RAISE; END IF;
    END;
  END LOOP;
END;
/

-- ---------- Level 1: tables with no parent ----------
INSERT INTO country (country_name)
SELECT DISTINCT NVL(country_of_origin, 'Unspecified') FROM stg_coffee_typed ORDER BY 1;

INSERT INTO species (species_name)
SELECT DISTINCT species FROM stg_coffee_typed WHERE species IS NOT NULL ORDER BY 1;

INSERT INTO farm (farm_name)
SELECT DISTINCT farm_name FROM stg_coffee_typed WHERE farm_name IS NOT NULL ORDER BY 1;

INSERT INTO mill (mill_name)
SELECT DISTINCT mill FROM stg_coffee_typed WHERE mill IS NOT NULL ORDER BY 1;

INSERT INTO company (company_name)
SELECT DISTINCT company FROM stg_coffee_typed WHERE company IS NOT NULL ORDER BY 1;

INSERT INTO variety (variety_name)
SELECT DISTINCT variety FROM stg_coffee_typed WHERE variety IS NOT NULL ORDER BY 1;

INSERT INTO processing_method (method_name)
SELECT DISTINCT processing_method FROM stg_coffee_typed WHERE processing_method IS NOT NULL ORDER BY 1;

-- Pseudonym codes in order of first appearance (lot_id)
CREATE TABLE map_owner TABLESPACE coffee_data AS
SELECT owner AS owner_name,
       'OWN-' || LPAD(ROW_NUMBER() OVER (ORDER BY MIN(lot_id)), 4, '0') AS owner_code
FROM   stg_coffee_typed WHERE owner IS NOT NULL GROUP BY owner;

CREATE TABLE map_producer TABLESPACE coffee_data AS
SELECT producer AS producer_name,
       'PRD-' || LPAD(ROW_NUMBER() OVER (ORDER BY MIN(lot_id)), 4, '0') AS producer_code
FROM   stg_coffee_typed WHERE producer IS NOT NULL GROUP BY producer;

INSERT INTO owner (owner_code)    SELECT owner_code    FROM map_owner    ORDER BY owner_code;
INSERT INTO producer (producer_code) SELECT producer_code FROM map_producer ORDER BY producer_code;

INSERT INTO certification_body (body_name, certification_address, certification_contact)
SELECT DISTINCT certification_body, certification_address, certification_contact
FROM   stg_coffee_typed WHERE certification_body IS NOT NULL ORDER BY 1, 2, 3;

-- The ten scored attributes
INSERT INTO score_attribute (attribute_name) VALUES ('Aroma');
INSERT INTO score_attribute (attribute_name) VALUES ('Flavor');
INSERT INTO score_attribute (attribute_name) VALUES ('Aftertaste');
INSERT INTO score_attribute (attribute_name) VALUES ('Acidity');
INSERT INTO score_attribute (attribute_name) VALUES ('Body');
INSERT INTO score_attribute (attribute_name) VALUES ('Balance');
INSERT INTO score_attribute (attribute_name) VALUES ('Uniformity');
INSERT INTO score_attribute (attribute_name) VALUES ('Clean.Cup');
INSERT INTO score_attribute (attribute_name) VALUES ('Sweetness');
INSERT INTO score_attribute (attribute_name) VALUES ('Cupper.Points');

-- Grade bands (extension table: Phase I threshold = 80 points)
INSERT INTO grade (grade_name, min_total_points) VALUES ('Below Specialty', 0);
INSERT INTO grade (grade_name, min_total_points) VALUES ('Very Good', 80);
INSERT INTO grade (grade_name, min_total_points) VALUES ('Excellent', 85);
INSERT INTO grade (grade_name, min_total_points) VALUES ('Outstanding', 90);

-- Cuppers (extension table, pseudonyms; the raw data does not name the cupper)
INSERT INTO cupper (cupper_code) VALUES ('CUP-0001');
INSERT INTO cupper (cupper_code) VALUES ('CUP-0002');
INSERT INTO cupper (cupper_code) VALUES ('CUP-0003');

-- ---------- Level 2: REGION (country + region name; blank region = Unspecified) ----------
INSERT INTO region (country_id, region_name)
SELECT DISTINCT c.country_id, NVL(t.region, 'Unspecified')
FROM   stg_coffee_typed t
JOIN   country c ON c.country_name = NVL(t.country_of_origin, 'Unspecified')
ORDER  BY 1, 2;

-- ---------- Level 3: LOT (lot_id = raw row number + 1) ----------
INSERT INTO lot (lot_id, region_id, species_id, farm_id, owner_id, producer_id, mill_id, company_id,
                 variety_id, process_id, lot_number, ico_number, harvest_year, number_of_bags,
                 bag_weight_kg, altitude_low_m, altitude_high_m)
SELECT t.lot_id, r.region_id, s.species_id, f.farm_id, o.owner_id, p.producer_id, m.mill_id, cm.company_id,
       v.variety_id, pm.process_id, t.lot_number, t.ico_number, t.harvest_year, t.number_of_bags,
       t.bag_weight_kg, t.altitude_low_m, t.altitude_high_m
FROM   stg_coffee_typed t
JOIN   country c   ON c.country_name = NVL(t.country_of_origin, 'Unspecified')
JOIN   region r    ON r.country_id = c.country_id AND r.region_name = NVL(t.region, 'Unspecified')
JOIN   species s   ON s.species_name = t.species
LEFT JOIN farm f   ON f.farm_name = t.farm_name
LEFT JOIN map_owner mo ON mo.owner_name = t.owner
LEFT JOIN owner o  ON o.owner_code = mo.owner_code
LEFT JOIN map_producer mp ON mp.producer_name = t.producer
LEFT JOIN producer p ON p.producer_code = mp.producer_code
LEFT JOIN mill m   ON m.mill_name = t.mill
LEFT JOIN company cm ON cm.company_name = t.company
LEFT JOIN variety v ON v.variety_name = t.variety
LEFT JOIN processing_method pm ON pm.method_name = t.processing_method;

-- ---------- Level 4: CUPPING_ASSESSMENT (one per lot; assessment_id = lot_id) ----------
INSERT INTO cupping_assessment (assessment_id, lot_id, cert_body_id, grade_id, grading_date, expiration_date,
                                total_cup_points, moisture_pct, category_one_defects, category_two_defects,
                                quakers, color)
SELECT t.lot_id, t.lot_id, cb.cert_body_id,
       (SELECT g.grade_id FROM grade g
        WHERE  g.min_total_points = (SELECT MAX(g2.min_total_points) FROM grade g2
                                     WHERE  g2.min_total_points <= t.total_cup_points)),
       t.grading_date, t.expiration_date, t.total_cup_points, t.moisture_pct,
       NVL(t.category_one_defects, 0), NVL(t.category_two_defects, 0), t.quakers, t.color
FROM   stg_coffee_typed t
JOIN   certification_body cb
       ON  cb.body_name = t.certification_body
       AND NVL(cb.certification_address, '~') = NVL(t.certification_address, '~')
       AND NVL(cb.certification_contact, '~') = NVL(t.certification_contact, '~');

-- ---------- Level 5: ASSESSMENT_SCORE (ten columns become ten rows) ----------
INSERT INTO assessment_score (assessment_id, attribute_id, score_value)
SELECT u.lot_id, a.attribute_id, u.score
FROM   stg_coffee_typed
       UNPIVOT (score FOR attr IN (aroma AS 'Aroma', flavor AS 'Flavor', aftertaste AS 'Aftertaste',
                                   acidity AS 'Acidity', body AS 'Body', balance AS 'Balance',
                                   uniformity AS 'Uniformity', clean_cup AS 'Clean.Cup',
                                   sweetness AS 'Sweetness', cupper_points AS 'Cupper.Points')) u
JOIN   score_attribute a ON a.attribute_name = u.attr;

-- ---------- QUALITY_ALERT: one alert for every assessment graded Below Specialty ----------
INSERT INTO quality_alert (assessment_id, alert_date, status, review_note)
SELECT ca.assessment_id, ca.grading_date, 'Open', 'Below the 80-point quality threshold; referred to the Quality Manager'
FROM   cupping_assessment ca
JOIN   grade g ON g.grade_id = ca.grade_id
WHERE  g.grade_name = 'Below Specialty';

COMMIT;

-- The next automatic id must come after the ids we loaded explicitly
ALTER TABLE lot MODIFY (lot_id GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE));
ALTER TABLE cupping_assessment MODIFY (assessment_id GENERATED BY DEFAULT AS IDENTITY (START WITH LIMIT VALUE));

-- The name-to-code lists are no longer needed
DROP TABLE map_owner PURGE;
DROP TABLE map_producer PURGE;

-- ---------- Row counts of the 18 tables ----------
COL table_name FORMAT A22
SELECT 'COUNTRY' AS table_name, COUNT(*) AS rows_loaded FROM country
UNION ALL SELECT 'REGION', COUNT(*) FROM region
UNION ALL SELECT 'SPECIES', COUNT(*) FROM species
UNION ALL SELECT 'FARM', COUNT(*) FROM farm
UNION ALL SELECT 'OWNER', COUNT(*) FROM owner
UNION ALL SELECT 'PRODUCER', COUNT(*) FROM producer
UNION ALL SELECT 'MILL', COUNT(*) FROM mill
UNION ALL SELECT 'COMPANY', COUNT(*) FROM company
UNION ALL SELECT 'VARIETY', COUNT(*) FROM variety
UNION ALL SELECT 'PROCESSING_METHOD', COUNT(*) FROM processing_method
UNION ALL SELECT 'CERTIFICATION_BODY', COUNT(*) FROM certification_body
UNION ALL SELECT 'SCORE_ATTRIBUTE', COUNT(*) FROM score_attribute
UNION ALL SELECT 'GRADE', COUNT(*) FROM grade
UNION ALL SELECT 'CUPPER', COUNT(*) FROM cupper
UNION ALL SELECT 'LOT', COUNT(*) FROM lot
UNION ALL SELECT 'CUPPING_ASSESSMENT', COUNT(*) FROM cupping_assessment
UNION ALL SELECT 'ASSESSMENT_SCORE', COUNT(*) FROM assessment_score
UNION ALL SELECT 'QUALITY_ALERT', COUNT(*) FROM quality_alert;
