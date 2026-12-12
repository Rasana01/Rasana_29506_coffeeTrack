# CoffeeTrack - Coffee Quality Traceability and Cupping Assessment Database

| Item | Details |
|---|---|
| Student | NDAGIJIMANA RASANA Bonte |
| Student ID | 29506 |
| Group | D |
| Project name | CoffeeTrack |
| Course | INSY 8311 - Database Development with PL/SQL |
| Database platform | Oracle Database 21c Express Edition (XE) |
| Pluggable database | `wed_29506_rasana_coffee_db` |
| Database user (schema) | `RASANA_ADMIN` |
| Data tablespace / index tablespace | `COFFEE_DATA` / `COFFEE_IDX` |
| Repository | https://github.com/Rasana01/Rasana_29506_coffeeTrack |

## 1. Project overview

CoffeeTrack is a relational database that supports coffee traceability, quality assessment and cupping evaluation. It stores where each coffee lot comes from (country, region, farm, mill, company, producer, owner), how it was processed, and how it scored in cupping, and it raises a quality alert when a lot falls below the quality threshold.

The database was built in Oracle 21c XE with a normalized (3NF) design, named integrity constraints, referential actions, indexes, views, and a staged cleaning and loading process. It holds the CQI Coffee Quality Database: 1,339 coffee lots, 1,339 cupping assessments and 13,390 individual attribute scores.

## 2. Objectives

1. Design a relational database for coffee traceability and quality assessment.
2. Draw an Entity Relationship Diagram (ERD) that matches the Oracle tables exactly.
3. Normalize the design to Third Normal Form (3NF) and justify every table.
4. Implement primary keys, foreign keys, unique, check, NOT NULL and default constraints, all named.
5. Choose and demonstrate referential actions (CASCADE, SET NULL, NO ACTION).
6. Import, stage, clean, convert and load the source data, parent tables first.
7. Create indexes and compare execution plans.
8. Create views for reporting, summaries and read-only access.
9. Validate the database with controlled constraint tests and validation queries.

## 3. Business process model (Phase I)

The Coffee Cupping and Quality Grading process describes how cuppers retrieve a lot, score it, and record the assessment. The system checks for duplicate assessments and validates the scores. When the scores are valid it calculates the total and assigns a grade, then checks the grade against the required quality threshold. A lot that meets the threshold is saved as a final grading result; a lot that does not is referred to the Quality Manager.

- Editable draw.io process diagram: [Open the original CoffeeTrack process model](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Coffee_Cupping_Quality_Grading_Diagram.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%22ESy60fq7bCtZewSS65gw%22%3E7V1td6K6Fv41%2FVgX7%2BjHVtu5c1d7pmfsPXN6v9wVJVVukTgQq86vP0kgAiEgKiid0tWZSggBkr2f%2FeydnXilDxebLwFYzh%2BRA70rTXE2V%2FroStNUfaCTP7RkG5UMVDUqmAWuE1dKCsbuLxgXKnHpynVgmKmIEfKwu8wWTpHvwynOlIEgQOtstVfkZe%2B6BDOYKxhPgZcv%2FeE6eB6V9jU7Kf8XdGdzfmfVGkRnFoBXjt8knAMHrVNF%2Bt2VPgwQwtGnxWYIPdp5vF%2Bi6%2B4Lzu4eLIA%2BrnLBj%2F%2F%2BAA%2B%2Fvn9By2%2F6%2F6Cx%2Frl5ebiWtBIXhXjL%2ByBcuwsP%2BOTodjp3PecBbNGK1g4xmL7xo9sAhmT4nnhTqlD0CKhQKKR0jgL3F%2FIx8OJqpJ0Ax2OvZWuM6S34dXjBr3glJ%2BMLVNKTt0sYuAuIYTBegqnrz0i5QYpBMOW1bHIYvdk78Fbxm11plkcffUrklnye0c9D9PoKyZEyXC2XtCkiSL5D%2Fv9zBTwXb8knIusOOxNdTfo83UB8FxhguEl1aTwqXyAiDxrQZuYpwTHNWEzWiZSpuh4Xxu3wOlyX4kMQy%2Fhs13QiBuRDLAkHSIWWl4oy6ZGLSsmg7h%2FP3EjRwYDBUV2rDsq6Nu5Lram%2BNCv2pZbryyVyfcwex7wlv0pPNUhjw93fK5PUGrIz0XG2rG%2FKa6usVGyB147%2FCm2rQhl%2FklztbNvkl8jBHCzpGy02M2oiepPlwu%2FBd9YbaRGgo%2BoS4H0AE%2Bg9odDFLvLJuQnCGC1IBY%2BeuCVwMAvQyneGyEMB6yn9lf2k2rjx3Bm9FqMlRYH4aEruSWQohRakkAwhsSXwKSm6JXDmuT4c7kwKFVYQLqODV3cDnaRWBIO%2BAwJaGG4XE0TfaAZ9GFBJjx471Tx7WccNSGvRC%2FoooGJZjE5UOTKiYf1cIX7iOmRqc0MqmMsNa4afziGah2g7AQTOltnCgBrOCOV6KTCL7ncCmOl5hROQTNA%2Boynt4zQCOjkzX1Ef0SqYwpJ6Vk5v6b3G8SEdWjRDPvDuktJbJr9UiJhkJXUeEJVXJiD%2FhxhvY0QEK4yyugI3Lv479fmFNkX0LjoacUPLDrapg7QY0jIHvoKVhx%2FkmhVxo1iAgeNEdpX0qGLsJIOA%2FAyW9eNALi4B9AB237ODUvvwW%2FWBrybDWFmZnS%2BMIFfbj8NRmS1CsC3DYFmZJimUNimzAcJDFoM3BuEbNdLruYshJVy0xpqcZ4xvirnw78T8NoxNu2D1p5QNEAwNdqK8pFQrks0p8jywDN0Ja4uW0Ps%2BguCN1QeTEAdgiusATqsAOIm6EJBcUC6YJ4U3YQjDcEEEq1bsNOyemUNPO4ueaj8Ln7rKxq0RFerXCKBft39%2Bmz34%2FX%2B%2Fvf01cMfPP51HyAnSmQHUJ33zN0dGepCCUHqYYCg72qaPLoCi1iVRdNCh6GdG0axvexiy2gXI%2Bh1OUeBk8HRMSmBIZdFPA%2B4zeTz6rEUQW58LXgV5tTMir24fC72DUkiF3gSt02gqOt8ZnHTuXY877MylTx2Ts%2FF1luDw02MHhHOG0Wp88AQwAU2flUToRxq4oUE65gUlUQOhLIv2p6BtEewbLDx0MPBXBG%2FdkuhWZThPRy2sEj%2BJNUd6DmxTFWIATu72RAsSebaz4qz2e7YtCG7UpPxyK3t5nyFk%2BgEj6x9flQ5OCg3t4i%2BFLUW9nGuJadauC09QtuNdBSm6OwADbSeISTRjF4PYG%2B7IRS3kwQ1uFMys4kqjDo1A%2FKAo6iBhyimYbxzOrXwQwsiCuSHGAGtAcinFPZQyJ7JFXlgIk8noArHh6A1yCIxR85XgtFC0V6QWruNICPbJDpaqFAnJ97ub57uGY0%2BWEHtSs8Nu1xB8kg67VaPrVBZbvkzsKYk3vaTOXCr2VOZaHmd3C21szniphmBFrWOtoLWnofqMYFl%2FdY7e53T0qBlhs5o1u3o4cOE7TDt1D2wi4qtPo2uAEZ%2B9fEB8uIYcvL7ZhH8n1TZuqTp1%2B5zq1gjpRgF9R2lgpR0BFNHjVGtgX3KPrqJ21ZfEcDJNLhpVaTxMGW9DDBd1cudqmRKNjZhalR%2FrHSD%2BjoBYVU36hWqSBlZJO%2FlL%2FiIusQMwrT5eTRYuxqQDJJCZxsazT%2FdpioCZWq8GTiJXQaNTwc%2Bsgk3M9QyBN115kZI9I2o5c%2BykJeTEaCwLUK3qWnd61elVRb0a0WDagqYgpuhhNkm5LYplCqxfs5uzYEfPmnLV2xd15TbyY6b8fbTMlwg5z5D6Io%2FRHB3DryxN%2FUtK06WD%2BKfG4g%2Bd77YG2fgez6Qrisjn5scVQaTKZsdF0BPZRcPRfD2WrHhpFJhw%2BZLEHUuFXxBNNthZcTpgYpGuCAKJJc2yG2roXX9OhAw%2Fs5nPKHfkZJRJWeQ%2FUGUrJxXF%2BJJrpafqlpUZYB6orTBzxKsQsx3CRhIaOK7UxzhF2lhGOqtQzF3dHMssJJT76GMxU5wR%2F2MNtkJ604XWnARztJiswr1rTpIlJjw7ii8viY9n6%2Bcte1e4mXqrkMnqGVM%2FivKmR4gl8uE5ZPATU9MFpJIel%2F7c8VQ8J5gwZ%2Bsy789AVyXr7MwsWbVE3NZzyUj1sdVB4%2Fyiy6%2BuwjL7Z2KZ8gm%2B2rG6iw58luhAUTB8DNiU%2B73rs4Dbbsmy8h2GRJlaEhiw43TTs%2BRTV50RrKBl3VLcdi7FhX5mFW4UICPUL0nFvWRKbF4JlWghBJ10agHzGQjMRzcaUkVD4oJWVEUuwzTBOsR07kAO8FXm5ZvgvpKJ%2BhF51AkIzxGMlSQ9C2PcHwjstqn0Ju3oIe6SnutPeu4Lc8h2PU6NdOSNpn0a7cIxUzsdNN3FSY8IwSf%2B0Ev6XMuco4g4XSoEr9ZI27pAVhfIOmSK9YamJsQRqzCVHxTytarvNH%2BoLYErMVOvjkQ9%2BcRAnVGrUqXv5ljPEv0yLgnw3Bk4fp5Kvt75Y89TbWFYGSb2TFRphq0Xj12TM1Py8daa5oc8kbhDj3OsslMvSg%2FN40MJHT3s6OFJ9PBrNMvp0j%2BA%2FHNWS490Ect0ZZvrrfw18CPK6ATgFbeFKQrrTPWmIgGm2jRR5C%2F2e0G93QKsL7GsF8N67USmaMqJwcdmivLlu398O33x7D5eafeNLI60iGWatYeNujn1zz6nPoIeZMZ9lDL0I2bYs7vctGJuXRW2C69lqa1c1ySrxkqVsv2TPaO7hzs6R9PIZIywAU0dux%2FLu9v8venXqdnrH83TNi%2FraVunsi95KuLHZl8vNcXplJ6q9dUsLrSJTtn5Qe6Sp7rkqfrJV1HylIxnKREjc1oRVBH3hlWV%2FC6W9YHx0ftyt3xhWntNckkqyqVMsqWeapLlg9yZ5DjEoQxs7UibzBvJXn8tNNCcxbbqnGar6s19boQoYU6XWlpSdT%2BXFu2CpaoFDCDZ2%2BAR%2BGRoglr3vir9Aradp97UBiGGfqy28t0I9tlz%2FaKu%2Bgf4piL9XDsNlA5P5fHu4tVdvHqPy%2FQdvrtwfUX3W11fJ%2Bh54xFobEmQ2qg%2FFFqi3PWoVxe%2F6OIXxcpYtDAoq4PRDsj3HpjNWHpI9GWM9wRHSLXVshUBDdXSM8qpNxjPUI%2BOZ3Dmuo%2F%2FlH8pTtMzFRn6Y5%2BX%2F9S63qSq16Mc7m8Ti97ncebadvzJReXEr8kW6g9Oqs4n%2F4qqC9uLC9X37Cck3ks0lg3vJ3S8iyJR0RZm%2FWdnEw9f1lWLiqpXpwc10vPixCqrE6AyG5idRCdnFMW6u7mvrtT6EUp9TV6irwz2aLXkOzXMnmLT5aqqaVmaxVMMuFqaZ5b9%2BPZHB1oNuWh%2F7EBrTXtpKT3d6me30tq379tZ1yscvQdgVdy7bGjmZG6S4hfaZRe0CshnKWDAvtkvh3zayLYUOZ05Pe81QT7dtPp18xlxS0K7nHGIyUaH1ic%2FsRcvJSm1bVYoSdfMx6RbmixW284A%2F3kanf%2Fr0IQQjFb2JZMFPh45DBB9k0QkaIzhkfiotMY%2F%3C%2Fdiagram%3E%3C%2Fmxfile%3E)
- Process diagram (PDF): [Coffee_Cupping_Quality_Grading_Diagram.pdf.pdf](docs/business_process/Coffee_Cupping_Quality_Grading_Diagram.pdf.pdf)
- Process explanation (PDF): [Coffee_Cupping_Quality_Grading_Explanation.pdf](docs/business_process/Coffee_Cupping_Quality_Grading_Explanation.pdf)
- The diagram was created in draw.io (diagrams.net) using BPMN notation.

Phase I does not give a numeric threshold, so this project sets it at **80 points**, the industry line for specialty coffee. A lot graded "Below Specialty" (under 80 points) raises a quality alert. In the data this affects 187 of the 1,339 lots.

## 4. Data source

The data comes from the Coffee Quality Database from the Coffee Quality Institute (CQI), obtained from Kaggle: https://www.kaggle.com/datasets/volpatto/coffee-quality-database-from-cqi

| Characteristic | Description |
|---|---|
| Records | 1,339 coffee lots (one cupping assessment each) |
| Columns | 44 in the merged file |
| Format | CSV |
| Content | Origin, variety, processing, producer and lot details, ten cupping scores, defects, certification |
| Licence | Database Contents License (DbCL) v1.0 |
| Size | about 599 KB (merged file); 36 countries, 1,311 Arabica and 28 Robusta lots |
| Dataset card | [data/dataset_card.md](data/dataset_card.md) (source, privacy, data-quality counts) |
| Approach | Staging, cleaning, type conversion, normalized loading |

Data files:

- `data/raw/arabica_data_cleaned.csv`, `data/raw/robusta_data_cleaned.csv` and `data/raw/merged_data_cleaned.csv` (the raw source, never modified)
- `data/import/coffee_raw_for_import.csv` (the import copy: only the header row is renamed to match the staging table, and seven line breaks inside cells are replaced by the marker `[LF]`, because SQL Developer's import wizard cannot read a quoted cell that spans two lines)
- `data/dataset_card.md` and `data/notes.md` (dataset notes)

Privacy: the source file contains owner and producer names. In the final tables they are replaced by pseudonym codes (`OWN-0001`, `PRD-0001`); real names are never stored in the 18 business tables. The staging tables keep the source text as audit evidence.

## 5. Database design and normalization

![Final ERD](docs/design/erd.png)

- ERD image: `docs/design/erd.png` (crow's-foot notation, source file `docs/design/erd.dot`)
- Data dictionary: `docs/design/data_dictionary.md` (purpose, 3NF reasoning and keys for every table, a row for every column, the rule table, and the foreign-key decision table)
- Normalization steps from the raw file to 3NF: `docs/design/normalization.md`

How the design reaches 3NF:

- **1NF:** the ten score columns of the raw file (a repeating group) become ten rows in `ASSESSMENT_SCORE`; ranges such as altitudes become single values.
- **2NF:** facts that depend only on part of the key leave the score table, which keeps only the score.
- **3NF:** transitive dependencies are removed. A lot depends on a region, and a region on a country; certification address and contact depend on the certification body; the grade depends on the total points.
- `ASSESSMENT_SCORE` is a junction table that resolves the many-to-many link between assessments and score attributes.

## 6. Database schema

The final database has **18 business tables**, 3 staging tables and 1 cleaning audit table. All keys are surrogate identity numbers except `ASSESSMENT_SCORE`, which uses a composite key.

### 6.1 Business tables (in creation order, parents first)

| No. | Table | Purpose | Rows |
|---|---|---|---|
| 1 | COUNTRY | Country where the coffee was grown | 35 |
| 2 | SPECIES | Coffee species (Arabica, Robusta) | 2 |
| 3 | FARM | Farm names | 569 |
| 4 | OWNER | Pseudonymised lot owners | 315 |
| 5 | PRODUCER | Pseudonymised producers | 660 |
| 6 | MILL | Mills that processed the lots | 457 |
| 7 | COMPANY | Companies that handle or export lots | 281 |
| 8 | VARIETY | Coffee varieties | 29 |
| 9 | PROCESSING_METHOD | Washed, natural and other methods | 5 |
| 10 | CERTIFICATION_BODY | Certifying organisations | 32 |
| 11 | SCORE_ATTRIBUTE | The ten cupping attributes | 10 |
| 12 | GRADE | Grade bands (extension table) | 4 |
| 13 | CUPPER | Cuppers, pseudonymised (extension table) | 3 |
| 14 | REGION | Growing regions inside a country | 379 |
| 15 | LOT | One coffee lot | 1,339 |
| 16 | CUPPING_ASSESSMENT | One grading of a lot | 1,339 |
| 17 | ASSESSMENT_SCORE | Score of one assessment for one attribute | 13,390 |
| 18 | QUALITY_ALERT | Alert for a lot below the threshold (extension table) | 187 |

The 13,390 score rows are ten attribute scores for each of the 1,339 assessments. The three extension tables (GRADE, CUPPER, QUALITY_ALERT) come from the Phase I process, not from the raw data.

### 6.2 Staging and audit tables

| Table | Purpose |
|---|---|
| STG_COFFEE_RAW | The imported raw text, never changed after the import |
| STG_COFFEE_CLEAN | A copy of the raw table on which the text cleaning is done |
| STG_COFFEE_TYPED | The cleaned data converted to numbers and dates, the source for the final load |
| CLEAN_LOG | The cleaning audit: rows changed by each step, with a timestamp |

## 7. Data integrity

Every constraint is named (`pk_`, `fk_`, `uq_`, `ck_`, `nn_`), so no system-generated `SYS_C` names remain, and all are ENABLED and VALIDATED.

| Constraint type | Count |
|---|---|
| Primary key (P) | 18 |
| Foreign key (R) | 17 |
| Unique (U) | 15 |
| Check and NOT NULL (C) | 62 (13 check, 49 NOT NULL) |
| **Total in the 18 business tables** | **112** |

Examples of project-specific rules: harvest year between 1990 and 2030; bag weight above 0; altitude low not above altitude high; total points between 0 and 100; expiry date after grading date; moisture between 0 and 1; score between 0 and 10; alert status one of Open, Reviewed or Closed. Default values: defect counts = 0, alert date = today, alert status = Open.

### 7.1 Referential actions

| Rule | Foreign keys | Meaning |
|---|---|---|
| ON DELETE CASCADE | 3 | Deleting a lot removes its assessment; deleting an assessment removes its ten scores and its alerts |
| ON DELETE SET NULL | 9 | The optional links of a lot (farm, owner, producer, mill, company, variety, processing method) and of an assessment (grade, cupper) are cleared, but the row stays |
| NO ACTION (Oracle default) | 5 | A parent cannot be deleted while children exist: country with regions, region or species with lots, certification body with assessments, attribute with scores |

Oracle does not support ON UPDATE CASCADE. Because every primary key is a meaningless surrogate number that never changes, key updates are not needed; the full explanation and the foreign-key decision table are in `docs/design/data_dictionary.md`.

## 8. Data import, cleaning and loading

### 8.1 Process

1. Create the empty staging table (`database/dml/05_staging_load.sql`).
2. Import `data/import/coffee_raw_for_import.csv` into `STG_COFFEE_RAW` with SQL Developer's Import Data wizard (all 44 columns are text, so no row is rejected).
3. Clean a copy of the data and convert the types (`database/dml/06_clean.sql`).
4. Load the 18 tables, parent tables first (`database/dml/07_load_tables.sql`).

### 8.2 Cleaning audit (from `CLEAN_LOG`)

| Step | What it did | Rows changed |
|---|---|---|
| 0 | Copy raw rows to the working table | 1,339 |
| 1 | Remove the `[LF]` line-break marker | 3 (7 cells) |
| 2 | Trim leading and trailing spaces | 7 |
| 3 | Placeholder text (None, -, NA, unknown) to NULL | 79 |
| 4 | Merge the three United States labels into one | 77 |
| 5 | Repair the damaged "Cote d'Ivoire" spelling | 1 |
| 6 | Merge "Blue-Green" into "Bluish-Green" | 85 |
| 7 | Merge name variants (case, accents, spacing); producers 689 to 660, farms 570 to 569 | 1,078 |
| 8 | Remove duplicate rows | 0 |
| 9 | Convert text to numbers and dates (114 bag weights from pounds to kg; 27 weights with no unit taken as kg) | 1,339 |
| 10 | Dates that could not be converted | 0 |
| 11 | Harvest year outside 1990-2030 set to NULL | 0 |
| 12 | Altitude above 5,000 m set to NULL (typing errors up to 190,164 m) | 5 |
| 13 | Swap altitude low and high when reversed | 0 |
| 14 | Moisture 0 (not measured) set to NULL | 264 |
| 15 | Bag weight 0 (not recorded) set to NULL | 4 |

## 9. Indexes and query performance

Indexes are stored in the `COFFEE_IDX` tablespace and follow the `idx_<table>_<column>` naming rule. The project has 16 indexes in addition to the indexes Oracle creates for primary and unique keys:

- single-column indexes on foreign-key columns (Oracle does not index foreign keys automatically; unindexed keys slow joins and make deletes with CASCADE scan the whole child table);
- a composite index `IDX_LOT_REGION_HYEAR` on `LOT(REGION_ID, HARVEST_YEAR)`, for lots filtered by region and harvest year;
- a function-based index `IDX_LOT_UPPER_NUMBER` on `LOT(UPPER(LOT_NUMBER))`, for case-insensitive lot-number searches.

Execution plans compare the access path of a test query before and after the composite index: `TABLE ACCESS FULL` on `LOT` before, and `INDEX RANGE SCAN` on `IDX_LOT_REGION_HYEAR` with `TABLE ACCESS BY INDEX ROWID BATCHED` after. This shows that the optimizer can use the index; it is not a timed benchmark.

## 10. Views

| View | Type | Purpose |
|---|---|---|
| `VW_COFFEE_LOT_REPORT` | Reporting (joins several tables) | One readable row per lot with region, country, species and optional related entities (1,339 rows) |
| `VW_COFFEE_SCORE_SUMMARY` | Summary (GROUP BY) | Lot counts, bag totals and score statistics by country, region and species (380 rows) |
| `VW_COFFEE_LOT_READONLY` | Protected (`WITH READ ONLY`) | Lets users read lots without being able to change data through the view (1,339 rows) |

Oracle lists the constraint that comes with a `WITH READ ONLY` view in `USER_CONSTRAINTS` as ENABLED and NOT VALIDATED. It is not one of the 112 table constraints.

## 11. Testing and validation

### 11.1 Constraint tests (`database/tests/08_constraint_tests.sql`)

Every test is a statement that must fail, so the Oracle error is the proof. The script covers PRIMARY KEY (single and composite), FOREIGN KEY, NOT NULL, UNIQUE (single and composite), CHECK and DEFAULT, and rolls back its two insert tests.

| Test | Expected Oracle error |
|---|---|
| Duplicate primary key or unique value | ORA-00001 |
| Foreign key without a parent | ORA-02291 |
| NULL inserted in a required column | ORA-01400 (an update to NULL gives ORA-01407) |
| Check constraint violated | ORA-02290 |
| Parent deleted while children exist (NO ACTION) | ORA-02292 |

### 11.2 Referential action tests (`database/tests/09_cascade_tests.sql`)

Deletes a parent row and shows the children deleted (CASCADE), set to NULL (SET NULL), or the delete refused (NO ACTION). Each test is rolled back, so the data stays as loaded.

### 11.3 Final validation (`database/tests/10_validation.sql`)

| Area | Result |
|---|---|
| Lots, assessments, scores loaded | 1,339 / 1,339 / 13,390 |
| Foreign-key orphan checks | 17 of 17 passed |
| Table constraints | 112 enabled and validated |
| Business-rule checks | 7 of 7 passed |
| Views | 3 created and queried |

The three small scripts `10a`, `10b` and `10c` repeat parts of the validation, one screen each. Joins, GROUP BY and subquery tests are in `queries/01_joins_groupby_subqueries.sql`.

### 11.4 Source data score differences

Four assessments have a stored total that differs from the sum of their ten scores by more than a 0.02 rounding tolerance. They are documented and kept as they are in the source.

| Assessment ID | Stored total | Sum of scores | Difference |
|---|---|---|---|
| 626 | 82.67 | 82.64 | 0.03 |
| 962 | 81.33 | 81.23 | 0.10 |
| 1193 | 79.08 | 79.11 | 0.03 |
| 1230 | 78.33 | 78.83 | 0.50 |

## 12. Repository structure

```
Rasana_29506_coffeeTrack/
  README.md
  data/
    dataset_card.md, notes.md
    raw/      arabica_data_cleaned.csv, robusta_data_cleaned.csv, merged_data_cleaned.csv
    import/   coffee_raw_for_import.csv
  database/
    setup/    01_create_pdb.sql ... 05_verify.sql
    ddl/      01_create_tables.sql, 02_constraints.sql, 03_indexes.sql, 04_views.sql
    dml/      05_staging_load.sql, 06_clean.sql, 07_load_tables.sql
    tests/    constraint, cascade and validation tests (Phase IV)
  docs/
    research/research_log.md
    proposal/
    business_process/   process diagram and explanation (PDF)
    design/             normalization.md, erd.png, erd.dot, data_dictionary.md
    pipeline/           data_pipeline.png (+ build_pipeline.py that draws it)
    presentation/       final slides (.pptx)
    phase6_report.pdf
  plsql/
    procedures/, functions/, packages/, analytics/   Phase V
    triggers/           Phase VI: holidays, audit log, triggers, security, injection-safe search
  queries/    01_joins_groupby_subqueries.sql, 02_audit_log_queries.sql, 03_phase6_status.sql
  tests/      Phase V tests; phase6/ (rule, users and privileges, SQL injection); results/ (logs)
  trace/      Phase VI SQL trace and TKPROF reports
  innovation/ Streamlit app: app.py, 00_app_views_and_grants.sql, requirements.txt, README.md, screenshots/
  screenshots/          Evidence for every phase (each shows the PDB name)
```

Every script starts with a comment header with the student's name, ID, group and project name.

## 13. How to run the project

Prerequisites: Oracle Database 21c XE, SQL*Plus, SQL Developer (for the CSV import), Python 3 for the innovation app, and a clone of this repository. Use your own password wherever the text says `<your_password>`; passwords are never stored in this repository. Run every `@path` below from the repository root unless it says otherwise.

**Step 1 - Phase III, create the PDB** (as SYSDBA in the root container): run `database/setup/01_create_pdb.sql`, `02_create_user.sql`, `03_tablespaces.sql`, `04_archive_log.sql`, `05_verify.sql` in this order. They create the PDB `wed_29506_rasana_coffee_db` (opened, state saved), the user `rasana_admin` (DBA role), the tablespaces `coffee_data`, `coffee_idx`, `coffee_temp`, and show the archive log mode.

**Step 2 - Phase IV, tables, data and tests** (as `RASANA_ADMIN` inside the PDB, from the folder `database\dml`):

```
sqlplus rasana_admin/<your_password>@//localhost:1521/wed_29506_rasana_coffee_db
```

| Step | Command or action |
|---|---|
| 2.1 | `@..\ddl\01_create_tables.sql` (drops and recreates the 18 tables) |
| 2.2 | `@..\ddl\02_constraints.sql` |
| 2.3 | `@05_staging_load.sql` (creates the empty staging table) |
| 2.4 | In SQL Developer: right-click `STG_COFFEE_RAW`, Import Data, choose `data/import/coffee_raw_for_import.csv` (header on, comma, double-quote enclosure, method Insert, match by name). Check: 1,339 rows |
| 2.5 | `@06_clean.sql` |
| 2.6 | `@07_load_tables.sql` (deletes the rows of the 18 tables and reloads them) |
| 2.7 | `@..\ddl\03_indexes.sql` and `@..\ddl\04_views.sql` |
| 2.8 | Tests: `@..\tests\08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql`, and `@..\..\queries\01_joins_groupby_subqueries.sql` |

Warning: steps 2.1, 2.3, 2.5 and 2.6 delete and rebuild data. Once the Phase VI triggers exist, they are refused on weekdays and public holidays, so rebuild before installing Phase VI or first run `EXEC pkg_test_clock.set_test_date(DATE '2026-12-12');` (a Saturday).

**Step 3 - Phase V, PL/SQL** (from the repo root, as `RASANA_ADMIN`): `@plsql/00_run_all.sql`, then `@plsql/13_verify_compilation.sql`, then the tests `@tests/00_run_all_tests.sql` (128 tests) and the analytics in `plsql/analytics/`.

**Step 4 - Phase VI, triggers, security and auditing** (as `RASANA_ADMIN`): `@plsql/triggers/00_install_phase6.sql` (it reports `ALL 13 PHASE VI OBJECTS VALID`), then the tests `@tests/phase6/01_test_rule.sql` (48 tests), `@tests/phase6/02_test_users_and_privileges.sql`, `@tests/phase6/03_test_sql_injection.sql` (13 tests), the audit queries `@queries/02_audit_log_queries.sql` and `@queries/03_phase6_status.sql`, and the trace scripts in `trace/`.

**Step 5 - Phase VII, innovation** (full details in [innovation/README.md](innovation/README.md)): as `RASANA_ADMIN` run `@innovation/00_app_views_and_grants.sql`; then in a terminal `pip install -r innovation/requirements.txt` and `streamlit run innovation/app.py`; log in with a database user from Phase VI and the password you set (`<your_password>`).

## 14. Project status

All seven phases are complete: business process model, ERD, normalization and data dictionary (I-II), Oracle setup (III), 18 tables, cleaning and loading, indexes, views and validation (IV), PL/SQL procedures, functions, the package and window-function analytics with 128 passing tests (V), triggers, auditing and security with 61 further tests and SQL traces (VI), and the Streamlit innovation, data pipeline and final presentation (VII).

## 15. Phase V - PL/SQL development

The business logic of the cupping and grading process is in `plsql/`: 5 procedures (`proc_register_assessment`, `proc_correct_score`, `proc_review_alert`, `proc_ship_bags`, `proc_sync_alert`), 5 functions (`fn_quality_threshold`, `fn_get_grade_id`, `fn_total_points`, `fn_lot_weight_kg`, `fn_validate_scores`) and the package `pkg_coffee_quality` (explicit cursor, `BULK COLLECT`, `FORALL`), plus 5 window-function analyses (`RANK`, `LAG`, running total, `NTILE`, average over lots).

- Design answers and analytics results: `plsql/README.md`
- Tests: `tests/` - 128 tests (normal, edge, invalid); logs in `tests/results/`, table in `tests/test_results.md`. `tests/04_test_transactions.sql` proves that a failure part-way through a procedure leaves the data unchanged.
- Evidence: `screenshots/ph5_*.png`

## 16. Phase VI - Triggers, security and auditing

Summary (full report with 16 figures: [docs/phase6_report.pdf](docs/phase6_report.pdf); scripts in `plsql/triggers/`).

- **Business rule:** employees may not insert, update or delete on weekdays (Monday to Friday) or on public holidays, in the current month and the next month. The `HOLIDAYS` table holds 35 Rwanda holidays for 2026 and 2027. `fn_day_status` returns ALLOWED, WEEKDAY or HOLIDAY.
- **Triggers:** simple triggers on `LOT`, `ASSESSMENT_SCORE` and `QUALITY_ALERT`, and one compound trigger on `CUPPING_ASSESSMENT`. All call `pkg_security.enforce`. A denied action raises `ORA-20901` (weekday) or `ORA-20902` (holiday) with a clear message.
- **Auditing:** every attempt, allowed or denied, is written to the append-only `AUDIT_LOG` (user, table, operation, result, reason, date). The log is written by an autonomous transaction, so a denied attempt stays in the log after the rollback. Deleting or changing log rows raises `ORA-20950`. If logging fails, the action is refused (`ORA-20903`, fail closed).
- **Test clock:** `pkg_test_clock` lets only `RASANA_ADMIN` simulate a date for 60 minutes so the rule can be demonstrated on any day.
- **Access control (least privilege):** roles `role_cupper`, `role_quality_mgr`, `role_warehouse`, `role_auditor`; users `cupper_user`, `manager_user`, `warehouse_user`, `auditor_user` and `intern_user` (no role, blocked); profile `coffee_app_profile` (failed-login limit, session and idle limits). Users get roles only; changes go through the Phase V procedures.
- **SQL injection:** `proc_search_lots` uses a bind variable, a whitelist for the sort column and `DBMS_ASSERT`. `tests/phase6/03_test_sql_injection.sql` runs 13 attacks (for example a stacked statement and a `' OR '1'='1` filter); all are refused or return nothing extra.
- **Tests and evidence:** 48 rule tests (all passed), privilege tests, 13 injection tests (all passed), SQL trace and TKPROF reports in `trace/`, screenshots `screenshots/ph6_*.png`.

## 17. Innovation - Streamlit application on the live database

A small web app (Python Streamlit and python-oracledb) that connects to the real PDB `wed_29506_rasana_coffee_db`. The user logs in with a real database user and sees only what their role allows: a quality dashboard (average score by country and harvest year, lowest lots), forms to correct a score, register an assessment and review alerts, and an audit-log page for the auditor.

- **Rules stay in PL/SQL:** the app reads only through views and writes only by calling the Phase V procedures, with bind variables. On a weekday the Phase VI trigger still refuses the change, the app shows the `ORA-20901` message, and the attempt appears in `AUDIT_LOG` (screenshots 03 to 05).
- **Change from Phase 0:** the proposal named Oracle APEX. Oracle 21c XE does not include APEX; it needs a separate APEX and ORDS installation, which was too risky for the time left. I replaced it with Streamlit, which keeps the same idea (an entry form that calls my procedure, plus a quality dashboard) and the same security rule.
- **Tool and versions:** Python 3.14.5, Streamlit 1.68.0, python-oracledb 26.2.0 (thin mode), pandas 3.0.3, Oracle 21c XE.
- **No secrets in the repository:** the password is typed in the login box at run time. The connection string comes from the variable `COFFEE_DSN` (default `localhost:1521/wed_29506_rasana_coffee_db`).
- Files, run steps and screenshots: [innovation/](innovation/) ([README](innovation/README.md)).

## 18. Data pipeline

![Data pipeline](docs/pipeline/data_pipeline.png)

The eight stages: (1) data source: the CQI dataset with link, licence and size, raw file kept in `data/raw/`; (2) quality check and design: issues counted in the dataset card, UNF to 3NF, ERD and data dictionary; (3) database: the PDB, admin user and tablespaces; (4) cleaning and loading through the staging table; (5) business logic: procedures, functions, package, cursors and window-function analyses; (6) rules, security and auditing: triggers and the audit log; (7) innovation: the Streamlit app connected to the PDB; (8) final results.

## 19. Challenges and how I solved them

| Challenge | How I solved it |
|---|---|
| The source CSV has line breaks inside quoted cells, and SQL Developer's import wizard cannot read them | Replaced seven line breaks with the marker `[LF]` in the import copy and kept the raw file unchanged |
| Bag weights had 56 spellings, dates were text such as "April 4th, 2015", altitude had feet and metres | Cleaned in `06_clean.sql` and logged every change in `CLEAN_LOG` |
| `@@` relative paths failed in SQL*Plus (SP2-0310) | Used paths from the repository root and a verify script |
| A local function could not be used in SQL (PLS-00231), and nested window functions failed | Moved the function into the package and rewrote analysis 5 with a subquery |
| All 1,339 lots already had an assessment, so the trigger tests had no lot to use | The tests create a temporary lot and remove it afterwards |
| `INSERT ... SELECT ... RETURNING` gave ORA-00933 | Used `INSERT ... VALUES` with a subquery and `RETURNING INTO` |
| A denied action rolled back its own audit row | Wrote the audit row in an autonomous transaction |
| The Phase IV scripts are blocked by my own trigger on weekdays | Added the test clock so I can rebuild on a simulated weekend |
| Python was not installed, and Streamlit showed ORA-01017 | Installed Python 3.14; the cause was an empty user name (the grey text was only a placeholder), so I added a clear message in the app |

## 20. Future work

- Use real public-holiday data from an official calendar instead of a loaded table.
- Add a lot-registration form for new harvests and an export of the dashboard to PDF.
- Add batch tracking from farm to export (traceability along the supply chain).
- Move the app behind HTTPS and an external login system (single sign-on).
- Add alerts by email or SMS to the Quality Manager when a lot falls below the threshold.

## 21. References

- Volpatto, D. (n.d.). *Coffee Quality Database from CQI* [Dataset]. Kaggle. https://www.kaggle.com/datasets/volpatto/coffee-quality-database-from-cqi
- Oracle. (n.d.). PL/SQL triggers. In *Oracle Database PL/SQL Language Reference (Release 21)*. https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/plsql-triggers.html
- National Agricultural Export Development Board. (2026). Rwanda's agricultural exports surpass $1 billion, marking a historic milestone. https://www.naeb.gov.rw/1/updates/news-detail/rwandas-agricultural-exports-surpass-1-billion-marking-a-historic-milestone
- TechnoServe. (2024, January 22). Introducing a new mobile application for monitoring coffee farming best practices. https://www.technoserve.org/blog/mobile-application-coffee-farming-best-practices/
- Teran, E. (2024). Enhancement of coffee quality attributes by combining processing methods and varieties. *Beverages, 10*(1), Article 10. https://doi.org/10.3390/beverages10010010
- Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/
- Oracle. (n.d.). *python-oracledb documentation*. https://python-oracledb.readthedocs.io/
