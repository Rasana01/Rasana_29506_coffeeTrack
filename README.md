**Project:** CoffeeTrack
**Student ID:** 29506
**Group:** C
# CoffeeTrack â€“ Coffee Quality Traceability and Cupping Assessment Database

## 1. Project Overview

**CoffeeTrack** is a relational database project developed to support coffee traceability, quality assessment, and cupping evaluation. The project focuses on organizing coffee-related information, maintaining data integrity, supporting quality analysis, and making coffee assessment information easier to retrieve through structured database queries.

The database was developed using Oracle Database 21c XE and SQL, with a normalized relational design, integrity constraints, referential actions, indexes, views, and a structured data-cleaning and loading process.

The project uses coffee quality assessment data to demonstrate how database technology can support the management of coffee lots, their origins, associated entities, cupping results, and quality alerts.

### Project Information

| Item | Details |
|---|---|
| Project Name | CoffeeTrack |
| Student ID | 29506 |
| Group | C |
| Course | INSY 8311 â€“ Database Development with PL/SQL |
| Database Platform | Oracle Database 21c XE |
| Database Schema | RASANA_ADMIN |
| Pluggable Database | WED_29506_RASANA_COFFEE_DB |
| Main Tablespace | COFFEE_DATA |
| Index Tablespace | COFFEE_IDX |
| Repository | [CoffeeTrack GitHub Repository](https://github.com/Rasana01/Rasana_29506_coffeeTrack) |

---

## 2. Project Objectives

The main objectives of CoffeeTrack are:

1. Design a relational database for managing coffee traceability and quality assessment information.
2. Develop an Entity Relationship Diagram (ERD) that represents the database structure and relationships.
3. Apply normalization principles to reduce unnecessary data duplication and improve consistency.
4. Implement primary keys, foreign keys, unique constraints, check constraints, and NOT NULL constraints.
5. Apply appropriate referential actions to maintain relationships when records are deleted.
6. Import, stage, clean, transform, and load coffee quality data into normalized tables.
7. Create indexes to improve query access and demonstrate execution plans.
8. Develop views for reporting, aggregation, and read-only data access.
9. Validate the database using SQL queries and controlled constraint tests.
10. Demonstrate how a relational database can support coffee quality monitoring and traceability.

---

## 3. Business Process Model

The CoffeeTrack process model illustrates the coffee cupping and quality grading workflow. It provides the business-process foundation for the database design and identifies the activities and information involved in evaluating coffee quality.

The process diagram was created using **draw.io (diagrams.net)**.

### Process Model Resources

- **Editable draw.io process diagram:** [Open the original CoffeeTrack process model](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Coffee_Cupping_Quality_Grading_Diagram.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%22ESy60fq7bCtZewSS65gw%22%3E7V1td6K6Fv41%2FVgX7%2BjHVtu5c1d7pmfsPXN6v9wVJVVukTgQq86vP0kgAiEgKiid0tWZSggBkr2f%2FeydnXilDxebLwFYzh%2BRA70rTXE2V%2FroStNUfaCTP7RkG5UMVDUqmAWuE1dKCsbuLxgXKnHpynVgmKmIEfKwu8wWTpHvwynOlIEgQOtstVfkZe%2B6BDOYKxhPgZcv%2FeE6eB6V9jU7Kf8XdGdzfmfVGkRnFoBXjt8knAMHrVNF%2Bt2VPgwQwtGnxWYIPdp5vF%2Bi6%2B4Lzu4eLIA%2BrnLBj%2F%2F%2BAA%2B%2Fvn9By2%2F6%2F6Cx%2Frl5ebiWtBIXhXjL%2ByBcuwsP%2BOTodjp3PecBbNGK1g4xmL7xo9sAhmT4nnhTqlD0CKhQKKR0jgL3F%2FIx8OJqpJ0Ax2OvZWuM6S34dXjBr3glJ%2BMLVNKTt0sYuAuIYTBegqnrz0i5QYpBMOW1bHIYvdk78Fbxm11plkcffUrklnye0c9D9PoKyZEyXC2XtCkiSL5D%2Fv9zBTwXb8knIusOOxNdTfo83UB8FxhguEl1aTwqXyAiDxrQZuYpwTHNWEzWiZSpuh4Xxu3wOlyX4kMQy%2Fhs13QiBuRDLAkHSIWWl4oy6ZGLSsmg7h%2FP3EjRwYDBUV2rDsq6Nu5Lram%2BNCv2pZbryyVyfcwex7wlv0pPNUhjw93fK5PUGrIz0XG2rG%2FKa6usVGyB147%2FCm2rQhl%2FklztbNvkl8jBHCzpGy02M2oiepPlwu%2FBd9YbaRGgo%2BoS4H0AE%2Bg9odDFLvLJuQnCGC1IBY%2BeuCVwMAvQyneGyEMB6yn9lf2k2rjx3Bm9FqMlRYH4aEruSWQohRakkAwhsSXwKSm6JXDmuT4c7kwKFVYQLqODV3cDnaRWBIO%2BAwJaGG4XE0TfaAZ9GFBJjx471Tx7WccNSGvRC%2FoooGJZjE5UOTKiYf1cIX7iOmRqc0MqmMsNa4afziGah2g7AQTOltnCgBrOCOV6KTCL7ncCmOl5hROQTNA%2Boynt4zQCOjkzX1Ef0SqYwpJ6Vk5v6b3G8SEdWjRDPvDuktJbJr9UiJhkJXUeEJVXJiD%2FhxhvY0QEK4yyugI3Lv479fmFNkX0LjoacUPLDrapg7QY0jIHvoKVhx%2FkmhVxo1iAgeNEdpX0qGLsJIOA%2FAyW9eNALi4B9AB237ODUvvwW%2FWBrybDWFmZnS%2BMIFfbj8NRmS1CsC3DYFmZJimUNimzAcJDFoM3BuEbNdLruYshJVy0xpqcZ4xvirnw78T8NoxNu2D1p5QNEAwNdqK8pFQrks0p8jywDN0Ja4uW0Ps%2BguCN1QeTEAdgiusATqsAOIm6EJBcUC6YJ4U3YQjDcEEEq1bsNOyemUNPO4ueaj8Ln7rKxq0RFerXCKBft39%2Bmz34%2FX%2B%2Fvf01cMfPP51HyAnSmQHUJ33zN0dGepCCUHqYYCg72qaPLoCi1iVRdNCh6GdG0axvexiy2gXI%2Bh1OUeBk8HRMSmBIZdFPA%2B4zeTz6rEUQW58LXgV5tTMir24fC72DUkiF3gSt02gqOt8ZnHTuXY877MylTx2Ts%2FF1luDw02MHhHOG0Wp88AQwAU2flUToRxq4oUE65gUlUQOhLIv2p6BtEewbLDx0MPBXBG%2FdkuhWZThPRy2sEj%2BJNUd6DmxTFWIATu72RAsSebaz4qz2e7YtCG7UpPxyK3t5nyFk%2BgEj6x9flQ5OCg3t4i%2BFLUW9nGuJadauC09QtuNdBSm6OwADbSeISTRjF4PYG%2B7IRS3kwQ1uFMys4kqjDo1A%2FKAo6iBhyimYbxzOrXwQwsiCuSHGAGtAcinFPZQyJ7JFXlgIk8noArHh6A1yCIxR85XgtFC0V6QWruNICPbJDpaqFAnJ97ub57uGY0%2BWEHtSs8Nu1xB8kg67VaPrVBZbvkzsKYk3vaTOXCr2VOZaHmd3C21szniphmBFrWOtoLWnofqMYFl%2FdY7e53T0qBlhs5o1u3o4cOE7TDt1D2wi4qtPo2uAEZ%2B9fEB8uIYcvL7ZhH8n1TZuqTp1%2B5zq1gjpRgF9R2lgpR0BFNHjVGtgX3KPrqJ21ZfEcDJNLhpVaTxMGW9DDBd1cudqmRKNjZhalR%2FrHSD%2BjoBYVU36hWqSBlZJO%2FlL%2FiIusQMwrT5eTRYuxqQDJJCZxsazT%2FdpioCZWq8GTiJXQaNTwc%2Bsgk3M9QyBN115kZI9I2o5c%2BykJeTEaCwLUK3qWnd61elVRb0a0WDagqYgpuhhNkm5LYplCqxfs5uzYEfPmnLV2xd15TbyY6b8fbTMlwg5z5D6Io%2FRHB3DryxN%2FUtK06WD%2BKfG4g%2Bd77YG2fgez6Qrisjn5scVQaTKZsdF0BPZRcPRfD2WrHhpFJhw%2BZLEHUuFXxBNNthZcTpgYpGuCAKJJc2yG2roXX9OhAw%2Fs5nPKHfkZJRJWeQ%2FUGUrJxXF%2BJJrpafqlpUZYB6orTBzxKsQsx3CRhIaOK7UxzhF2lhGOqtQzF3dHMssJJT76GMxU5wR%2F2MNtkJ604XWnARztJiswr1rTpIlJjw7ii8viY9n6%2Bcte1e4mXqrkMnqGVM%2FivKmR4gl8uE5ZPATU9MFpJIel%2F7c8VQ8J5gwZ%2Bsy789AVyXr7MwsWbVE3NZzyUj1sdVB4%2Fyiy6%2BuwjL7Z2KZ8gm%2B2rG6iw58luhAUTB8DNiU%2B73rs4Dbbsmy8h2GRJlaEhiw43TTs%2BRTV50RrKBl3VLcdi7FhX5mFW4UICPUL0nFvWRKbF4JlWghBJ10agHzGQjMRzcaUkVD4oJWVEUuwzTBOsR07kAO8FXm5ZvgvpKJ%2BhF51AkIzxGMlSQ9C2PcHwjstqn0Ju3oIe6SnutPeu4Lc8h2PU6NdOSNpn0a7cIxUzsdNN3FSY8IwSf%2B0Ev6XMuco4g4XSoEr9ZI27pAVhfIOmSK9YamJsQRqzCVHxTytarvNH%2BoLYErMVOvjkQ9%2BcRAnVGrUqXv5ljPEv0yLgnw3Bk4fp5Kvt75Y89TbWFYGSb2TFRphq0Xj12TM1Py8daa5oc8kbhDj3OsslMvSg%2FN40MJHT3s6OFJ9PBrNMvp0j%2BA%2FHNWS490Ect0ZZvrrfw18CPK6ATgFbeFKQrrTPWmIgGm2jRR5C%2F2e0G93QKsL7GsF8N67USmaMqJwcdmivLlu398O33x7D5eafeNLI60iGWatYeNujn1zz6nPoIeZMZ9lDL0I2bYs7vctGJuXRW2C69lqa1c1ySrxkqVsv2TPaO7hzs6R9PIZIywAU0dux%2FLu9v8venXqdnrH83TNi%2FraVunsi95KuLHZl8vNcXplJ6q9dUsLrSJTtn5Qe6Sp7rkqfrJV1HylIxnKREjc1oRVBH3hlWV%2FC6W9YHx0ftyt3xhWntNckkqyqVMsqWeapLlg9yZ5DjEoQxs7UibzBvJXn8tNNCcxbbqnGar6s19boQoYU6XWlpSdT%2BXFu2CpaoFDCDZ2%2BAR%2BGRoglr3vir9Aradp97UBiGGfqy28t0I9tlz%2FaKu%2Bgf4piL9XDsNlA5P5fHu4tVdvHqPy%2FQdvrtwfUX3W11fJ%2Bh54xFobEmQ2qg%2FFFqi3PWoVxe%2F6OIXxcpYtDAoq4PRDsj3HpjNWHpI9GWM9wRHSLXVshUBDdXSM8qpNxjPUI%2BOZ3Dmuo%2F%2FlH8pTtMzFRn6Y5%2BX%2F9S63qSq16Mc7m8Ti97ncebadvzJReXEr8kW6g9Oqs4n%2F4qqC9uLC9X37Cck3ks0lg3vJ3S8iyJR0RZm%2FWdnEw9f1lWLiqpXpwc10vPixCqrE6AyG5idRCdnFMW6u7mvrtT6EUp9TV6irwz2aLXkOzXMnmLT5aqqaVmaxVMMuFqaZ5b9%2BPZHB1oNuWh%2F7EBrTXtpKT3d6me30tq379tZ1yscvQdgVdy7bGjmZG6S4hfaZRe0CshnKWDAvtkvh3zayLYUOZ05Pe81QT7dtPp18xlxS0K7nHGIyUaH1ic%2FsRcvJSm1bVYoSdfMx6RbmixW284A%2F3kanf%2Fr0IQQjFb2JZMFPh45DBB9k0QkaIzhkfiotMY%2F%3C%2Fdiagram%3E%3C%2Fmxfile%3E)

- **PDF process diagram:** [Coffee Cupping Quality Grading Diagram](docs/business%20process/Coffee_Cupping_Quality_Grading_Diagram.pdf.pdf)
- **Process explanation:** [Coffee Cupping Quality Grading Explanation](docs/business%20process/Coffee_Cupping_Quality_Grading_Explanation.pdf)

The editable diagram preserves the original process model developed during the earlier project phase.

---

## 4. Data Source and Dataset Description

The project uses the Coffee Quality Database from the Coffee Quality Institute (CQI), obtained through Kaggle.

**Dataset source:** [Coffee Quality Database from CQI â€“ Kaggle](https://www.kaggle.com/datasets/volpatto/coffee-quality-database-from-cqi)

The source data contains coffee quality information, including origin, coffee variety, processing information, producer details, lot information, and cupping assessment results.

### Dataset Characteristics

| Characteristic | Description |
|---|---|
| Source | Coffee Quality Database from CQI |
| Original lot records | 1,339 |
| Raw dataset columns | 44 |
| Main subject | Coffee traceability and quality assessment |
| Data format | CSV |
| Processing approach | Staging, cleaning, transformation, and normalized loading |

The dataset was processed before loading into the final database tables. This helped address inconsistent names, missing values, formatting problems, and data-type conversion requirements.

### Data Files

- `data/raw/arabica_data_cleaned.csv`
- `data/raw/robusta_data_cleaned.csv`
- `data/raw/merged_data_cleaned.csv`
- `data/import/coffee_raw_for_import.csv`

Additional dataset information is available in:

- `data/dataset_card.md`
- `data/notes.md`

---

## 5. Database Design and Normalization

The database was designed using a relational approach. The design separates different business entities into individual tables and connects them using primary and foreign keys.

The design aims to reduce unnecessary duplication, improve data consistency, and support reliable querying.

### Design Documentation

- **ERD image:** `docs/design/erd.png`
- **ERD source:** `docs/design/erd.dot`
- **Data dictionary:** `docs/design/data_dictionary.md`
- **Normalization documentation:** `docs/design/normalization.md`

### Normalization

The database design applies normalization principles, including:

- **First Normal Form (1NF):** Each column stores atomic values, and repeating groups are avoided.
- **Second Normal Form (2NF):** Non-key attributes depend on the complete primary key.
- **Third Normal Form (3NF):** Non-key attributes depend on the key rather than on other non-key attributes.

Separate tables are used for countries, regions, farms, producers, coffee lots, processing methods, and cupping assessments instead of storing all information in one large table.

This structure helps reduce update, insertion, and deletion anomalies.

---

## 6. Database Schema

The final database contains **18 main business tables**, **3 staging tables**, and **1 cleaning audit table**.

### 6.1 Main Business Tables

| No. | Table | Purpose |
|---:|---|---|
| 1 | COUNTRY | Stores country information. |
| 2 | REGION | Stores coffee-producing regions and their country relationships. |
| 3 | SPECIES | Stores coffee species information. |
| 4 | FARM | Stores farm information. |
| 5 | OWNER | Stores owner information. |
| 6 | PRODUCER | Stores producer information. |
| 7 | MILL | Stores coffee mill information. |
| 8 | COMPANY | Stores company information. |
| 9 | VARIETY | Stores coffee variety information. |
| 10 | PROCESSING_METHOD | Stores coffee processing methods. |
| 11 | CERTIFICATION_BODY | Stores certification body information. |
| 12 | SCORE_ATTRIBUTE | Stores individual cupping score attributes. |
| 13 | GRADE | Stores coffee quality grade classifications. |
| 14 | CUPPER | Stores cupper information. |
| 15 | LOT | Stores coffee lot and traceability information. |
| 16 | CUPPING_ASSESSMENT | Stores cupping assessment records. |
| 17 | ASSESSMENT_SCORE | Stores individual assessment scores. |
| 18 | QUALITY_ALERT | Stores quality-related alerts. |

### 6.2 Staging and Audit Tables

| Table | Purpose |
|---|---|
| STG_COFFEE_RAW | Stores imported raw source data before cleaning. |
| STG_COFFEE_CLEAN | Stores data after initial cleaning operations. |
| STG_COFFEE_TYPED | Stores cleaned data converted into appropriate data types before final loading. |
| CLEAN_LOG | Records data-cleaning activities and their results. |

The staging tables support the ETL process (Extract, Transform, Load) and keep raw source data separate from the final normalized database.

### 6.3 Main Table Record Counts

The final loaded database contains the following records:

| Table | Records |
|---|---:|
| COUNTRY | 35 |
| REGION | 379 |
| SPECIES | 2 |
| FARM | 569 |
| OWNER | 315 |
| PRODUCER | 660 |
| MILL | 457 |
| COMPANY | 281 |
| VARIETY | 29 |
| PROCESSING_METHOD | 5 |
| CERTIFICATION_BODY | 32 |
| SCORE_ATTRIBUTE | 10 |
| GRADE | 4 |
| CUPPER | 3 |
| LOT | 1,339 |
| CUPPING_ASSESSMENT | 1,339 |
| ASSESSMENT_SCORE | 13,390 |
| QUALITY_ALERT | 187 |

The 13,390 assessment-score records represent ten individual score attributes for each of the 1,339 assessment records.

---

## 7. Data Integrity and Constraints

Database integrity is maintained through named constraints.

The implemented table constraints include:

| Constraint Type | Count |
|---|---:|
| Primary Key (P) | 18 |
| Foreign Key (R) | 17 |
| Unique (U) | 15 |
| Check and NOT NULL (C) | 62 |
| **Total table constraints** | **112** |

The constraints help ensure that:

- Each main table has a primary key.
- Foreign keys reference valid parent records.
- Unique fields do not contain duplicate values.
- Required fields cannot be left NULL.
- Check constraints restrict values to valid business ranges.

All 112 table constraints were verified as ENABLED and VALIDATED during final validation.

### 7.1 Referential Actions

The database implements three types of referential actions:

**ON DELETE CASCADE**

Used where child records should be removed when their parent record is deleted.

Examples:
- Deleting a cupping assessment removes its assessment scores.
- Deleting a coffee lot removes its associated cupping assessment.
- Deleting a cupping assessment removes its associated quality alerts.

**ON DELETE SET NULL**

Used where the child record should remain, but its optional relationship to a parent is removed.

Examples include optional relationships between coffee lots and farms, mills, companies, owners, producers, varieties, and processing methods.

**NO ACTION**

Used where deletion of a parent record must be prevented while dependent child records exist.

Examples include the relationships between regions and countries, and lots and their required region or species information.

The project also documents that Oracle does not support `ON UPDATE CASCADE` as a foreign-key referential action.

---

## 8. Data Import, Cleaning, and Transformation

The project uses a staged data-loading process to prepare source data before inserting it into the normalized tables.

### 8.1 Staging Process

The loading process follows these steps:

1. Import the source CSV data.
2. Load raw values into `STG_COFFEE_RAW`.
3. Copy source values into `STG_COFFEE_CLEAN`.
4. Apply cleaning and standardization operations.
5. Convert numeric and date fields into their appropriate data types.
6. Load transformed records into `STG_COFFEE_TYPED`.
7. Insert records into the final normalized tables in parent-first order.

### 8.2 Cleaning Operations

The implemented cleaning operations include:

- Removing line-feed markers from imported text.
- Trimming leading and trailing spaces.
- Replacing placeholder text with NULL values.
- Standardizing country names.
- Correcting damaged country spelling.
- Standardizing coffee color descriptions.
- Normalizing producer, farm, and owner name variations.
- Identifying and handling duplicate records.
- Converting text-based numbers and dates into appropriate database types.
- Converting bag weights from pounds into kilograms where the source unit was identified.

### 8.3 Cleaning Audit

The cleaning process is recorded in `CLEAN_LOG`.

The audit recorded:

- 1,339 records copied into the clean staging table.
- 3 records containing line-feed markers requiring correction.
- 7 rows containing padded values.
- 79 placeholder values converted to NULL.
- 77 country-name variants standardized.
- 1 damaged country spelling corrected.
- 85 coffee color values standardized.
- 1,078 name-standardization operations recorded.
- No duplicate rows deleted during the duplicate-removal step.
- 1,339 rows converted into the typed staging table.
- 114 bag weights converted from pounds to kilograms.
- 27 weights without an explicit unit treated as kilograms.

The cleaning audit provides a record of the transformation activities applied to the source data.

---

## 9. Indexing and Query Performance

Indexes were implemented to improve data access, particularly for foreign-key relationships and frequently queried columns.

The project includes **16 additional indexes** created in the `COFFEE_IDX` tablespace.

### 9.1 Index Types

The implementation includes:

- Single-column indexes.
- Foreign-key indexes.
- A composite index.
- A function-based index.

### 9.2 Composite Index

`IDX_LOT_REGION_HYEAR`

Created on:

`LOT(REGION_ID, HARVEST_YEAR)`

This index supports queries that filter or retrieve coffee lots using region and harvest year.

### 9.3 Function-Based Index

`IDX_LOT_UPPER_NUMBER`

Created on:

`LOT(UPPER(LOT_NUMBER))`

This supports case-insensitive searches involving the lot number.

### 9.4 Execution Plan Demonstration

Execution plans were used to compare the available access paths before and after index creation.

The demonstrated access paths were:

- Before: `TABLE ACCESS FULL LOT`
- After: `TABLE ACCESS BY INDEX ROWID BATCHED LOT` and `INDEX RANGE SCAN IDX_LOT_REGION_HYEAR`

This demonstrates that the optimizer can use the composite index for the tested query.

The execution-plan comparison demonstrates an alternative access path; it is not a measured benchmark of actual elapsed-time improvement.

---

## 10. Database Views

Three views were created to support reporting, aggregation, and controlled read-only access.

### 10.1 VW_COFFEE_LOT_REPORT

A reporting view that combines information from multiple tables, including coffee lots, regions, countries, species, and optional related entities.

**Purpose:** Provides a consolidated view of coffee lot traceability information without requiring the same joins to be written repeatedly.

### 10.2 VW_COFFEE_SCORE_SUMMARY

An aggregation view that uses `GROUP BY` to summarize coffee quality assessment information.

**Purpose:** Supports reporting by country, region, and species, including lot counts, assessment counts, bag totals, and cup-score statistics.

### 10.3 VW_COFFEE_LOT_READONLY

A protected view created using the `WITH READ ONLY` clause.

**Purpose:** Allows users to retrieve coffee lot information through the view while preventing direct DML modifications through that view.

### View Verification

All three views were created successfully and queried.

| View | Verified Records |
|---|---:|
| VW_COFFEE_LOT_REPORT | 1,339 |
| VW_COFFEE_SCORE_SUMMARY | 380 |
| VW_COFFEE_LOT_READONLY | 1,339 |

The views were also checked through Oracle's `USER_VIEWS` data dictionary.

---

## 11. Testing and Validation

Testing was performed to verify the database structure, constraints, relationships, data loading, and business rules.

### 11.1 Constraint Testing

The project includes tests for:

- Primary-key violations.
- Unique-constraint violations.
- Foreign-key violations.
- NOT NULL violations.
- Check-constraint violations.

The tests intentionally attempted invalid operations and confirmed that Oracle rejected them with the expected errors.

Examples of errors demonstrated:

| Test | Expected Oracle Error |
|---|---|
| Duplicate primary key | ORA-00001 |
| Duplicate unique value | ORA-00001 |
| Invalid foreign key | ORA-02291 |
| NULL in required column | ORA-01407 |
| Invalid check-constraint value | ORA-02290 |

### 11.2 Referential Action Testing

The project tested:

- CASCADE deletion.
- SET NULL behavior.
- NO ACTION deletion prevention.

The tests used rollback operations to restore the original records after demonstrating the expected behavior.

### 11.3 Final Data Validation

The final validation script checked:

- Source and final table row counts.
- Foreign-key orphan records.
- Constraint status.
- Assessment-score completeness.
- Lot and assessment relationships.
- Grade consistency.
- Quality-alert business rules.

### Validation Results

| Validation Area | Result |
|---|---|
| Main lot records | 1,339 loaded |
| Cupping assessments | 1,339 loaded |
| Assessment scores | 13,390 loaded |
| Foreign-key orphan checks | 17 of 17 passed |
| Table constraints | 112 enabled and validated |
| Business-rule checks | 7 of 7 passed |
| Database views | 3 created and queried |

### 11.4 Source Data Score Differences

Four source assessment records were identified where the stored total cup score differed from the sum of the individual score attributes:

| Assessment ID | Stored Total | Sum of Attributes | Difference |
|---:|---:|---:|---:|
| 626 | 82.67 | 82.64 | 0.03 |
| 962 | 81.33 | 81.23 | 0.10 |
| 1193 | 79.08 | 79.11 | 0.03 |
| 1230 | 78.33 | 78.83 | 0.50 |

These differences were documented as source-data discrepancies. The original source values were retained rather than changed without supporting evidence.

### 11.5 Read-Only View Constraint Note

Oracle also reports an automatically generated constraint associated with the `WITH READ ONLY` view as ENABLED but NOT VALIDATED.

This is separate from the 112 table constraints. All 112 table constraints were confirmed ENABLED and VALIDATED.

---

## 12. Project Folder Structure

The repository separates source data, Oracle scripts, design documents, query examples, and implementation evidence.

```text
Rasana_29506_coffeeTrack/
â”œâ”€â”€ README.md
â”œâ”€â”€ data/
â”‚   â”œâ”€â”€ dataset_card.md
â”‚   â”œâ”€â”€ notes.md
â”‚   â”œâ”€â”€ import/
â”‚   â”‚   â””â”€â”€ coffee_raw_for_import.csv
â”‚   â””â”€â”€ raw/
â”‚       â”œâ”€â”€ arabica_data_cleaned.csv
â”‚       â”œâ”€â”€ merged_data_cleaned.csv
â”‚       â””â”€â”€ robusta_data_cleaned.csv
â”œâ”€â”€ database/
â”‚   â”œâ”€â”€ ddl/
â”‚   â”‚   â”œâ”€â”€ 01_create_tables.sql
â”‚   â”‚   â”œâ”€â”€ 02_constraints.sql
â”‚   â”‚   â”œâ”€â”€ 03_indexes.sql
â”‚   â”‚   â””â”€â”€ 04_views.sql
â”‚   â”œâ”€â”€ dml/
â”‚   â”‚   â”œâ”€â”€ 01_create_tables.sql
â”‚   â”‚   â”œâ”€â”€ 05_staging_load.sql
â”‚   â”‚   â”œâ”€â”€ 06_clean.sql
â”‚   â”‚   â””â”€â”€ 07_load_tables.sql
â”‚   â”œâ”€â”€ setup/
â”‚   â”‚   â”œâ”€â”€ 01_create_pdb.sql
â”‚   â”‚   â”œâ”€â”€ 02_create_user.sql
â”‚   â”‚   â”œâ”€â”€ 03_tablespaces.sql
â”‚   â”‚   â”œâ”€â”€ 04_archive_log.sql
â”‚   â”‚   â””â”€â”€ 05_verify.sql
â”‚   â””â”€â”€ tests/
â”‚       â”œâ”€â”€ 00_cleaning_audit.sql
â”‚       â”œâ”€â”€ 00_index_audit.sql
â”‚       â”œâ”€â”€ 00_index_tablespace_check.sql
â”‚       â”œâ”€â”€ 00_plan_table_setup.sql
â”‚       â”œâ”€â”€ 00_staging_audit.sql
â”‚       â”œâ”€â”€ 00_view_schema_audit.sql
â”‚       â”œâ”€â”€ 01_joins_groupby_subqueries.sql
â”‚       â”œâ”€â”€ 08_constraint_tests.sql
â”‚       â”œâ”€â”€ 09_cascade_tests.sql
â”‚       â”œâ”€â”€ 10a_validation_counts.sql
â”‚       â”œâ”€â”€ 10b_validation_orphans_constraints.sql
â”‚       â”œâ”€â”€ 10c_validation_business_checks.sql
â”‚       â””â”€â”€ 10_validation.sql
â”œâ”€â”€ docs/
â”‚   â”œâ”€â”€ business process/
â”‚   â”‚   â”œâ”€â”€ Coffee_Cupping_Quality_Grading_Diagram.pdf.pdf
â”‚   â”‚   â””â”€â”€ Coffee_Cupping_Quality_Grading_Explanation.pdf
â”‚   â”œâ”€â”€ design/
â”‚   â”‚   â”œâ”€â”€ data_dictionary.md
â”‚   â”‚   â”œâ”€â”€ erd.dot
â”‚   â”‚   â”œâ”€â”€ erd.png
â”‚   â”‚   â””â”€â”€ normalization.md
â”‚   â”œâ”€â”€ presentation/
â”‚   â”‚   â””â”€â”€ Presentation_Rasana_29506.pptx
â”‚   â”œâ”€â”€ proposal/
â”‚   â”‚   â”œâ”€â”€ Proposal_Rasana_29506.docx
â”‚   â”‚   â””â”€â”€ README.md
â”‚   â””â”€â”€ research/
â”‚       â””â”€â”€ research_log.md
â”œâ”€â”€ queries/
â”‚   â””â”€â”€ 01_joins_groupby_subqueries.sql
â””â”€â”€ screenshots/
    â”œâ”€â”€ Database setup and verification evidence
    â””â”€â”€ Phase IV implementation and validation evidence
```

### Key Phase IV Evidence Screenshots

The `screenshots/` folder contains the SQL Developer/SQL*Plus evidence for the implementation. Important Phase IV files include:

| Evidence | Screenshot files |
|---|---|
| Constraint tests | `ph4_07_constraint_tests.png` |
| Referential actions | `ph4_08_referential_actions.png` |
| Index execution plans and verification | `ph4_09a_execution_plan_before.png`, `ph4_09b_execution_plan_after.png`, `ph4_09c_index_verification.png` |
| Cleaning and staging | `ph4_10a_cleaning_log_part1.png`, `ph4_10b_cleaning_log_part2.png`, `ph4_10c_staging_validation.png`, `ph4_10d_raw_clean_comparison.png` |
| Final normalized data loading | `ph4_11_data_loading.png` |
| Final validation | `ph4_12a_row_count_validation.png`, `ph4_12b_foreign_key_validation.png`, `ph4_12c_constraint_validation.png`, `ph4_12d_business_validation.png`, `ph4_12e_score_differences.png`, `ph4_12f_readonly_view.png` |
| View verification | `ph4_13_views_verification.png` |

The folder also retains earlier-phase database setup, table-structure, and constraint screenshots. Supporting audit scripts are kept in `database/tests/` so the checks can be repeated.

---

## 13. How to Run the Project

The project is designed to run in Oracle Database 21c XE.

### Prerequisites

- Oracle Database 21c XE.
- SQL*Plus or another Oracle SQL client.
- Access to the project database and schema.
- The project source files.

### Database Setup

The setup scripts are located in:

`database/setup/`

They cover:

1. Creating the pluggable database.
2. Creating the database user.
3. Configuring tablespaces.
4. Enabling archive logging.
5. Verifying database setup.

### Implementation Order

For a fresh implementation, the intended sequence is:

1. Create the required database environment and user.
2. Create the tables using `database/ddl/01_create_tables.sql`.
3. Apply constraints using `database/ddl/02_constraints.sql`.
4. Load the source data into staging using `database/dml/05_staging_load.sql`.
5. Clean and transform the data using `database/dml/06_clean.sql`.
6. Load normalized tables using `database/dml/07_load_tables.sql`.
7. Create indexes using `database/ddl/03_indexes.sql`.
8. Create views using `database/ddl/04_views.sql`.
9. Execute the relevant tests and validation scripts in `database/tests/`.

The setup and implementation scripts should be executed in the correct database container and schema. The PDB and schema names are documented in the project information section.

**Important:** The data-loading script performs delete-and-reload operations on the final tables. It should only be executed when a reload is intended.

---

## 14. Current Project Status

The project has implemented the relational database structure and the major database-development requirements covered by the current project phase.

### Completed Work

- Business process modeling.
- ERD and relational database design.
- Data dictionary and normalization documentation.
- Oracle database setup.
- Table creation and named integrity constraints.
- Data staging, cleaning, and transformation.
- Loading of normalized business tables.
- Referential integrity and delete-action implementation.
- Index creation and execution-plan demonstration.
- Creation and verification of three database views.
- Constraint testing and final validation.

### Possible Future Enhancements

The following are potential extensions and are not presented as completed features of the current database implementation:

- PL/SQL packages and stored procedures for automated workflows.
- Triggers for additional auditing and automatic updates.
- A user-facing application for coffee traceability.
- Dashboards for visualizing coffee quality trends.
- Additional reporting and export capabilities.
- User roles and more detailed access-control policies.

These enhancements could extend CoffeeTrack beyond its current database implementation.

---

## 15. Conclusion

CoffeeTrack demonstrates the use of relational database design and Oracle SQL to organize coffee traceability and quality assessment information.

The project brings together structured data modeling, normalization, integrity constraints, data cleaning, indexing, views, and database testing in one implementation.

The final database contains 18 main business tables and supports 1,339 coffee lots, 1,339 cupping assessments, and 13,390 individual assessment scores. The implementation also includes three staging tables, a cleaning audit table, 16 additional indexes, and three reporting and access-control views.

Through its implementation and validation, CoffeeTrack demonstrates how a well-structured relational database can support consistent storage, retrieval, and analysis of coffee quality information.

---

## 16. References

1. Volpatto, D. (n.d.). *Coffee Quality Database from CQI* [Dataset]. Kaggle. https://www.kaggle.com/datasets/volpatto/coffee-quality-database-from-cqi

2. Oracle. (n.d.). *PL/SQL triggers*. In Oracle Database PL/SQL Language Reference (Release 21). https://docs.oracle.com/en/database/oracle/oracle-database/21/lnpls/plsql-triggers.html

3. National Agricultural Export Development Board. (2026). *Rwanda's agricultural exports surpass $1 billion, marking a historic milestone*. https://www.naeb.gov.rw/1/updates/news-detail/rwandas-agricultural-exports-surpass-1-billion-marking-a-historic-milestone

4. TechnoServe. (2024, January 22). *Introducing a new mobile application for monitoring coffee farming best practices*. https://www.technoserve.org/blog/mobile-application-coffee-farming-best-practices/

5. Teran, E. (2024). Enhancement of coffee quality attributes by combining processing methods and varieties. *Beverages, 10*(1), Article 10. https://doi.org/10.3390/beverages10010010

---

