-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : C (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 05 - Phase IV Task 7: Create the staging table and check the load
-- Run as RASANA_ADMIN in the PDB wed_29506_rasana_coffee_db.
-- Source file: data/raw/merged_data_cleaned.csv (1,339 data rows, 44 columns).
-- Every staging column is text (VARCHAR2) so that no row is rejected during the load.
-- The rows are loaded with SQL Developer's Import Data wizard from
-- data/import/coffee_raw_for_import.csv, which is the raw file with the header line renamed
-- so the headers match the column names below. Apart from the seven cells described next,
-- the data rows are unchanged.
-- The wizard cannot read a quoted cell that contains a line break. Seven cells in three
-- records (row_id 919, 961 and 1083) ended with a line break, so in the import copy each
-- line break was replaced by the visible marker [LF]. Nothing else was changed.
-- 06_clean.sql removes the marker and counts these cells.
-- Cleaning, type conversion and de-duplication happen later, in 06_clean.sql.
-- RE-RUNNABLE: the block below drops the staging table first, so re-running this script
-- empties it. Load the file again with the wizard afterwards.

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE stg_coffee_raw PURGE';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN RAISE; END IF;   -- -942 = table does not exist
END;
/

CREATE TABLE stg_coffee_raw (
  row_id                   VARCHAR2(500),
  species                  VARCHAR2(500),
  owner                    VARCHAR2(500),
  country_of_origin        VARCHAR2(500),
  farm_name                VARCHAR2(500),
  lot_number               VARCHAR2(500),
  mill                     VARCHAR2(500),
  ico_number               VARCHAR2(500),
  company                  VARCHAR2(500),
  altitude                 VARCHAR2(500),
  region                   VARCHAR2(500),
  producer                 VARCHAR2(500),
  number_of_bags           VARCHAR2(500),
  bag_weight               VARCHAR2(500),
  in_country_partner       VARCHAR2(500),
  harvest_year             VARCHAR2(500),
  grading_date             VARCHAR2(500),
  owner_1                  VARCHAR2(500),
  variety                  VARCHAR2(500),
  processing_method        VARCHAR2(500),
  aroma                    VARCHAR2(500),
  flavor                   VARCHAR2(500),
  aftertaste               VARCHAR2(500),
  acidity                  VARCHAR2(500),
  body                     VARCHAR2(500),
  balance                  VARCHAR2(500),
  uniformity               VARCHAR2(500),
  clean_cup                VARCHAR2(500),
  sweetness                VARCHAR2(500),
  cupper_points            VARCHAR2(500),
  total_cup_points         VARCHAR2(500),
  moisture                 VARCHAR2(500),
  category_one_defects     VARCHAR2(500),
  quakers                  VARCHAR2(500),
  color                    VARCHAR2(500),
  category_two_defects     VARCHAR2(500),
  expiration               VARCHAR2(500),
  certification_body       VARCHAR2(500),
  certification_address    VARCHAR2(500),
  certification_contact    VARCHAR2(500),
  unit_of_measurement      VARCHAR2(500),
  altitude_low_meters      VARCHAR2(500),
  altitude_high_meters     VARCHAR2(500),
  altitude_mean_meters     VARCHAR2(500)
) TABLESPACE coffee_data;

-- ---------- After the wizard has loaded the file, run these checks ----------
-- Expected: 1339 rows, 1339 distinct row_id values.
-- SELECT COUNT(*) AS staging_rows, COUNT(DISTINCT row_id) AS distinct_ids FROM stg_coffee_raw;
-- SELECT row_id, species, country_of_origin, total_cup_points, grading_date
-- FROM   stg_coffee_raw WHERE row_id IN ('0','1','1338');
-- Records that carry the [LF] marker (expect 3 rows: 919, 961, 1083):
-- SELECT row_id FROM stg_coffee_raw WHERE owner_1 LIKE '%[LF]%' OR grading_date LIKE '%[LF]%'
--    OR expiration LIKE '%[LF]%' OR in_country_partner LIKE '%[LF]%' OR certification_body LIKE '%[LF]%';
