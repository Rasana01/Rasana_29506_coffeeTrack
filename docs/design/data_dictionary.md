# CoffeeTrack - Data Dictionary (Phase IV)

| | |
|---|---|
| **Student** | NDAGIJIMANA RASANA Bonte, ID 29506, Group C |
| **Project** | CoffeeTrack (coffee cupping and quality grading) |
| **Database** | Oracle 21c XE, PDB `wed_29506_rasana_coffee_db`, schema `RASANA_ADMIN` |
| **Storage** | Tables in tablespace `COFFEE_DATA`; indexes in `COFFEE_IDX` |
| **ERD** | `erd.png` (source `erd.dot`) in this folder; it matches the tables below exactly |

This file extends the Phase II data dictionary with Oracle data types, a justification for every table, the referential rules and the foreign-key decision table. It describes the 18 tables created by `database/ddl/01_create_tables.sql` and `02_constraints.sql`. GRADE, CUPPER and QUALITY_ALERT are extension tables from the Phase I process and have no raw data.

![Final ERD](erd.png)

## 1. Tables at a glance (in creation order, parents first)

| Level | Tables |
|---|---|
| 1 (no parent) | COUNTRY, SPECIES, FARM, OWNER, PRODUCER, MILL, COMPANY, VARIETY, PROCESSING_METHOD, CERTIFICATION_BODY, SCORE_ATTRIBUTE, GRADE, CUPPER |
| 2 | REGION |
| 3 | LOT |
| 4 | CUPPING_ASSESSMENT |
| 5 | ASSESSMENT_SCORE, QUALITY_ALERT |

Totals: 18 tables, 70 columns, 18 primary keys, 17 foreign keys, 15 unique constraints, 13 check constraints and 49 NOT NULL constraints (112 table constraints).

**Constraint status note:** All 112 table constraints are ENABLED and VALIDATED. Oracle also reports one system-generated read-only view constraint on `VW_COFFEE_LOT_READONLY` as ENABLED and NOT VALIDATED. This is expected for the `WITH READ ONLY` view and is not one of the 112 table constraints.

## 2. Naming rules used

| Constraint | Pattern | Example |
|---|---|---|
| Primary key | `pk_<table>` | `pk_lot` |
| Foreign key | `fk_<child>_<parent>` | `fk_lot_region` |
| Unique | `uq_<table>_<column>` | `uq_country_name` |
| Check | `ck_<table>_<column>` | `ck_lot_harvest_year` |
| Not null | `nn_<table>_<column>` | `nn_lot_number_of_bags` |
| Index | `idx_<table>_<column>` | `idx_lot_region_id` |
| View | `vw_<purpose>` | `vw_lot_quality_report` |

Oracle limits names to 30 characters, so a few long names are shortened: `fk_assessment_*` stands for CUPPING_ASSESSMENT, `uq_process_method_name` for PROCESSING_METHOD, and `uq_cert_body_identity` covers three columns. Each primary key column is an identity column, and Oracle adds a hidden NOT NULL constraint for it; these are renamed `nn_<table>_key` so that no system-generated `SYS_C` names remain among the table constraints. The separate `WITH READ ONLY` view has one Oracle-generated system constraint, as noted above.

## 3. Tables: purpose, normalization, keys and columns

### 3.1 COUNTRY

**Purpose:** Stores each country where coffee is grown (one row per country, plus an "Unspecified" row for the one lot that has no country).

**Normalization:** Created to remove a repeating value: the country name was repeated on many raw rows. It is the top of the chain LOT → REGION → COUNTRY; storing it here removes a transitive dependency (lot depends on region, region depends on country). Its only non-key column depends on the key alone, so it is in 3NF.

**Keys:** Surrogate key `country_id`: country names can be spelled in several ways in the source (three labels for the United States) and a number is stable. `country_name` is UNIQUE so a country cannot be stored twice.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `country_id` | NUMBER(10) IDENTITY | No | PK `pk_country` (identity; hidden NOT NULL named `nn_country_key`) | Stable identifier used by REGION; a number never changes when a name is corrected. |
| `country_name` | VARCHAR2(100) | No | NOT NULL `nn_country_name`; UNIQUE `uq_country_name` | A country without a name is meaningless, and the same country must not appear twice. |

### 3.2 REGION

**Purpose:** Stores each growing region inside a country.

**Normalization:** Created to remove the transitive dependency lot → region → country. A region name can exist in two countries (6 names do), so the name alone cannot identify a region; the pair (country, region) can. All columns depend on `region_id` only, so the table is in 3NF.

**Keys:** Surrogate key `region_id` because the natural key would be two columns. UNIQUE (`country_id`, `region_name`) keeps the natural rule: no duplicate region inside one country.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `region_id` | NUMBER(10) IDENTITY | No | PK `pk_region` (identity; hidden NOT NULL named `nn_region_key`) | Identifier referenced by LOT. |
| `country_id` | NUMBER(10) | No | FK `fk_region_country` → COUNTRY (NO ACTION); NOT NULL `nn_region_country_id`; part of UNIQUE `uq_region_country_region` | Every region belongs to exactly one country. |
| `region_name` | VARCHAR2(200) | No | NOT NULL `nn_region_name`; part of UNIQUE `uq_region_country_region` | Name of the region; "Unspecified" is used when the source is blank so that LOT.region_id can stay mandatory. |

### 3.3 SPECIES

**Purpose:** Stores the coffee species (Arabica or Robusta).

**Normalization:** Created to remove a repeating value (2 distinct values repeated on 1,339 rows). One descriptive column that depends on the key, so 3NF.

**Keys:** Surrogate key; `species_name` UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `species_id` | NUMBER(10) IDENTITY | No | PK `pk_species` (identity; hidden NOT NULL named `nn_species_key`) | Identifier referenced by LOT. |
| `species_name` | VARCHAR2(30) | No | NOT NULL `nn_species_name`; UNIQUE `uq_species_name` | Name of the species; each species is stored once. |

### 3.4 FARM

**Purpose:** Stores each farm once, so lots only hold a reference to it.

**Normalization:** Created to remove a repeating value: the same farm name appears on many raw rows. The table has one descriptive column that depends only on the key, so it is in 3NF.

**Keys:** Surrogate key; `farm_name` UNIQUE so a farm is stored only once.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `farm_id` | NUMBER(10) IDENTITY | No | PK `pk_farm` (identity; hidden NOT NULL named `nn_farm_key`) | Identifier referenced by LOT (optional link, because the farm is blank on many raw rows). |
| `farm_name` | VARCHAR2(200) | No | NOT NULL `nn_farm_name`; UNIQUE `uq_farm_name` | Farm name as recorded on the lot (trimmed and lower-cased during cleaning). |

### 3.5 MILL

**Purpose:** Stores each mill once, so lots only hold a reference to it.

**Normalization:** Created to remove a repeating value: the same mill name appears on many raw rows. The table has one descriptive column that depends only on the key, so it is in 3NF.

**Keys:** Surrogate key; `mill_name` UNIQUE so a mill is stored only once.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `mill_id` | NUMBER(10) IDENTITY | No | PK `pk_mill` (identity; hidden NOT NULL named `nn_mill_key`) | Identifier referenced by LOT (optional link, because the mill is blank on many raw rows). |
| `mill_name` | VARCHAR2(200) | No | NOT NULL `nn_mill_name`; UNIQUE `uq_mill_name` | Mill name. |

### 3.6 COMPANY

**Purpose:** Stores each company once, so lots only hold a reference to it.

**Normalization:** Created to remove a repeating value: the same company name appears on many raw rows. The table has one descriptive column that depends only on the key, so it is in 3NF.

**Keys:** Surrogate key; `company_name` UNIQUE so a company is stored only once.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `company_id` | NUMBER(10) IDENTITY | No | PK `pk_company` (identity; hidden NOT NULL named `nn_company_key`) | Identifier referenced by LOT (optional link, because the company is blank on many raw rows). |
| `company_name` | VARCHAR2(200) | No | NOT NULL `nn_company_name`; UNIQUE `uq_company_name` | Company name. |

### 3.7 OWNER

**Purpose:** Stores the anonymised owner of a lot. The real owner name is never stored.

**Normalization:** Created to remove a repeating value (315 distinct owners on 1,339 rows). One descriptive column that depends on the key, so 3NF.

**Keys:** Surrogate key; `owner_code` UNIQUE. The code (OWN-nnnn) is a pseudonym generated during cleaning, so personal names are not kept.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `owner_id` | NUMBER(10) IDENTITY | No | PK `pk_owner` (identity; hidden NOT NULL named `nn_owner_key`) | Identifier referenced by LOT. |
| `owner_code` | VARCHAR2(20) | No | NOT NULL `nn_owner_code`; UNIQUE `uq_owner_code` | Pseudonym such as OWN-0001; protects the owner's identity and stays unique. |

### 3.8 PRODUCER

**Purpose:** Stores the anonymised producer of a lot.

**Normalization:** Created to remove a repeating value (the raw dataset contains producer-name variants; cleaning standardises case, accents and spacing, leaving 660 distinct producer records in the final table). One descriptive column depending on the key, so 3NF.

**Keys:** Surrogate key; `producer_code` UNIQUE (pseudonym PRD-nnnn).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `producer_id` | NUMBER(10) IDENTITY | No | PK `pk_producer` (identity; hidden NOT NULL named `nn_producer_key`) | Identifier referenced by LOT. |
| `producer_code` | VARCHAR2(20) | No | NOT NULL `nn_producer_code`; UNIQUE `uq_producer_code` | Pseudonym such as PRD-0001; real names are never stored. |

### 3.9 VARIETY

**Purpose:** Stores the coffee variety (Caturra, Bourbon, Typica, ...).

**Normalization:** Created to remove a repeating value (29 distinct values). 3NF: one descriptive column depending on the key.

**Keys:** Surrogate key; `variety_name` UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `variety_id` | NUMBER(10) IDENTITY | No | PK `pk_variety` (identity; hidden NOT NULL named `nn_variety_key`) | Identifier referenced by LOT (optional: 226 lots have no variety). |
| `variety_name` | VARCHAR2(50) | No | NOT NULL `nn_variety_name`; UNIQUE `uq_variety_name` | Variety name; stored once. |

### 3.10 PROCESSING_METHOD

**Purpose:** Stores how the cherries were processed (Washed / Wet, Natural / Dry, ...).

**Normalization:** Created to remove a repeating value (5 distinct values). 3NF: one descriptive column depending on the key.

**Keys:** Surrogate key `process_id`; `method_name` UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `process_id` | NUMBER(10) IDENTITY | No | PK `pk_processing_method` (identity; hidden NOT NULL named `nn_processing_method_key`) | Identifier referenced by LOT (optional: 170 lots have no method). |
| `method_name` | VARCHAR2(50) | No | NOT NULL `nn_process_method_name`; UNIQUE `uq_process_method_name` | Method name; stored once. |

### 3.11 CERTIFICATION_BODY

**Purpose:** Stores each organisation that certified a grading, with its (hashed) address and contact.

**Normalization:** Created to remove a transitive dependency: address and contact depend on the body, not on the assessment. The raw data shows some bodies with more than one address or contact, so a record is the combination (name, address, contact). That is why those three columns together are UNIQUE. All columns depend on `cert_body_id`, so 3NF.

**Keys:** Surrogate key `cert_body_id`; UNIQUE (`body_name`, `certification_address`, `certification_contact`) prevents duplicate records.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `cert_body_id` | NUMBER(10) IDENTITY | No | PK `pk_certification_body` (identity; hidden NOT NULL named `nn_certification_body_key`) | Identifier referenced by CUPPING_ASSESSMENT. |
| `body_name` | VARCHAR2(200) | No | NOT NULL `nn_cert_body_name`; part of UNIQUE `uq_cert_body_identity` | Name of the certifying body; every assessment needs a body. |
| `certification_address` | VARCHAR2(60) | Yes | part of UNIQUE `uq_cert_body_identity` | Hashed (40-character) address reference from the source; may be missing. |
| `certification_contact` | VARCHAR2(60) | Yes | part of UNIQUE `uq_cert_body_identity` | Hashed contact reference from the source; may be missing. |

### 3.12 SCORE_ATTRIBUTE

**Purpose:** Stores the ten sensory attributes scored in cupping (Aroma, Flavor, Aftertaste, Acidity, Body, Balance, Uniformity, Clean.Cup, Sweetness, Cupper.Points).

**Normalization:** Created to remove a repeating group: the raw file has ten score columns on one row (1NF violation). The attribute names become rows here, and the scores go to ASSESSMENT_SCORE. 3NF: one descriptive column depending on the key.

**Keys:** Surrogate key; `attribute_name` UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `attribute_id` | NUMBER(10) IDENTITY | No | PK `pk_score_attribute` (identity; hidden NOT NULL named `nn_score_attribute_key`) | Identifier used by ASSESSMENT_SCORE. |
| `attribute_name` | VARCHAR2(30) | No | NOT NULL `nn_score_attribute_name`; UNIQUE `uq_score_attribute_name` | Name of the attribute; each attribute exists once. |

### 3.13 GRADE (extension)

**Purpose:** Phase I extension (no raw data): the grade bands used to decide whether a lot meets the quality threshold. In the Phase I process the system assigns a grade from the total score and refers the lot to the Quality Manager when the grade does not meet the required threshold. The threshold is set at 80 points (the lowest "Very Good" band), so a lot graded "Below Specialty" raises a QUALITY_ALERT.

**Normalization:** Created to remove a transitive dependency: the grade depends on the total points, which depend on the assessment. Both columns depend on the key, so 3NF.

**Keys:** Surrogate key; `grade_name` UNIQUE and `min_total_points` UNIQUE, so two grades cannot start at the same score.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `grade_id` | NUMBER(10) IDENTITY | No | PK `pk_grade` (identity; hidden NOT NULL named `nn_grade_key`) | Identifier referenced by CUPPING_ASSESSMENT (optional: empty until graded). |
| `grade_name` | VARCHAR2(50) | No | NOT NULL `nn_grade_name`; UNIQUE `uq_grade_name` | Label of the band (Outstanding, Excellent, Very Good, Below Specialty). |
| `min_total_points` | NUMBER(5,2) | No | NOT NULL `nn_grade_min_points`; UNIQUE `uq_grade_min_points`; CHECK `ck_grade_min_points` (0 to 100) | Lowest total score for the band; a score is out of 100. |

### 3.14 CUPPER (extension)

**Purpose:** Phase I extension (actor, no raw data): the person who performs the cupping, anonymised.

**Normalization:** Created because the cupper is a separate real-world entity from the assessment. One descriptive column depending on the key, so 3NF.

**Keys:** Surrogate key; `cupper_code` UNIQUE (pseudonym).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `cupper_id` | NUMBER(10) IDENTITY | No | PK `pk_cupper` (identity; hidden NOT NULL named `nn_cupper_key`) | Identifier referenced by CUPPING_ASSESSMENT (optional: the raw data does not name the cupper). |
| `cupper_code` | VARCHAR2(20) | No | NOT NULL `nn_cupper_code`; UNIQUE `uq_cupper_code` | Pseudonym of the cupper. |

### 3.15 LOT

**Purpose:** One coffee lot ready for evaluation (the object the Cupper retrieves in Phase I).

**Normalization:** 1NF: ranges were split into single values (altitude low/high, one harvest year). 2NF: lot facts do not depend on the attribute, so scores live in ASSESSMENT_SCORE. 3NF: country is reached through REGION, and farm, owner, producer, mill, company, variety, process and species are looked up by key. Lot facts (origin, bags, weight) are kept apart from grading facts, because one lot can be graded again.

**Keys:** Surrogate key `lot_id`. The raw row number plus 1 is loaded into it (identity is BY DEFAULT so the loader can supply it). `lot_number` and `ico_number` are not unique because they are blank or reused in the source.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `lot_id` | NUMBER(10) IDENTITY | No | PK `pk_lot` (identity; hidden NOT NULL named `nn_lot_key`) | Identifier of the lot; loaded from raw row number + 1. |
| `region_id` | NUMBER(10) | No | FK `fk_lot_region` → REGION (NO ACTION); NOT NULL `nn_lot_region_id` | Where the lot was grown. Blank regions use the country's "Unspecified" region, so the link is always present. |
| `species_id` | NUMBER(10) | No | FK `fk_lot_species` → SPECIES (NO ACTION); NOT NULL `nn_lot_species_id` | Every lot has a species. |
| `farm_id` | NUMBER(10) | Yes | FK `fk_lot_farm` → FARM (SET NULL) | Optional: 359 lots have no farm name. |
| `owner_id` | NUMBER(10) | Yes | FK `fk_lot_owner` → OWNER (SET NULL) | Optional: 7 lots have no owner. |
| `producer_id` | NUMBER(10) | Yes | FK `fk_lot_producer` → PRODUCER (SET NULL) | Optional: blank on 231 lots. |
| `mill_id` | NUMBER(10) | Yes | FK `fk_lot_mill` → MILL (SET NULL) | Optional: blank on 315 lots. |
| `company_id` | NUMBER(10) | Yes | FK `fk_lot_company` → COMPANY (SET NULL) | Optional: blank on 209 lots. |
| `variety_id` | NUMBER(10) | Yes | FK `fk_lot_variety` → VARIETY (SET NULL) | Optional: blank on 226 lots. |
| `process_id` | NUMBER(10) | Yes | FK `fk_lot_processing_method` → PROCESSING_METHOD (SET NULL) | Optional: blank on 170 lots. |
| `lot_number` | VARCHAR2(100) | Yes | — | Lot number given by the owner; kept as text and not unique (1,063 are blank). |
| `ico_number` | VARCHAR2(50) | Yes | — | International Coffee Organization number; kept as text because it holds values such as 2014/2015. |
| `harvest_year` | NUMBER(4) | Yes | CHECK `ck_lot_harvest_year` (1990 to 2030) | Year of harvest (first year when a range is given); the check rejects impossible years. |
| `number_of_bags` | NUMBER(6) | No | NOT NULL `nn_lot_number_of_bags`; CHECK `ck_lot_number_of_bags` (>= 0) | Bags in the lot; zero is allowed because one source row has 0. |
| `bag_weight_kg` | NUMBER(8,2) | Yes | CHECK `ck_lot_bag_weight_kg` (> 0) | Weight of one bag in kg (pounds are converted during cleaning); must be positive when known. Four source lots record a weight of 0, meaning not recorded, so it is loaded as NULL. |
| `altitude_low_m` | NUMBER(8,2) | Yes | CHECK `ck_lot_altitude` (low <= high) | Lowest growing altitude in metres. |
| `altitude_high_m` | NUMBER(8,2) | Yes | CHECK `ck_lot_altitude` (low <= high) | Highest growing altitude in metres; the check blocks swapped values. |

### 3.16 CUPPING_ASSESSMENT

**Purpose:** One cupping and grading record of a lot (Phase I "Cupping Assessment Scores" and "Grading Result").

**Normalization:** Created to keep grading facts (date, total, defects) apart from lot facts, because a lot can be re-scored (the Phase I process loops back). The certification address and contact were moved out to CERTIFICATION_BODY (transitive dependency). `total_cup_points` is derived from the ten scores; it is kept because the source supplies it and is checked against the scores in the validation script, so every column still depends on `assessment_id`.

**Keys:** Surrogate key `assessment_id` (loaded from raw row number + 1), because a lot may have many assessments over time.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `assessment_id` | NUMBER(10) IDENTITY | No | PK `pk_cupping_assessment` (identity; hidden NOT NULL named `nn_cupping_assessment_key`) | Identifier of the assessment. |
| `lot_id` | NUMBER(10) | No | FK `fk_assessment_lot` → LOT (CASCADE); NOT NULL `nn_assessment_lot_id` | The lot that was assessed; an assessment cannot exist without its lot. |
| `cert_body_id` | NUMBER(10) | No | FK `fk_assessment_cert_body` → CERTIFICATION_BODY (NO ACTION); NOT NULL `nn_assessment_cert_body_id` | Body that certified the grading. |
| `grade_id` | NUMBER(10) | Yes | FK `fk_assessment_grade` → GRADE (SET NULL) | Grade from the total score; empty until graded. |
| `cupper_id` | NUMBER(10) | Yes | FK `fk_assessment_cupper` → CUPPER (SET NULL) | Cupper who scored the lot; not in the raw data. |
| `grading_date` | DATE | No | NOT NULL `nn_assessment_grading_date`; CHECK `ck_assessment_dates` | Date the lot was graded. |
| `expiration_date` | DATE | No | NOT NULL `nn_assessment_expiration_date`; CHECK `ck_assessment_dates` (expiration > grading) | Date the certification expires; must be after grading. |
| `total_cup_points` | NUMBER(5,2) | No | NOT NULL `nn_assessment_total_points`; CHECK `ck_assessment_total` (0 to 100) | Total score out of 100. |
| `moisture_pct` | NUMBER(5,4) | Yes | CHECK `ck_assessment_moisture` (0 to 1) | Moisture of the green beans, stored as a fraction (0.12 = 12 %). A source value of 0 means not measured and is loaded as NULL. |
| `category_one_defects` | NUMBER(4) | No | DEFAULT 0; NOT NULL `nn_assessment_defects_one`; CHECK `ck_assessment_defects1` (>= 0) | Count of primary defects; defaults to 0 when none are recorded. |
| `category_two_defects` | NUMBER(4) | No | DEFAULT 0; NOT NULL `nn_assessment_defects_two`; CHECK `ck_assessment_defects2` (>= 0) | Count of secondary defects; defaults to 0. |
| `quakers` | NUMBER(4) | Yes | CHECK `ck_assessment_quakers` (>= 0) | Count of underdeveloped beans; one source value is "NA" and becomes NULL. |
| `color` | VARCHAR2(30) | Yes | — | Colour of the green beans; blank or "None" becomes NULL. |

### 3.17 ASSESSMENT_SCORE

**Purpose:** Junction table: the score one assessment gave to one attribute (13,390 rows = 1,339 assessments × 10 attributes).

**Normalization:** Resolves the many-to-many relationship between CUPPING_ASSESSMENT and SCORE_ATTRIBUTE and removes the repeating group of ten score columns. The only non-key column, `score_value`, depends on the whole composite key (assessment and attribute), so there is no partial dependency: 2NF and 3NF.

**Keys:** Composite primary key (`assessment_id`, `attribute_id`): an assessment can score an attribute only once. No surrogate key is needed.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `assessment_id` | NUMBER(10) | No | PK `pk_assessment_score` (part 1); FK `fk_score_assessment` → CUPPING_ASSESSMENT (CASCADE); NOT NULL `nn_score_assessment_id` | Assessment being scored; scores are deleted with their assessment. |
| `attribute_id` | NUMBER(10) | No | PK `pk_assessment_score` (part 2); FK `fk_score_attribute` → SCORE_ATTRIBUTE (NO ACTION); NOT NULL `nn_score_attribute_id` | Attribute being scored; an attribute in use cannot be deleted. |
| `score_value` | NUMBER(4,2) | No | NOT NULL `nn_score_value`; CHECK `ck_score_value` (0 to 10) | The score given; the cupping scale is 0 to 10. |

### 3.18 QUALITY_ALERT (extension)

**Purpose:** Phase I extension: an alert raised for a lot below the quality threshold, reviewed by the Quality Manager.

**Normalization:** An alert is an event about one assessment, with its own date, status and note, so it is stored separately (an assessment can raise 0 or more alerts). Every column depends on `alert_id` only: 3NF.

**Keys:** Surrogate key `alert_id`; there is no natural key because one assessment can raise several alerts.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| `alert_id` | NUMBER(10) IDENTITY | No | PK `pk_quality_alert` (identity; hidden NOT NULL named `nn_quality_alert_key`) | Identifier of the alert. |
| `assessment_id` | NUMBER(10) | No | FK `fk_alert_assessment` → CUPPING_ASSESSMENT (CASCADE); NOT NULL `nn_alert_assessment_id` | Assessment that triggered the alert; the alert is deleted with it. |
| `alert_date` | DATE | No | DEFAULT SYSDATE; NOT NULL `nn_alert_date` | Date the alert was raised; defaults to today. |
| `status` | VARCHAR2(10) | No | DEFAULT 'Open'; NOT NULL `nn_alert_status`; CHECK `ck_alert_status` (Open, Reviewed, Closed) | Workflow state; the check blocks any other value. |
| `review_note` | VARCHAR2(500) | Yes | — | Quality Manager's follow-up decision; empty until reviewed. |

## 4. Referential actions (Task 4)

### 4.1 What the rules mean in Oracle

| Rule | Oracle support | What happens to the child rows when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | When the parent row is deleted, Oracle automatically deletes all the child rows that point to it. | Use it when the child has no meaning without its parent, such as the ten scores of an assessment. It keeps the data clean but can remove a lot of rows at once, so it is only for dependent detail rows. |
| ON DELETE SET NULL | Supported (the FK column must allow NULL) | When the parent row is deleted, the child rows stay, but their FK column is set to NULL. | Use it when the link is optional and the child still has value alone, such as a lot whose mill is removed. |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (write no clause). The RESTRICT keyword is not supported in Oracle. | Oracle refuses to delete a parent row that still has children and raises an error (ORA-02292); nothing changes. | Use it for reference data or history that must never be lost, such as a certification body that has graded lots. The user must first handle the children on purpose. |
| ON UPDATE CASCADE | Not supported in Oracle | Not available; changing a parent key value that is referenced is rejected. | Not applicable; see section 4.3 for how key changes are handled. |

### 4.2 Foreign-key decision table (every foreign key)

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| `fk_region_country` | REGION | COUNTRY | NO ACTION | A country that has regions must not disappear; the regions would lose their country. |
| `fk_lot_region` | LOT | REGION | NO ACTION | The origin of a lot must never be lost. |
| `fk_lot_species` | LOT | SPECIES | NO ACTION | A lot always needs its species; a species in use cannot be removed. |
| `fk_lot_farm` | LOT | FARM | SET NULL | The farm is optional; the lot stays on record if the farm record is removed. |
| `fk_lot_owner` | LOT | OWNER | SET NULL | The owner is optional; the lot stays on record without it. |
| `fk_lot_producer` | LOT | PRODUCER | SET NULL | The producer is optional; the lot stays on record without it. |
| `fk_lot_mill` | LOT | MILL | SET NULL | The mill is optional; the lot stays on record without it. |
| `fk_lot_company` | LOT | COMPANY | SET NULL | The company is optional; the lot stays on record without it. |
| `fk_lot_variety` | LOT | VARIETY | SET NULL | The variety is optional (226 lots have none); the lot stays on record. |
| `fk_lot_processing_method` | LOT | PROCESSING_METHOD | SET NULL | The processing method is optional; the lot stays on record. |
| `fk_assessment_lot` | CUPPING_ASSESSMENT | LOT | CASCADE | An assessment cannot exist without the lot it assesses. |
| `fk_assessment_cert_body` | CUPPING_ASSESSMENT | CERTIFICATION_BODY | NO ACTION | Certified grading history must never be lost. |
| `fk_assessment_grade` | CUPPING_ASSESSMENT | GRADE | SET NULL | If a grade band is removed, the assessment goes back to "not graded" but is kept. |
| `fk_assessment_cupper` | CUPPING_ASSESSMENT | CUPPER | SET NULL | The cupper is optional; the assessment stays if the cupper record is removed. |
| `fk_score_assessment` | ASSESSMENT_SCORE | CUPPING_ASSESSMENT | CASCADE | A score belongs to exactly one assessment and means nothing alone. |
| `fk_score_attribute` | ASSESSMENT_SCORE | SCORE_ATTRIBUTE | NO ACTION | An attribute that has scores cannot be deleted, or the scores would lose their meaning. |
| `fk_alert_assessment` | QUALITY_ALERT | CUPPING_ASSESSMENT | CASCADE | An alert has no meaning without the assessment that raised it. |

Summary: 3 CASCADE, 9 SET NULL and 5 NO ACTION (Oracle lists each rule in the `delete_rule` column of `USER_CONSTRAINTS`). The demonstrations are in `database/tests/09_cascade_tests.sql`.

### 4.3 How key updates are handled without ON UPDATE CASCADE

1. Every primary key is a surrogate identity number that has no business meaning, so it never needs to change.
2. When a real-world value changes (a farm is renamed, a country name is corrected), only the descriptive column of the one parent row is updated; no child row is touched because children store the number, not the name.
3. If a key value ever must change, the safe order is: insert a new parent row, update the child rows to point to it, then delete the old parent row.
4. Alternatively the foreign key can be created `DEFERRABLE INITIALLY DEFERRED`, so the parent and children are updated in one transaction and Oracle checks the rule only at COMMIT.
5. Oracle rejects a direct update of a referenced key with ORA-02292, so the design avoids the need for it.

## 5. Design decisions beyond the basics

| Decision | Reason |
|---|---|
| Identity columns are `GENERATED BY DEFAULT` | The loader can supply the raw row number + 1 as `lot_id` and `assessment_id`, while new rows still get automatic numbers. |
| `moisture_pct` stored as a fraction (0 to 1) | The source values (e.g. 0.12) are fractions; the CHECK rejects values over 1, and a source 0 (not measured) becomes NULL. |
| `total_cup_points` kept although it is the sum of the ten scores | The source supplies it; a CHECK cannot sum rows from another table, so the validation script compares it with the scores (4 source rows differ by more than a 0.02 rounding tolerance and are reported). |
| Owner, producer and cupper stored as pseudonym codes | Real names must not be kept; the code is unique and still identifies the same person across lots. |
| "Unspecified" country and region rows | Region and species must stay mandatory on LOT, so blanks are mapped to an explicit row instead of leaving the link empty. |
| CHECK ranges on dates, years, scores and status | They stop impossible values (expiry before grading, scores over 10, a status other than Open, Reviewed or Closed) at the door. |
| DEFAULT values: defects = 0, alert_date = SYSDATE, status = 'Open' | A new row is valid without the user typing the obvious value. |
| GRADE bands: Below Specialty 0, Very Good 80, Excellent 85, Outstanding 90 | Phase I names a "required quality threshold" but gives no number, so the industry specialty line of 80 points is used. Lots below it (187 of 1,339) are referred to the Quality Manager as alerts. Changing the threshold only means changing the GRADE rows, not the table. |
