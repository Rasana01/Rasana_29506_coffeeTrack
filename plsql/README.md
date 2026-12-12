# CoffeeTrack - Phase V: PL/SQL Development

| Item | Details |
|---|---|
| Student | NDAGIJIMANA RASANA Bonte |
| Student ID | 29506 |
| Group | D |
| Project | CoffeeTrack - Coffee Quality Traceability and Cupping Assessment |
| Course | INSY 8311 - Database Development with PL/SQL |
| Database | Oracle 21c XE, PDB `wed_29506_rasana_coffee_db`, schema `RASANA_ADMIN` |

This phase writes the business logic of the **Coffee Cupping and Quality Grading** process (Phase I) on the 18 tables of Phase IV: register a cupping assessment, validate and total the scores, assign a grade, check it against the quality threshold, and refer a weak lot to the Quality Manager through a `QUALITY_ALERT`.

## 1. What was built

| Component | Required | Built | Objects |
|---|---|---|---|
| Procedures | 3-5 | 5 | `proc_register_assessment`, `proc_correct_score`, `proc_review_alert`, `proc_ship_bags`, `proc_sync_alert` |
| Functions | 3-5 | 5 | `fn_quality_threshold` (lookup), `fn_get_grade_id` (lookup), `fn_total_points` (calculation), `fn_lot_weight_kg` (calculation), `fn_validate_scores` (validation) |
| Package | 1 | 1 | `pkg_coffee_quality` (spec + body, 2 private subprograms) |
| Explicit cursor + bulk | 1 | 2 | `cur_unflagged` with `BULK COLLECT ... LIMIT` and `FORALL ... SAVE EXCEPTIONS` in `refresh_quality_alerts`; `cur_top_lots` (parameterised) in `report_country_quality` |
| Window functions | 3-5 | 5 | `RANK`/`DENSE_RANK`, `LAG`, running `SUM() OVER`, `NTILE`, `AVG() OVER` + `ROW_NUMBER` (plus `RANK` inside the package report) |
| Exception handling | every subprogram | all 10 standalone subprograms and the 3 public package subprograms | predefined (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `VALUE_ERROR`, `DUP_VAL_ON_INDEX` via code, ORA-02290/02291, ORA-24381) and 13 user-defined |
| Transactions | where needed | 4 procedures + the batch job | `SAVEPOINT` / `ROLLBACK TO SAVEPOINT` inside; `COMMIT` by the caller; rollback proof in `tests/04_test_transactions.sql` |

### Parameter modes used

| Procedure | IN | OUT | IN OUT |
|---|---|---|---|
| `proc_register_assessment` | lot, certification body, grading date, cupper, ten scores | assessment id, total, grade name, alert flag | - |
| `proc_correct_score` | assessment, attribute, new score | old score, new total, new grade | - |
| `proc_review_alert` | alert id, new status | - | `p_note` (comment in, full stored note out) |
| `proc_ship_bags` | lot, bags shipped | bags remaining, kg shipped | - |
| `proc_sync_alert` | assessment | - | - |
| `pkg_coffee_quality.refresh_quality_alerts` | - | alerts created | - |

## 2. Folder layout and run order

```
plsql/
  00_run_all.sql                         installs everything in order, then runs the compile check
  README.md                              this file (answers to the design questions)
  packages/01_pkg_coffee_quality_spec.sql
  functions/02_..06_fn_*.sql
  procedures/07_..11_proc_*.sql
  packages/12_pkg_coffee_quality_body.sql
  13_verify_compilation.sql              proof that everything compiled (question 7)
  analytics/01_..05_*.sql                window-function queries, each with its business question
tests/                                   01_test_functions, 02_test_procedures, 03_test_package,
                                         04_test_transactions, 00_run_all_tests, test_results.md, results/
screenshots/                             evidence (see ph5_screenshot_checklist.md)
```

The numbers are the order to run the scripts. The package **spec** is first because the functions and procedures use its constants and exceptions; the package **body** is last because it calls `fn_quality_threshold`.

```
sqlplus rasana_admin/<your_password>@//localhost:1521/wed_29506_rasana_coffee_db
SQL> @plsql/00_run_all.sql
SQL> @tests/00_run_all_tests.sql
```
(Run both from the repository root. The Phase IV tables must be loaded: 1,339 lots, 187 alerts.)

## 3. Error codes

| Code | Meaning | Raised by |
|---|---|---|
| -20001 | lot not found | register, ship, `fn_lot_weight_kg` |
| -20002 | invalid scores (count, range, NULL) | register, correct |
| -20003 | lot already has an assessment | register |
| -20004 | assessment not found | correct, `fn_total_points`, `proc_sync_alert` |
| -20005 | invalid alert status or status move | review, `count_alerts` |
| -20006 | not enough bags in stock | ship |
| -20007 | certification body not found | register |
| -20008 | missing or invalid input | most procedures, `report_country_quality` |
| -20009 | cupper not found | register |
| -20010 | quality threshold not configured | `fn_quality_threshold` |
| -20011 | total points outside 0-100 | `fn_get_grade_id` |
| -20012 | no grade band for the points | `fn_get_grade_id` |
| -20013 | alert not found | review |
| -20099 | unexpected Oracle error, wrapped with its text | all |

---

## 4. Design questions

### 1. Which business problem does each procedure and function solve, and why should that logic live in the database?

| Object | Business problem |
|---|---|
| `proc_register_assessment` | A cupper submits the ten scores of a lot. The rules of the Phase I process (check for a duplicate, validate the scores, calculate the total, assign the grade, compare with the threshold, refer to the Quality Manager) run as one step. |
| `proc_correct_score` | A cupper fixes one wrong attribute score. The total, the grade and the alert must follow the correction, otherwise the lot is graded on a stale total. |
| `proc_review_alert` | The Quality Manager works through the 187 alerts: Open -> Reviewed -> Closed with a note. The allowed moves are enforced. |
| `proc_ship_bags` | Traceability of stock: bags leave a lot and the remaining stock and shipped weight are recorded without ever going negative. |
| `proc_sync_alert` | One place that decides whether an assessment needs an alert, so register and correct cannot disagree. |
| `fn_quality_threshold` | The 80-point line, read from `GRADE`. |
| `fn_get_grade_id` | Which grade band a total belongs to (79.99 is Below Specialty, 80 is Very Good). |
| `fn_total_points` | The total of an assessment = sum of its ten scores (the rule behind the four documented source differences). |
| `fn_lot_weight_kg` | Weight of a lot = bags x bag weight; unknown weight stays NULL. |
| `fn_validate_scores` | Is a set of scores acceptable before anything is written? |

Why in the database and not in the application: (1) the rules are written once, so a web app, a mobile app and a SQL script all get the same grade and the same alert; (2) the assessment, its ten scores and its alert are written inside the database in one unit of work, so a dropped network connection cannot leave an assessment without its scores; (3) no round trips: a registration is one call instead of about fifteen statements; (4) the bulk job (`refresh_quality_alerts`) works on thousands of rows next to the data; (5) the data is protected for every client, not only for the one application that remembers to check.

### 2. How will the code keep working if the data type or size of a column changes?

- **Anchored types.** Variables and parameters are declared with `%TYPE` (for example `lot.lot_id%TYPE`, `quality_alert.review_note%TYPE`, `grade.min_total_points%TYPE`) and the cursor row types with `%ROWTYPE`. If a column grows from `NUMBER(5,2)` to `NUMBER(7,2)`, the code follows without editing, and Oracle recompiles the objects automatically.
- **No hard-coded sizes.** `proc_review_alert` reads the real length of `REVIEW_NOTE` from `USER_TAB_COLUMNS` instead of writing `500`. `fn_validate_scores` counts the rows of `SCORE_ATTRIBUTE` instead of writing `10`.
- **Named columns in every `INSERT`**, never `INSERT INTO t VALUES (...)`, so adding a column does not break the code. No `SELECT *` is used in the subprograms.
- Only the local text buffers (`v_msg VARCHAR2(4000)`, `v_full VARCHAR2(4000)`) have a fixed size; they are far above any column.

### 3. Which values might change, and how are they kept out of the code?

| Value | Where it lives |
|---|---|
| Quality threshold (80) | Not in code at all: derived from the `GRADE` table by `fn_quality_threshold`. Changing a grade band changes the threshold everywhere. |
| Grade bands (80 / 85 / 90) | `GRADE` table, read by `fn_get_grade_id`. |
| Allowed alert statuses | Constants `gc_status_open / reviewed / closed` in the package spec (they match `ck_alert_status`). |
| Score range 0-10, total range 0-100 | Constants `gc_min_score`, `gc_max_score`, `gc_min_total_points`, `gc_max_total_points` (match `ck_score_value`, `ck_assessment_total`). |
| Validity of a grading (12 months) | `gc_validity_months`. |
| Batch size (500) and report length (5) | `gc_batch_size`, `gc_report_top_n`. |
| Number of attributes (10) | counted from `SCORE_ATTRIBUTE`. |
| Error numbers | Listed once in the spec as named exceptions mapped with `PRAGMA EXCEPTION_INIT`. |

### 4. Which Oracle errors can each subprogram raise, and how are they turned into messages a user can understand?

Each subprogram has the same two-layer handler: errors we raised ourselves (-20000 to -20999) are re-raised unchanged; everything else is translated.

| Oracle error | Where it can happen | Message the user sees |
|---|---|---|
| `NO_DATA_FOUND` (ORA-01403) | `SELECT INTO` in the functions, `proc_correct_score`, `proc_review_alert`, `proc_ship_bags` | "Lot 0 does not exist." (-20001), "Assessment ... does not exist." (-20004), "Alert ... does not exist." (-20013) |
| `TOO_MANY_ROWS` (ORA-01422) | `fn_get_grade_id` if two bands share a minimum | -20012 "Two grade bands share the same minimum points." |
| `DUP_VAL_ON_INDEX` (ORA-00001) | `proc_register_assessment` insert | -20003 "This assessment already exists." |
| Check constraint (ORA-02290) | register (total, dates), correct, review (status), ship (stock) | -20008 / -20005 / -20006 with the plain reason |
| Parent key not found (ORA-02291) | register insert | -20008 "A related record does not exist." |
| `VALUE_ERROR` (ORA-06502) | text or number too large | -20008 "A value is too large or of the wrong type." (in `fn_validate_scores` a malformed value simply returns `'N'`) |
| Bulk errors (ORA-24381) | `FORALL ... SAVE EXCEPTIONS` in `refresh_quality_alerts` | the good rows are kept; each skipped assessment is printed with its error |
| Anything else | all | -20099 "`<subprogram>` failed: `<Oracle text>`", so nothing is hidden |

Business-rule failures (duplicate lot, bad score, not enough bags, backwards status move) are raised by us with a plain-language message before Oracle ever fails.

### 5. Where should each COMMIT happen?

**In the program that calls the procedures, never inside them.** Reasons from this project:
- Registering an assessment is often one step in a bigger job (for example registering a whole cupping session of 20 lots). If `proc_register_assessment` committed, lot 7 failing could not undo lots 1-6. With the commit in the caller, the caller decides whether the unit is one lot or the whole session.
- The procedures call each other (`register` -> `proc_sync_alert`). A commit in the middle would defeat the rollback of the outer procedure.
- Each procedure protects its own work with a `SAVEPOINT` taken at the start and `ROLLBACK TO SAVEPOINT` in the handler, so a failed call leaves **no partial work**, while the caller's earlier work stays intact.
- The same applies to `refresh_quality_alerts`: the caller commits after reading how many alerts were created.
- The test scripts play the caller: `04_test_transactions.sql` shows `COMMIT`, `ROLLBACK` and a caller `SAVEPOINT`.

### 6. What does each window-function result tell the business, and what decision follows?

| Script | Function | What it shows | Decision |
|---|---|---|---|
| `01_rank_best_lots_per_country` | `RANK`, `DENSE_RANK` | The three best lots of every country; ties show as equal ranks. | Which lots to send as samples to buyers; a country whose best lot is under 80 has nothing to promote. |
| `02_lag_quality_trend_by_year` | `LAG` | Average score of each major country compared with its previous harvest year. | A drop over consecutive years triggers an investigation of mills and processing methods. |
| `03_running_total_bags_by_year` | `SUM() OVER` running total, `RATIO_TO_REPORT` | Bags harvested per species and year, the cumulative total and each year's share. | Plan storage and shipping capacity for the heavy years. |
| `04_ntile_quality_quartiles` | `NTILE(4)` | Score range of the best 25 % ... weakest 25 % of lots and how many in each fall below 80. | Premium price for quartile 1; target quality-improvement support at quartile 4. |
| `05_avg_over_lots_below_country_average` | `AVG() OVER (PARTITION BY)`, `ROW_NUMBER` | The ten lots furthest below their own country's average. | Send a quality advisor to those farms and mills: the problem is local, not the whole origin. |

**Results observed on the loaded data (run on 2026-12-11, PDB `wed_29506_rasana_coffee_db`)**

| Script | What the result showed | Decision it supports |
|---|---|---|
| 01 rank | 96 rows: up to three best lots for each of 35 origins; ties share a rank (three US lots tie at 87.92 and all rank 1; for El Salvador's third lot RANK is 3 but DENSE_RANK is 2). Three origins have no lot at 80 points or above: Cote d'Ivoire (best 79.33), Ecuador (78.75) and the Unspecified group (79.08). | Offer the rank 1-3 lots as buyer samples; nothing specialty-grade to promote from those three origins. |
| 02 lag | 80 country-years. Brazil falls from 86.17 (2010) to 80.99 (2017) with a decline in five of the seven steps. Honduras 2017 drops 8.32 points (82.78 to 74.46) over 11 lots. Single-lot years (Guatemala 2011, Honduras 2018) swing widely and are noise; Mexico 2012 (182 lots, -3.07) is a reliable signal. | Investigate Brazil's mills and processing first, then Honduras 2017. Ignore changes based on one or two lots. |
| 03 running total | Arabica totals 193,336 bags; 2012-2014 carry about 57 % of them (19.9 + 16.9 + 20.5). Robusta peaks in 2014 (31.5 %); its 2016 value of 2 bags looks like a data gap. The figures are bags in the assessed lots of this database, not national production. | Plan storage and shipping capacity for the heavy harvest years. |
| 04 ntile | The four quartiles hold 335 / 335 / 335 / 334 lots. Quartile 1 scores 83.67 to 90.58. All 187 below-threshold lots sit in quartile 4 (range 0 to 81.08, average 78.57, pulled down by a 0-point lot). Equal scores at the quartile edges are split between two groups by NTILE, so the boundaries are approximate. | Premium price tier for quartile 1; direct quality-improvement support at quartile 4. |
| 05 avg over | The ten lots furthest below their own country's average. Honduras lot 1311 scores 0 and is probably a data-entry value to verify, not a real result. The next lots are real concerns: Guatemala 1310 (59.83, 22.02 below its country average), Nicaragua 1309 (63.08) and Mexico 1307 (68.33). Honduras lots 1305 and 1306 come from the same farm and tie at 69.17. | Verify lot 1311's record, then send a quality advisor to the farms and mills of the other lots. |

### 7. How will I prove that every object compiled without errors?

1. Every script ends with `SHOW ERRORS <TYPE> <name>`, which prints nothing when the object compiled cleanly and prints the line and position of any error otherwise.
2. `plsql/13_verify_compilation.sql` (also called by `00_run_all.sql`) lists all 12 objects from `USER_OBJECTS` with `STATUS = VALID`, lists any rows of `USER_ERRORS` (expected: none), and prints a summary line: *"No compilation errors - all objects are VALID."*
3. A screenshot of that output (showing the PDB name from `SHOW CON_NAME`) is stored in `screenshots/`.
4. The test scripts exercise every subprogram at run time, which proves that the code not only compiles but behaves.

### 8. Naming convention and why it matters

| Element | Convention | Example |
|---|---|---|
| Procedure | `proc_<verb>_<object>` | `proc_register_assessment` |
| Function | `fn_<what_it_returns>` | `fn_total_points` |
| Package | `pkg_<area>` | `pkg_coffee_quality` |
| Explicit cursor | `cur_<what>` | `cur_unflagged`, `cur_top_lots` |
| User-defined exception | `e_<problem>` | `e_lot_not_found` |
| Parameter | `p_<name>` | `p_assessment_id` |
| Local variable | `v_<name>` | `v_threshold` |
| Package constant | `gc_<name>` | `gc_status_open` |
| Collection type | `t_<name>` | `t_unflagged` |
| Savepoint | `sp_<procedure>` | `sp_register_assessment` |
| Script files | `NN_<object>.sql`, NN = run order | `08_proc_register_assessment.sql` |

It matches the Phase IV rules (`pk_`, `fk_`, `idx_`, `vw_`). A convention matters because a parameter `p_lot_id` can never be confused with the column `lot_id` inside a `WHERE` clause (a classic bug that silently compares a column with itself), a reader sees at once whether a name is a variable, a parameter or a constant, and `USER_OBJECTS` sorted by name groups all functions together and all procedures together.

---

## 5. Notes and limits

- **Stored totals vs sum of scores.** An audit of the loaded data found that 664 of the 1,339 assessments match exactly, 675 differ, 66 differ by more than 0.01, and the largest difference is 0.50. For that reason no procedure ever rewrites the loaded totals in bulk. `proc_register_assessment` only inserts new rows (total = sum of the ten scores). `proc_correct_score` recalculates the total of the ONE assessment being corrected, on purpose, because its score has just changed. `fn_total_points` always returns the sum of the scores, so it can be compared with the stored total.
- A closed alert is not re-created by `refresh_quality_alerts` (the manager closed it on purpose). A **correction** that drops a lot below the threshold again does open a new alert, because that is a new event.
- Business rule "one assessment per lot" is enforced by `proc_register_assessment`; the Phase IV schema has no unique constraint for it. Adding `UNIQUE (lot_id)` on `CUPPING_ASSESSMENT` would also protect it against direct `INSERT`s.
