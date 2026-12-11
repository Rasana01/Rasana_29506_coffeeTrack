-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D (group name used in PDB name: wed)
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 06 - Phase IV Task 8: Clean the data
-- Run as RASANA_ADMIN after 05_staging_load.sql and the wizard import (1,339 rows in STG_COFFEE_RAW).
-- STG_COFFEE_RAW is never changed: it stays as the raw evidence. The cleaning is done on a copy,
-- STG_COFFEE_CLEAN (text), and the last step builds STG_COFFEE_TYPED (real data types).
-- Every step writes the number of rows it changed to the table CLEAN_LOG (shown at the end).
-- RE-RUNNABLE: the working tables and the log are dropped and rebuilt each time.

SET SERVEROUTPUT ON
SET LINESIZE 200 PAGESIZE 100
SHOW USER
SHOW CON_NAME

BEGIN
  FOR t IN (SELECT column_value AS tname FROM TABLE(sys.odcivarchar2list('CLEAN_LOG','STG_COFFEE_CLEAN','STG_COFFEE_TYPED'))) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'DROP TABLE ' || t.tname || ' PURGE';
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE != -942 THEN RAISE; END IF;
    END;
  END LOOP;
END;
/

CREATE TABLE clean_log (
  step_no      NUMBER(3)     CONSTRAINT nn_clean_log_step NOT NULL,
  step_name    VARCHAR2(120) CONSTRAINT nn_clean_log_name NOT NULL,
  rows_changed NUMBER(8)     CONSTRAINT nn_clean_log_rows NOT NULL,
  note         VARCHAR2(300),
  logged_at    DATE DEFAULT SYSDATE CONSTRAINT nn_clean_log_at NOT NULL,
  CONSTRAINT pk_clean_log PRIMARY KEY (step_no)
) TABLESPACE coffee_data;

-- ---------- Step 0: work on a copy of the raw staging table ----------
CREATE TABLE stg_coffee_clean TABLESPACE coffee_data AS SELECT * FROM stg_coffee_raw;

INSERT INTO clean_log (step_no, step_name, rows_changed, note)
SELECT 0, 'Copy raw staging rows to STG_COFFEE_CLEAN', COUNT(*), 'raw table left untouched' FROM stg_coffee_clean;

-- ---------- Step 1: remove the [LF] marker (line breaks set aside in Task 7) ----------
DECLARE
  n NUMBER; cells NUMBER;
BEGIN
  SELECT SUM( (CASE WHEN owner_1 LIKE '%[LF]%' THEN 1 ELSE 0 END)
            + (CASE WHEN grading_date LIKE '%[LF]%' THEN 1 ELSE 0 END)
            + (CASE WHEN expiration LIKE '%[LF]%' THEN 1 ELSE 0 END)
            + (CASE WHEN in_country_partner LIKE '%[LF]%' THEN 1 ELSE 0 END)
            + (CASE WHEN certification_body LIKE '%[LF]%' THEN 1 ELSE 0 END) )
  INTO cells FROM stg_coffee_clean;
  UPDATE stg_coffee_clean
  SET owner_1 = REPLACE(owner_1,'[LF]',''), grading_date = REPLACE(grading_date,'[LF]',''),
      expiration = REPLACE(expiration,'[LF]',''), in_country_partner = REPLACE(in_country_partner,'[LF]',''),
      certification_body = REPLACE(certification_body,'[LF]','')
  WHERE owner_1 LIKE '%[LF]%' OR grading_date LIKE '%[LF]%' OR expiration LIKE '%[LF]%'
     OR in_country_partner LIKE '%[LF]%' OR certification_body LIKE '%[LF]%';
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (1, 'Remove [LF] line-break marker', n, cells || ' cells in ' || n || ' records');
  COMMIT;
END;
/

-- ---------- Step 2: trim leading and trailing spaces in every text column ----------
DECLARE
  v_set VARCHAR2(8000); v_where VARCHAR2(8000); n NUMBER;
BEGIN
  SELECT LISTAGG(column_name || ' = TRIM(' || column_name || ')', ', ') WITHIN GROUP (ORDER BY column_id),
         LISTAGG(column_name || ' <> TRIM(' || column_name || ')', ' OR ') WITHIN GROUP (ORDER BY column_id)
  INTO v_set, v_where
  FROM user_tab_columns WHERE table_name = 'STG_COFFEE_CLEAN';
  EXECUTE IMMEDIATE 'UPDATE stg_coffee_clean SET ' || v_set || ' WHERE ' || v_where;
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (2, 'Trim spaces in all 44 columns', n, 'rows with at least one padded value');
  COMMIT;
END;
/

-- ---------- Step 3: placeholder text (None, -, NA, N/A, unknown) becomes NULL ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_clean SET
      farm_name = CASE WHEN LOWER(farm_name) IN ('none','-','na','n/a','unknown') THEN NULL ELSE farm_name END,
      lot_number = CASE WHEN LOWER(lot_number) IN ('none','-','na','n/a','unknown') THEN NULL ELSE lot_number END,
      mill = CASE WHEN LOWER(mill) IN ('none','-','na','n/a','unknown') THEN NULL ELSE mill END,
      ico_number = CASE WHEN LOWER(ico_number) IN ('none','-','na','n/a','unknown') THEN NULL ELSE ico_number END,
      company = CASE WHEN LOWER(company) IN ('none','-','na','n/a','unknown') THEN NULL ELSE company END,
      region = CASE WHEN LOWER(region) IN ('none','-','na','n/a','unknown') THEN NULL ELSE region END,
      producer = CASE WHEN LOWER(producer) IN ('none','-','na','n/a','unknown') THEN NULL ELSE producer END,
      owner = CASE WHEN LOWER(owner) IN ('none','-','na','n/a','unknown') THEN NULL ELSE owner END,
      color = CASE WHEN LOWER(color) IN ('none','-','na','n/a','unknown') THEN NULL ELSE color END,
      variety = CASE WHEN LOWER(variety) IN ('none','-','na','n/a','unknown') THEN NULL ELSE variety END
  WHERE LOWER(farm_name) IN ('none','-','na','n/a','unknown')
      OR LOWER(lot_number) IN ('none','-','na','n/a','unknown')
      OR LOWER(mill) IN ('none','-','na','n/a','unknown')
      OR LOWER(ico_number) IN ('none','-','na','n/a','unknown')
      OR LOWER(company) IN ('none','-','na','n/a','unknown')
      OR LOWER(region) IN ('none','-','na','n/a','unknown')
      OR LOWER(producer) IN ('none','-','na','n/a','unknown')
      OR LOWER(owner) IN ('none','-','na','n/a','unknown')
      OR LOWER(color) IN ('none','-','na','n/a','unknown')
      OR LOWER(variety) IN ('none','-','na','n/a','unknown');
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (3, 'Placeholder text to NULL', n, 'columns: farm, lot_number, mill, ico_number, company, region, producer, owner, color, variety');
  COMMIT;
END;
/

-- ---------- Step 4: merge the three United States labels into one ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_clean SET country_of_origin = 'United States' WHERE country_of_origin LIKE 'United States (%';
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (4, 'Merge United States (Hawaii) and (Puerto Rico) into United States', n, 'three labels become one');
  COMMIT;
END;
/

-- ---------- Step 5: repair the damaged Cote d'Ivoire spelling ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_clean SET country_of_origin = 'Cote d''Ivoire' WHERE country_of_origin LIKE 'Cote d%Ivoire';
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (5, 'Repair damaged country spelling (Cote d''Ivoire)', n, 'a stray ? replaced the apostrophe');
  COMMIT;
END;
/

-- ---------- Step 6: merge colour spellings ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_clean SET color = 'Bluish-Green' WHERE color = 'Blue-Green';
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (6, 'Merge Blue-Green into Bluish-Green', n, 'same colour, two spellings');
  COMMIT;
END;
/

-- ---------- Step 7: merge spelling variants of names (case, accents, repeated spaces) ----------
DECLARE
  n NUMBER; p1 NUMBER; p2 NUMBER; f1 NUMBER; f2 NUMBER; o1 NUMBER; o2 NUMBER;
BEGIN
  SELECT COUNT(DISTINCT producer), COUNT(DISTINCT farm_name), COUNT(DISTINCT owner)
  INTO p1, f1, o1 FROM stg_coffee_clean;
  UPDATE stg_coffee_clean SET
      farm_name = TRANSLATE(LOWER(REGEXP_REPLACE(farm_name, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn'),
      owner = TRANSLATE(LOWER(REGEXP_REPLACE(owner, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn'),
      producer = TRANSLATE(LOWER(REGEXP_REPLACE(producer, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn'),
      mill = TRANSLATE(LOWER(REGEXP_REPLACE(mill, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn'),
      company = TRANSLATE(LOWER(REGEXP_REPLACE(company, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn'),
      region = TRANSLATE(LOWER(REGEXP_REPLACE(region, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn')
  WHERE farm_name <> TRANSLATE(LOWER(REGEXP_REPLACE(farm_name, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn')
      OR owner <> TRANSLATE(LOWER(REGEXP_REPLACE(owner, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn')
      OR producer <> TRANSLATE(LOWER(REGEXP_REPLACE(producer, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn')
      OR mill <> TRANSLATE(LOWER(REGEXP_REPLACE(mill, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn')
      OR company <> TRANSLATE(LOWER(REGEXP_REPLACE(company, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn')
      OR region <> TRANSLATE(LOWER(REGEXP_REPLACE(region, '\s+', ' ')), UNISTR('\00E1\00E0\00E2\00E4\00E3\00E9\00E8\00EA\00EB\00ED\00EC\00EE\00EF\00F3\00F2\00F4\00F6\00F5\00FA\00F9\00FB\00FC\00E7\00F1'), 'aaaaaeeeeiiiiooooouuuucn');
  n := SQL%ROWCOUNT;
  SELECT COUNT(DISTINCT producer), COUNT(DISTINCT farm_name), COUNT(DISTINCT owner)
  INTO p2, f2, o2 FROM stg_coffee_clean;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (7, 'Name variants: lower case, no accents, single spaces', n,
          'distinct producers ' || p1 || ' to ' || p2 || '; farms ' || f1 || ' to ' || f2 || '; owners ' || o1 || ' to ' || o2);
  COMMIT;
END;
/

-- ---------- Step 8: remove duplicate rows (same values in every column except row_id) ----------
DECLARE
  v_cols VARCHAR2(8000); n NUMBER;
BEGIN
  SELECT LISTAGG(column_name, ', ') WITHIN GROUP (ORDER BY column_id)
  INTO v_cols FROM user_tab_columns
  WHERE table_name = 'STG_COFFEE_CLEAN' AND column_name <> 'ROW_ID';
  EXECUTE IMMEDIATE
    'DELETE FROM stg_coffee_clean WHERE ROWID IN (' ||
    'SELECT rid FROM (SELECT ROWID AS rid, ROW_NUMBER() OVER (PARTITION BY ' || v_cols ||
    ' ORDER BY TO_NUMBER(row_id)) AS rn FROM stg_coffee_clean) WHERE rn > 1)';
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (8, 'Remove duplicate rows', n, 'rows deleted; the first row of each group is kept');
  COMMIT;
END;
/

-- ---------- Step 9: convert text to real data types (STG_COFFEE_TYPED) ----------
CREATE TABLE stg_coffee_typed TABLESPACE coffee_data AS
SELECT TO_NUMBER(row_id DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') + 1                                   AS lot_id,
       species, owner, country_of_origin, farm_name, lot_number, mill, ico_number, company, region, producer,
       variety, processing_method,
       CAST(TO_NUMBER(number_of_bags DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(6))             AS number_of_bags,
       CASE WHEN bag_weight IS NULL THEN NULL
            WHEN LOWER(bag_weight) LIKE '%lbs%' AND LOWER(bag_weight) NOT LIKE '%kg%'
                 THEN ROUND(TO_NUMBER(REGEXP_SUBSTR(bag_weight, '[0-9]+(\.[0-9]+)?') DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') * 0.45359237, 2)
            ELSE ROUND(TO_NUMBER(REGEXP_SUBSTR(bag_weight, '[0-9]+(\.[0-9]+)?') DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,'''), 2) END AS bag_weight_kg,
       CAST(TO_NUMBER(REGEXP_SUBSTR(harvest_year, '(19|20)[0-9]{2}') DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4)) AS harvest_year,
       TO_DATE(REGEXP_REPLACE(grading_date, '(\d+)(st|nd|rd|th)', '\1') DEFAULT NULL ON CONVERSION ERROR, 'Month DD, YYYY', 'NLS_DATE_LANGUAGE=AMERICAN')                                  AS grading_date,
       TO_DATE(REGEXP_REPLACE(expiration, '(\d+)(st|nd|rd|th)', '\1') DEFAULT NULL ON CONVERSION ERROR, 'Month DD, YYYY', 'NLS_DATE_LANGUAGE=AMERICAN')                                    AS expiration_date,
       CAST(TO_NUMBER(aroma DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))        AS aroma,
       CAST(TO_NUMBER(flavor DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))       AS flavor,
       CAST(TO_NUMBER(aftertaste DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))   AS aftertaste,
       CAST(TO_NUMBER(acidity DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))      AS acidity,
       CAST(TO_NUMBER(body DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))         AS body,
       CAST(TO_NUMBER(balance DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))      AS balance,
       CAST(TO_NUMBER(uniformity DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))   AS uniformity,
       CAST(TO_NUMBER(clean_cup DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))    AS clean_cup,
       CAST(TO_NUMBER(sweetness DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2))    AS sweetness,
       CAST(TO_NUMBER(cupper_points DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4,2)) AS cupper_points,
       CAST(TO_NUMBER(total_cup_points DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(5,2)) AS total_cup_points,
       CAST(TO_NUMBER(moisture DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(5,4))     AS moisture_pct,
       CAST(TO_NUMBER(category_one_defects DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4)) AS category_one_defects,
       CAST(TO_NUMBER(category_two_defects DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4)) AS category_two_defects,
       CAST(TO_NUMBER(quakers DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(4))        AS quakers,
       color, certification_body, certification_address, certification_contact,
       CAST(TO_NUMBER(altitude_low_meters DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(8,2))  AS altitude_low_m,
       CAST(TO_NUMBER(altitude_high_meters DEFAULT NULL ON CONVERSION ERROR, '99999999.999999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS NUMBER(8,2)) AS altitude_high_m
FROM   stg_coffee_clean;

DECLARE
  n NUMBER; bad NUMBER; lbs NUMBER; nounit NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM stg_coffee_typed;
  SELECT COUNT(*) INTO lbs FROM stg_coffee_clean WHERE LOWER(bag_weight) LIKE '%lbs%' AND LOWER(bag_weight) NOT LIKE '%kg%';
  SELECT COUNT(*) INTO nounit FROM stg_coffee_clean WHERE bag_weight IS NOT NULL AND LOWER(bag_weight) NOT LIKE '%lb%' AND LOWER(bag_weight) NOT LIKE '%kg%';
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (9, 'Convert text to numbers and dates (STG_COFFEE_TYPED)', n,
          lbs || ' bag weights converted from pounds to kg; ' || nounit || ' weights with no unit taken as kg');
  SELECT COUNT(*) INTO bad FROM stg_coffee_typed WHERE grading_date IS NULL OR expiration_date IS NULL;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (10, 'Dates that could not be converted (should be 0)', bad, 'grading_date or expiration_date is NULL');
  COMMIT;
END;
/

-- ---------- Step 11: harvest year range (1990 to 2030) ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_typed SET harvest_year = NULL WHERE harvest_year NOT BETWEEN 1990 AND 2030;
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (11, 'Harvest year outside 1990-2030 set to NULL', n, 'matches ck_lot_harvest_year');
  COMMIT;
END;
/

-- ---------- Step 12: impossible altitudes (above 5,000 m) become NULL ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_typed
  SET altitude_low_m  = CASE WHEN altitude_low_m  > 5000 THEN NULL ELSE altitude_low_m  END,
      altitude_high_m = CASE WHEN altitude_high_m > 5000 THEN NULL ELSE altitude_high_m END
  WHERE altitude_low_m > 5000 OR altitude_high_m > 5000;
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (12, 'Altitude above 5000 m set to NULL', n, 'typing errors in the source (up to 190,164 m)');
  COMMIT;
END;
/

-- ---------- Step 13: swap altitude values when low is above high ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_typed
  SET altitude_low_m = altitude_high_m, altitude_high_m = altitude_low_m
  WHERE altitude_low_m > altitude_high_m;
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (13, 'Swap altitude low and high when reversed', n, 'matches ck_lot_altitude');
  COMMIT;
END;
/

-- ---------- Step 14: moisture 0 means "not measured" and becomes NULL ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_typed SET moisture_pct = NULL WHERE moisture_pct = 0;
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (14, 'Moisture 0 (not measured) set to NULL', n, 'decision recorded in the data dictionary');
  COMMIT;
END;
/

-- ---------- Step 15: bag weight 0 means "not recorded" and becomes NULL ----------
DECLARE
  n NUMBER;
BEGIN
  UPDATE stg_coffee_typed SET bag_weight_kg = NULL WHERE bag_weight_kg <= 0;
  n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed, note)
  VALUES (15, 'Bag weight 0 (not recorded) set to NULL', n, 'matches ck_lot_bag_weight_kg (> 0); the column allows NULL');
  COMMIT;
END;
/

-- ---------- Cleaning report ----------
COL step_name FORMAT A62
COL note FORMAT A70
COL logged FORMAT A19
SELECT step_no, step_name, rows_changed, note, TO_CHAR(logged_at, 'YYYY-MM-DD HH24:MI:SS') AS logged FROM clean_log ORDER BY step_no;
SELECT COUNT(*) AS raw_rows FROM stg_coffee_raw;
SELECT COUNT(*) AS clean_rows FROM stg_coffee_typed;
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
