<!--
Name: NDAGIJIMANA RASANA Bonte | Student ID 29506 | Group D | Project CoffeeTrack
Course: INSY 8311 - Database Development with PL/SQL
-->
# Live demo order and likely questions

## Before the exam (5 minutes)
- Open SQL*Plus as RASANA_ADMIN and make sure no test date is left: `EXEC pkg_test_clock.clear_test_date;`
- Start the app: `py -m streamlit run innovation/app.py` and open http://localhost:8501
- Have the GitHub README open in a browser tab.

## Demo (follow this order)
1. **GitHub README** - show title, ERD, how to run, pipeline.
2. **Connect to the PDB**: `sqlplus rasana_admin/<your_password>@localhost:1521/wed_29506_rasana_coffee_db`, then `SHOW CON_NAME` (WED_29506_RASANA_COFFEE_DB).
3. **One procedure and one function**: on a weekend, or after `EXEC pkg_test_clock.set_test_date(DATE '2026-12-12');`
   - function: `SELECT fn_total_points(...)` (see plsql/README.md for a sample call)
   - procedure: `proc_correct_score` (or the Phase V test calls), then `SELECT` the changed row.
4. **Denied action**: `EXEC pkg_test_clock.set_test_date(DATE '2026-12-14');` (Monday), try an `UPDATE` on `assessment_score`: you get `ORA-20901 DENIED`. Then `SELECT * FROM audit_log ORDER BY audit_id DESC FETCH FIRST 5 ROWS ONLY;`
5. **Innovation (app)**: log in as `cupper_user`, save a correction (denied on the simulated Monday), then `auditor_user` shows the DENIED row. Clear the test date at the end.
6. **Pipeline** (docs/pipeline/data_pipeline.png) - 8 stages left to right, then questions.

## Questions to be ready for
- **Why Streamlit instead of APEX?** XE 21c has no APEX built in; it needs a separate APEX and ORDS install. Streamlit gives the same form and dashboard and keeps the rules in the database.
- **How do you know the app cannot bypass the rule?** It only calls procedures; the trigger fires on the tables for every user, so the app gets the same ORA-20901 as SQL*Plus.
- **Why is the audit row still there after the rollback?** `log_attempt` is an autonomous transaction, it commits on its own.
- **What stops SQL injection?** Bind variables, a whitelist for the sort column, `DBMS_ASSERT`. Show `proc_search_lots` and test 03.
- **What does the compound trigger do?** It collects the rows in the statement and checks the rule once, avoiding the mutating-table error.
- **What is 3NF here?** Every non-key column depends on the key only; lookup tables (country, region, species, method) hold repeated values once.
- **Why does the holiday check look at this month and next month?** That is how I read the brief (the current and the upcoming month); `fn_day_status` is the one place to change.
- **Change something live**: the rule is in `pkg_security.enforce`; the threshold is in `fn_quality_threshold`.
