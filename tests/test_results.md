# Test plan and results

Student: NDAGIJIMANA RASANA Bonte | ID 29506 | Group D | Project: CoffeeTrack

This table is generated from the test scripts: **Expected** is what each script compares against.
The **Actual** and **Pass?** columns were filled from the log files in `tests/results/`, produced by running the scripts on 2026-12-11 in the PDB `wed_29506_rasana_coffee_db` as `RASANA_ADMIN`.
Every log line already shows `PASS/FAIL`, the expected value and the actual value, so the comparison is printed for you;
the `.log` files in `tests/results/` are the recorded evidence.

How to read an expected value: `85|Excellent|N` = total points | grade | alert raised (`Y`/`N`). `7|180` = bags left | kg shipped. A number such as `-20004` means the call must fail with ORA-20004.

| Script | Test | Type | What is tested | Expected | Actual | Pass? |
|---|---|---|---|---|---|---|
| 01_test_functions | F-01 | Normal | threshold read from GRADE table | `80` | `80` | PASS |
| 01_test_functions | F-02 | Normal | grade for 85.5 points | `Excellent` | `Excellent` | PASS |
| 01_test_functions | F-03 | Normal | grade for 82 points | `Very Good` | `Very Good` | PASS |
| 01_test_functions | F-04 | Normal | grade for 95 points | `Outstanding` | `Outstanding` | PASS |
| 01_test_functions | F-05 | Normal | grade for 70 points | `Below Specialty` | `Below Specialty` | PASS |
| 01_test_functions | F-06 | Edge | grade for 0 points | `Below Specialty` | `Below Specialty` | PASS |
| 01_test_functions | F-07 | Edge | grade for 79.99 points | `Below Specialty` | `Below Specialty` | PASS |
| 01_test_functions | F-08 | Edge | grade for 80 points | `Very Good` | `Very Good` | PASS |
| 01_test_functions | F-09 | Edge | grade for 84.99 points | `Very Good` | `Very Good` | PASS |
| 01_test_functions | F-10 | Edge | grade for 85 points | `Excellent` | `Excellent` | PASS |
| 01_test_functions | F-11 | Edge | grade for 89.99 points | `Excellent` | `Excellent` | PASS |
| 01_test_functions | F-12 | Edge | grade for 90 points | `Outstanding` | `Outstanding` | PASS |
| 01_test_functions | F-13 | Edge | grade for 100 points | `Outstanding` | `Outstanding` | PASS |
| 01_test_functions | F-14 | Invalid | grade for -0.01 points rejected | `-20011` | `-20011` | PASS |
| 01_test_functions | F-15 | Invalid | grade for 100.01 points rejected | `-20011` | `-20011` | PASS |
| 01_test_functions | F-16 | Invalid | grade for NULL points rejected | `-20011` | `-20011` | PASS |
| 01_test_functions | F-17 | Normal | sum of the scores of assessment 1230 | `78.83` | `78.83` | PASS |
| 01_test_functions | F-18 | Normal | sum of the scores of assessment 626 | `82.64` | `82.64` | PASS |
| 01_test_functions | F-19 | Normal | sum of the scores of assessment 962 | `81.23` | `81.23` | PASS |
| 01_test_functions | F-20 | Normal | sum of the scores of assessment 1193 | `79.11` | `79.11` | PASS |
| 01_test_functions | F-21 | Edge | assessment with no scores returns 0 | `0` | `0` | PASS |
| 01_test_functions | F-22 | Invalid | assessment 0 does not exist | `-20004` | `-20004` | PASS |
| 01_test_functions | F-23 | Invalid | assessment NULL | `-20004` | `-20004` | PASS |
| 01_test_functions | F-24 | Normal | weight of lot 1 = bags x bag weight | `(computed in the script)` | `18000` | PASS |
| 01_test_functions | F-25 | Edge | lot with unknown bag weight returns NULL | `NULL` | `NULL` | PASS |
| 01_test_functions | F-26 | Edge | lot with 0 bags weighs 0 | `0` | `0` | PASS |
| 01_test_functions | F-27 | Invalid | lot 0 does not exist | `-20001` | `-20001` | PASS |
| 01_test_functions | F-28 | Invalid | lot NULL | `-20001` | `-20001` | PASS |
| 01_test_functions | F-29 | Normal | ten scores of 8 | `Y` | `Y` | PASS |
| 01_test_functions | F-30 | Edge | ten scores of 0 (lower boundary) | `Y` | `Y` | PASS |
| 01_test_functions | F-31 | Edge | ten scores of 10 (upper boundary) | `Y` | `Y` | PASS |
| 01_test_functions | F-32 | Edge | mixed 0 and 10 at the ends | `Y` | `Y` | PASS |
| 01_test_functions | F-33 | Edge | last score exactly 10 | `Y` | `Y` | PASS |
| 01_test_functions | F-34 | Invalid | only 9 scores | `N` | `N` | PASS |
| 01_test_functions | F-35 | Invalid | 11 scores | `N` | `N` | PASS |
| 01_test_functions | F-36 | Invalid | empty list | `N` | `N` | PASS |
| 01_test_functions | F-37 | Invalid | one score 10.01 (above maximum) | `N` | `N` | PASS |
| 01_test_functions | F-38 | Invalid | one score -0.01 (below minimum) | `N` | `N` | PASS |
| 01_test_functions | F-39 | Invalid | one score NULL | `N` | `N` | PASS |
| 01_test_functions | F-40 | Invalid | NULL list | `N` | `N` | PASS |
| 01_test_functions | F-41 | Normal | fn_validate_scores can be called from SQL | `Y` | `Y` | PASS |
| 02_test_procedures | R-01 | Normal | ten scores of 8.5 -> Excellent, no alert | `85\|Excellent\|N` | `85\|Excellent\|N` | PASS |
| 02_test_procedures | R-02 | Normal | ten score rows written | `10` | `10` | PASS |
| 02_test_procedures | R-03 | Normal | expiration = grading date + 12 months - 1 day | `(computed in the script)` | `20270114` | PASS |
| 02_test_procedures | R-04 | Normal | ten scores of 7.9 -> Below Specialty, alert raised | `79\|Below Specialty\|Y` | `79\|Below Specialty\|Y` | PASS |
| 02_test_procedures | R-05 | Normal | one Open alert exists for it | `1` | `1` | PASS |
| 02_test_procedures | R-06 | Edge | total exactly 80 -> Very Good, no alert | `80\|Very Good\|N` | `80\|Very Good\|N` | PASS |
| 02_test_procedures | R-07 | Edge | total 79.99 -> Below Specialty, alert | `79.99\|Below Specialty\|Y` | `79.99\|Below Specialty\|Y` | PASS |
| 02_test_procedures | R-08 | Edge | total 90 -> Outstanding | `90\|Outstanding\|N` | `90\|Outstanding\|N` | PASS |
| 02_test_procedures | R-09 | Edge | maximum 100 -> Outstanding | `100\|Outstanding\|N` | `100\|Outstanding\|N` | PASS |
| 02_test_procedures | R-10 | Edge | minimum 0 -> Below Specialty, alert | `0\|Below Specialty\|Y` | `0\|Below Specialty\|Y` | PASS |
| 02_test_procedures | R-11 | Invalid | lot 0 does not exist | `-20001` | `-20001` | PASS |
| 02_test_procedures | R-12 | Invalid | lot 1 already has an assessment | `-20003` | `-20003` | PASS |
| 02_test_procedures | R-13 | Invalid | only 9 scores | `-20002` | `-20002` | PASS |
| 02_test_procedures | R-14 | Invalid | a score of 10.01 | `-20002` | `-20002` | PASS |
| 02_test_procedures | R-15 | Invalid | a negative score | `-20002` | `-20002` | PASS |
| 02_test_procedures | R-16 | Invalid | NULL score list | `-20002` | `-20002` | PASS |
| 02_test_procedures | R-17 | Invalid | certification body 0 does not exist | `-20007` | `-20007` | PASS |
| 02_test_procedures | R-18 | Invalid | grading date NULL | `-20008` | `-20008` | PASS |
| 02_test_procedures | R-19 | Invalid | cupper 0 does not exist | `-20009` | `-20009` | PASS |
| 02_test_procedures | R-20 | Invalid | lot NULL | `-20008` | `-20008` | PASS |
| 02_test_procedures | R-21 | Invalid | rejected calls wrote nothing for the lot | `0` | `0` | PASS |
| 02_test_procedures | C-00 | Setup | assessment of 8.5 x 10 for the correction tests | `85\|Excellent\|N` | `85\|Excellent\|N` | PASS |
| 02_test_procedures | C-01 | Normal | 8.5 -> 7.5 (total 84, Very Good) | `8.5\|84\|Very Good` | `8.5\|84\|Very Good` | PASS |
| 02_test_procedures | C-02 | Edge | 7.5 -> 3.5 gives exactly 80, still Very Good | `7.5\|80\|Very Good` | `7.5\|80\|Very Good` | PASS |
| 02_test_procedures | C-03 | Edge | 3.5 -> 3.49 gives 79.99, Below Specialty | `3.5\|79.99\|Below Specialty` | `3.5\|79.99\|Below Specialty` | PASS |
| 02_test_procedures | C-04 | Normal | an Open alert was created by the correction | `1` | `1` | PASS |
| 02_test_procedures | C-05 | Normal | 3.49 -> 8.5 back to 85, Excellent | `3.49\|85\|Excellent` | `3.49\|85\|Excellent` | PASS |
| 02_test_procedures | C-06 | Normal | the alert was closed automatically | `1` | `1` | PASS |
| 02_test_procedures | C-07 | Edge | same value again (no change) | `8.5\|85\|Excellent` | `8.5\|85\|Excellent` | PASS |
| 02_test_procedures | C-08 | Edge | lower boundary 0 (total 76.5) | `8.5\|76.5\|Below Specialty` | `8.5\|76.5\|Below Specialty` | PASS |
| 02_test_procedures | C-09 | Edge | upper boundary 10 (total 86.5) | `0\|86.5\|Excellent` | `0\|86.5\|Excellent` | PASS |
| 02_test_procedures | C-10 | Invalid | score 10.01 | `-20002` | `-20002` | PASS |
| 02_test_procedures | C-11 | Invalid | score -0.01 | `-20002` | `-20002` | PASS |
| 02_test_procedures | C-12 | Invalid | score NULL | `-20002` | `-20002` | PASS |
| 02_test_procedures | C-13 | Invalid | assessment 0 does not exist | `-20004` | `-20004` | PASS |
| 02_test_procedures | C-14 | Invalid | attribute 0 is not scored | `-20008` | `-20008` | PASS |
| 02_test_procedures | C-15 | Invalid | rejected corrections left the total unchanged | `86.5` | `86.5` | PASS |
| 02_test_procedures | A-01 | Normal | Open -> Reviewed with a note | `Reviewed\|Y` | `Reviewed\|Y` | PASS |
| 02_test_procedures | A-02 | Normal | Reviewed -> Closed with a note | `Closed\|Y` | `Closed\|Y` | PASS |
| 02_test_procedures | A-03 | Invalid | Closed -> Open (backwards) | `-20005` | `-20005` | PASS |
| 02_test_procedures | A-04 | Invalid | Closed -> Closed (repeat) | `-20005` | `-20005` | PASS |
| 02_test_procedures | A-05 | Invalid | unknown status Done | `-20005` | `-20005` | PASS |
| 02_test_procedures | A-06 | Invalid | status NULL | `-20005` | `-20005` | PASS |
| 02_test_procedures | A-07 | Invalid | alert 0 does not exist | `-20013` | `-20013` | PASS |
| 02_test_procedures | A-08 | Invalid | closing without a note | `-20008` | `-20008` | PASS |
| 02_test_procedures | A-09 | Invalid | the failed attempts left the alert Open | `1` | `1` | PASS |
| 02_test_procedures | A-10 | Edge | Open -> Closed directly with a note | `Closed\|Y` | `Closed\|Y` | PASS |
| 02_test_procedures | A-11 | Edge | a note that fills the whole column is cut to the column length | `(computed in the script)` | `500` | PASS |
| 02_test_procedures | S-01 | Normal | ship 3 of 10 bags (180 kg) | `7\|180` | `7\|180` | PASS |
| 02_test_procedures | S-02 | Edge | ship all remaining 7 bags -> 0 left | `0\|420` | `0\|420` | PASS |
| 02_test_procedures | S-03 | Invalid | ship 1 bag from an empty lot | `-20006` | `-20006` | PASS |
| 02_test_procedures | S-04 | Edge | ship the minimum, 1 bag | `9\|60` | `9\|60` | PASS |
| 02_test_procedures | S-05 | Invalid | ship 10 when only 9 are left | `-20006` | `-20006` | PASS |
| 02_test_procedures | S-06 | Invalid | the failed shipment left the stock at 9 | `9` | `9` | PASS |
| 02_test_procedures | S-07 | Invalid | 0 bags | `-20008` | `-20008` | PASS |
| 02_test_procedures | S-08 | Invalid | negative bags | `-20008` | `-20008` | PASS |
| 02_test_procedures | S-09 | Invalid | 2.5 bags (not whole) | `-20008` | `-20008` | PASS |
| 02_test_procedures | S-10 | Invalid | bags NULL | `-20008` | `-20008` | PASS |
| 02_test_procedures | S-11 | Invalid | lot 0 does not exist | `-20001` | `-20001` | PASS |
| 02_test_procedures | S-12 | Edge | lot with unknown bag weight: weight is NULL (the value after \| is empty = NULL) | `3\|` | `3\|` | PASS |
| 03_test_package | P-01 | Normal | count_alerts() = all alerts | `(computed in the script)` | `187` | PASS |
| 03_test_package | P-02 | Normal | count_alerts(Open) | `(computed in the script)` | `187` | PASS |
| 03_test_package | P-03 | Edge | count_alerts(Closed) (may be 0) | `(computed in the script)` | `0` | PASS |
| 03_test_package | P-04 | Invalid | unknown status Bogus | `-20005` | `-20005` | PASS |
| 03_test_package | P-05 | Invalid | lower-case status is not accepted | `-20005` | `-20005` | PASS |
| 03_test_package | P-06 | Normal | 2 alerts were deleted: they are re-created (plus any others missing) | `(computed in the script)` | `2` | PASS |
| 03_test_package | P-07 | Normal | no assessment below the threshold is left without an alert | `0` | `0` | PASS |
| 03_test_package | P-08 | Edge | second run has nothing to do (idempotent) | `0` | `0` | PASS |
| 03_test_package | P-09 | Edge | an alert closed on purpose is not re-created | `0` | `0` | PASS |
| 03_test_package | P-10 | Normal | report for the biggest country (<country>) | `OK` | `OK` | PASS |
| 03_test_package | P-11 | Edge | country name in lower case still works | `OK` | `OK` | PASS |
| 03_test_package | P-12 | Invalid | country Atlantis does not exist | `-20008` | `-20008` | PASS |
| 03_test_package | P-13 | Invalid | country NULL | `-20008` | `-20008` | PASS |
| 03_test_package | P-14 | Invalid | log_msg is private: calling it from outside fails (PLS-00302) | `-6550` | `-6550` | PASS |
| 04_test_transactions | X-01 | Invalid | the call fails with the blocked-alert error | `-20999` | `-20999` | PASS |
| 04_test_transactions | X-02 | Normal | assessment, score and alert counts are unchanged | `(computed in the script)` | `1339 assessments, 13390 scores (sum 109917.82), 187 alerts` | PASS |
| 04_test_transactions | X-03 | Normal | the lot has no assessment | `0` | `0` | PASS |
| 04_test_transactions | X-04 | Invalid | the correction fails with the blocked-alert error | `-20999` | `-20999` | PASS |
| 04_test_transactions | X-05 | Normal | score, total and grade are exactly as before | `(computed in the script)` | `10\|80\|22` | PASS |
| 04_test_transactions | X-06 | Normal | row counts are unchanged | `(computed in the script)` | `1339 assessments, 13390 scores (sum 109917.82), 187 alerts` | PASS |
| 04_test_transactions | X-07 | Normal | before the rollback the new rows are visible | `changed` | `changed` | PASS |
| 04_test_transactions | X-08 | Normal | after ROLLBACK the data is back to the baseline | `(computed in the script)` | `1339 assessments, 13390 scores (sum 109917.82), 187 alerts` | PASS |
| 04_test_transactions | X-09 | Normal | after COMMIT a later ROLLBACK does not remove the assessment | `1` | `1` | PASS |
| 04_test_transactions | X-10 | Normal | clean-up (delete lot, CASCADE) returns the data to the baseline | `(computed in the script)` | `1339 assessments, 13390 scores (sum 109917.82), 187 alerts` | PASS |
| 04_test_transactions | X-11 | Normal | the first assessment survived the rollback to the savepoint | `1` | `1` | PASS |
| 04_test_transactions | X-12 | Normal | the second lot and its assessment are gone | `0` | `0` | PASS |
| 04_test_transactions | X-13 | Normal | after the final ROLLBACK the data equals the baseline | `(computed in the script)` | `1339 assessments, 13390 scores (sum 109917.82), 187 alerts` | PASS |

Total tests: 128 | Passed: 128 | Failed: 0
