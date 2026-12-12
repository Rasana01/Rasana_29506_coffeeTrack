# Phase V tests

Student: NDAGIJIMANA RASANA Bonte | ID 29506 | Group D | Project: CoffeeTrack

## How to run (from the repository root, connected as RASANA_ADMIN in the PDB)

```
sqlplus rasana_admin/<your_password>@//localhost:1521/wed_29506_rasana_coffee_db
SQL> @plsql/00_run_all.sql          -- install and compile first
SQL> @tests/00_run_all_tests.sql    -- runs the four test scripts
```

Each script spools its output to `tests/results/*.log`. Every test line looks like

```
R-07   Edge     PASS  total 79.99 -> Below Specialty, alert | expected=[79.99|Below Specialty|Y] actual=[79.99|Below Specialty|Y]
```

and each script ends with `passed: N   failed: 0`. All scripts roll back, so the data is left as loaded (script 04 part B commits one temporary lot and deletes it again).
`tests/test_results.md` lists all 128 tests with their expected and actual values (all passed on 2026-12-11).

| Script | Covers |
|---|---|
| `01_test_functions.sql` | the 5 functions |
| `02_test_procedures.sql` | the 5 procedures |
| `03_test_package.sql` | `count_alerts`, `refresh_quality_alerts`, `report_country_quality`, and that private `log_msg` is hidden |
| `04_test_transactions.sql` | rollback proof, COMMIT/ROLLBACK/SAVEPOINT |

## Answers to the testing questions

1. **Which normal inputs should succeed?** A valid set of ten scores for a lot without an assessment (R-01, R-04), a score correction (C-01), a legal alert move (A-01, A-02), shipping fewer bags than in stock (S-01), the lookups, calculations and validation (the Normal rows of script 01). Each must return the printed expected value.
2. **Which edge cases sit on the boundaries?** 79.99 / 80 / 84.99 / 85 / 89.99 / 90 points, totals 0 and 100, scores 0 and 10, shipping exactly all bags (stock becomes 0), shipping 1 bag, a note that fills the whole column, a lot with unknown bag weight, an assessment with no scores, a country name in lower case, running the batch job twice. Each is a numbered test with its expected result.
3. **Which invalid inputs must be rejected?** Unknown lot, assessment, alert, certification body, cupper (-20001, -20004, -20013, -20007, -20009); wrong number of scores or a score outside 0-10 (-20002); a second assessment for a lot (-20003); a backwards or repeated status, or an unknown status (-20005); more bags than in stock (-20006); 0, negative, fractional or NULL bags, NULL date, closing an alert without a note (-20008). Each test shows the expected error number and the actual one.
4. **How is each test recorded?** One line per test with ID, type, PASS/FAIL, description, expected and actual value, written to `tests/results/*.log` by `SPOOL`, summarised in `test_results.md`, and shown in the screenshots.
5. **How is it proved that a failed transaction leaves the data unchanged?** `04_test_transactions.sql` part A creates a temporary trigger that makes the last step of the procedures (the alert insert) fail. `proc_register_assessment` has by then inserted the assessment and its ten scores, and `proc_correct_score` has updated a score, the total and the grade. After the failure the script compares row counts, the sum of all scores and the original score/total/grade with the values taken before the call: they are identical (X-02, X-03, X-05, X-06). Part B shows that the caller's ROLLBACK, COMMIT and SAVEPOINT work as described (X-07 to X-13).
