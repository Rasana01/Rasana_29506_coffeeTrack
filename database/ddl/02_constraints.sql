-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 02 - Phase IV Tasks 3 and 4: Foreign keys, UNIQUE and CHECK constraints
-- Run as RASANA_ADMIN after 01_create_tables.sql.
-- All constraints are named (fk_, uq_, ck_) and are created ENABLED and VALIDATED.
-- Delete rules: CASCADE / SET NULL / NO ACTION (Oracle default, no clause written).
-- ON UPDATE CASCADE does not exist in Oracle; see the data dictionary for how key
-- updates are handled.
-- Foreign key names use the short form fk_<child>_<parent>; long table names are
-- abbreviated (assessment = cupping_assessment) to stay within Oracle's 30-character limit.

SHOW USER
SHOW CON_NAME

-- ---------- FOREIGN KEYS ----------
ALTER TABLE region ADD CONSTRAINT fk_region_country FOREIGN KEY (country_id) REFERENCES country (country_id);
ALTER TABLE lot ADD CONSTRAINT fk_lot_region FOREIGN KEY (region_id) REFERENCES region (region_id);
ALTER TABLE lot ADD CONSTRAINT fk_lot_species FOREIGN KEY (species_id) REFERENCES species (species_id);
ALTER TABLE lot ADD CONSTRAINT fk_lot_farm FOREIGN KEY (farm_id) REFERENCES farm (farm_id) ON DELETE SET NULL;
ALTER TABLE lot ADD CONSTRAINT fk_lot_owner FOREIGN KEY (owner_id) REFERENCES owner (owner_id) ON DELETE SET NULL;
ALTER TABLE lot ADD CONSTRAINT fk_lot_producer FOREIGN KEY (producer_id) REFERENCES producer (producer_id) ON DELETE SET NULL;
ALTER TABLE lot ADD CONSTRAINT fk_lot_mill FOREIGN KEY (mill_id) REFERENCES mill (mill_id) ON DELETE SET NULL;
ALTER TABLE lot ADD CONSTRAINT fk_lot_company FOREIGN KEY (company_id) REFERENCES company (company_id) ON DELETE SET NULL;
ALTER TABLE lot ADD CONSTRAINT fk_lot_variety FOREIGN KEY (variety_id) REFERENCES variety (variety_id) ON DELETE SET NULL;
ALTER TABLE lot ADD CONSTRAINT fk_lot_processing_method FOREIGN KEY (process_id) REFERENCES processing_method (process_id) ON DELETE SET NULL;
ALTER TABLE cupping_assessment ADD CONSTRAINT fk_assessment_lot FOREIGN KEY (lot_id) REFERENCES lot (lot_id) ON DELETE CASCADE;
ALTER TABLE cupping_assessment ADD CONSTRAINT fk_assessment_cert_body FOREIGN KEY (cert_body_id) REFERENCES certification_body (cert_body_id);
ALTER TABLE cupping_assessment ADD CONSTRAINT fk_assessment_grade FOREIGN KEY (grade_id) REFERENCES grade (grade_id) ON DELETE SET NULL;
ALTER TABLE cupping_assessment ADD CONSTRAINT fk_assessment_cupper FOREIGN KEY (cupper_id) REFERENCES cupper (cupper_id) ON DELETE SET NULL;
ALTER TABLE assessment_score ADD CONSTRAINT fk_score_assessment FOREIGN KEY (assessment_id) REFERENCES cupping_assessment (assessment_id) ON DELETE CASCADE;
ALTER TABLE assessment_score ADD CONSTRAINT fk_score_attribute FOREIGN KEY (attribute_id) REFERENCES score_attribute (attribute_id);
ALTER TABLE quality_alert ADD CONSTRAINT fk_alert_assessment FOREIGN KEY (assessment_id) REFERENCES cupping_assessment (assessment_id) ON DELETE CASCADE;

-- ---------- UNIQUE ----------
ALTER TABLE country            ADD CONSTRAINT uq_country_name         UNIQUE (country_name);
ALTER TABLE region             ADD CONSTRAINT uq_region_country_region UNIQUE (country_id, region_name);
ALTER TABLE species            ADD CONSTRAINT uq_species_name         UNIQUE (species_name);
ALTER TABLE farm               ADD CONSTRAINT uq_farm_name            UNIQUE (farm_name);
ALTER TABLE owner              ADD CONSTRAINT uq_owner_code           UNIQUE (owner_code);
ALTER TABLE producer           ADD CONSTRAINT uq_producer_code        UNIQUE (producer_code);
ALTER TABLE mill               ADD CONSTRAINT uq_mill_name            UNIQUE (mill_name);
ALTER TABLE company            ADD CONSTRAINT uq_company_name         UNIQUE (company_name);
ALTER TABLE variety            ADD CONSTRAINT uq_variety_name         UNIQUE (variety_name);
ALTER TABLE processing_method  ADD CONSTRAINT uq_process_method_name  UNIQUE (method_name);
ALTER TABLE certification_body ADD CONSTRAINT uq_cert_body_identity   UNIQUE (body_name, certification_address, certification_contact);
ALTER TABLE score_attribute    ADD CONSTRAINT uq_score_attribute_name UNIQUE (attribute_name);
ALTER TABLE grade              ADD CONSTRAINT uq_grade_name           UNIQUE (grade_name);
ALTER TABLE grade              ADD CONSTRAINT uq_grade_min_points     UNIQUE (min_total_points);
ALTER TABLE cupper             ADD CONSTRAINT uq_cupper_code          UNIQUE (cupper_code);

-- ---------- CHECK ----------
ALTER TABLE lot ADD CONSTRAINT ck_lot_harvest_year   CHECK (harvest_year BETWEEN 1990 AND 2030);
ALTER TABLE lot ADD CONSTRAINT ck_lot_number_of_bags CHECK (number_of_bags >= 0);
ALTER TABLE lot ADD CONSTRAINT ck_lot_bag_weight_kg  CHECK (bag_weight_kg > 0);
ALTER TABLE lot ADD CONSTRAINT ck_lot_altitude       CHECK (altitude_low_m IS NULL OR altitude_high_m IS NULL OR altitude_low_m <= altitude_high_m);
ALTER TABLE cupping_assessment ADD CONSTRAINT ck_assessment_dates     CHECK (expiration_date > grading_date);
ALTER TABLE cupping_assessment ADD CONSTRAINT ck_assessment_total     CHECK (total_cup_points BETWEEN 0 AND 100);
ALTER TABLE cupping_assessment ADD CONSTRAINT ck_assessment_moisture  CHECK (moisture_pct BETWEEN 0 AND 1);
ALTER TABLE cupping_assessment ADD CONSTRAINT ck_assessment_defects1  CHECK (category_one_defects >= 0);
ALTER TABLE cupping_assessment ADD CONSTRAINT ck_assessment_defects2  CHECK (category_two_defects >= 0);
ALTER TABLE cupping_assessment ADD CONSTRAINT ck_assessment_quakers   CHECK (quakers >= 0);
ALTER TABLE assessment_score   ADD CONSTRAINT ck_score_value          CHECK (score_value BETWEEN 0 AND 10);
ALTER TABLE grade              ADD CONSTRAINT ck_grade_min_points     CHECK (min_total_points BETWEEN 0 AND 100);
ALTER TABLE quality_alert      ADD CONSTRAINT ck_alert_status         CHECK (status IN ('Open','Reviewed','Closed'));

-- ---------- Rename system-generated names ----------
-- Oracle creates a hidden NOT NULL constraint with a SYS_C name for every IDENTITY
-- column. The exam asks for no SYS_C names, so each one is renamed here to
-- nn_<table>_key, e.g. nn_lot_key.
BEGIN
  FOR c IN (SELECT constraint_name, table_name
            FROM   user_constraints
            WHERE  constraint_type = 'C'
            AND    generated = 'GENERATED NAME') LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name ||
                      ' RENAME CONSTRAINT ' || c.constraint_name ||
                      ' TO nn_' || c.table_name || '_key';
  END LOOP;
END;
/

-- ---------- Status of all constraints (all must be ENABLED / VALIDATED) ----------
SET LINESIZE 200 PAGESIZE 200
COL constraint_name FORMAT A32
COL table_name FORMAT A22
COL ctype FORMAT A6
SELECT constraint_name, DECODE(constraint_type,'P','PK','R','FK','U','UQ','C','CK/NN') AS ctype,
       table_name, status, validated
FROM   user_constraints
ORDER  BY table_name, constraint_type, constraint_name;
