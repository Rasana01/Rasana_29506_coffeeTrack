<!--
Name       : NDAGIJIMANA RASANA Bonte
Student ID : 29506 | Group D | Project CoffeeTrack
Course     : INSY 8311 - Database Development with PL/SQL
-->
# CoffeeTrack innovation: Streamlit app on the Oracle PDB

## What it does
A web app that connects directly to the real database `wed_29506_rasana_coffee_db`.
The user logs in with their **own database account**; what they see depends on their role.

| Role | Pages |
|---|---|
| `role_cupper` (cupper_user) | Dashboard, Correct a score, Register an assessment |
| `role_quality_mgr` (manager_user) | Dashboard, Review alerts |
| `role_auditor` (auditor_user) | Audit log (security monitoring) |

A banner at the top shows today's rule status (ALLOWED / weekday / holiday) taken from `vw_app_day_status`.

## Change from the Phase 0 option
Phase 0 proposed **Oracle APEX**. Oracle Database 21c XE does not include APEX; it needs a separate APEX + ORDS
installation, which was too risky for the time left. I replaced it with **Python Streamlit + python-oracledb**.
It gives the same result I promised (an entry form that calls my procedure, plus a quality dashboard) and the
same security idea: the app has no business rules of its own.

## Tool and versions
- Python 3.14.5 (Windows)
- Streamlit 1.68.0, python-oracledb 26.2.0 (thin mode, no Oracle Client needed), pandas 3.0.3
- Oracle Database 21c XE (21.3.0.0.0)

## How the rules stay in PL/SQL
- The app **reads only through views** (`vw_app_*`, created in `00_app_views_and_grants.sql`).
- The app **writes only by calling** `proc_correct_score`, `proc_register_assessment`, `proc_review_alert`.
- It never runs `INSERT/UPDATE/DELETE` itself and every value goes in as a **bind variable** (no string building).
- On a weekday or holiday the Phase VI trigger raises `ORA-20901` / `ORA-20902`; the app shows that message,
  does a rollback, and the attempt is written to `audit_log`.
- No password is stored anywhere in the code. The DSN comes from the env variable `COFFEE_DSN`.

## How to run
1. As `RASANA_ADMIN` in SQL*Plus, from the repo root: `@innovation/00_app_views_and_grants.sql`
2. Install: `pip install -r innovation/requirements.txt`
3. (Optional) set the connection: `set COFFEE_DSN=localhost:1521/wed_29506_rasana_coffee_db`
4. Start: `streamlit run innovation/app.py`
5. Open http://localhost:8501 and log in with a lab user, password `<your_password>`.

## Live demo steps
1. Log in as `cupper_user`: show the dashboard and the day banner.
2. On a weekday: Correct a score -> Save. The app shows `ORA-20901 DENIED`.
3. Log in as `auditor_user`: the Audit log page shows the new DENIED row.
4. For an allowed case set the test date in SQL*Plus: `EXEC pkg_test_clock.set_test_date(DATE '2026-12-12');`
   then repeat step 2: the correction is saved. Reset with `EXEC pkg_test_clock.clear_test_date;`
   (use `DATE '2026-12-14'`, a Monday, to simulate a weekday for the denial)
5. Log in as `intern_user`: "no role for this application", nothing shown.

## Screenshots
| File | Shows |
|---|---|
| `01_dashboard_cupper.png` | cupper_user logged in, day banner ALLOWED, dashboard |
| `02_correct_score_allowed.png` | correction saved on a Saturday through `proc_correct_score` |
| `03_weekday_banner.png` | banner after simulating Monday 14 Dec 2026 |
| `04_weekday_denied.png` | the same correction refused: `ORA-20901 DENIED` |
| `05_audit_log_auditor.png` | auditor_user sees the DENIED attempt in `audit_log` |
| `06_intern_no_role.png` | intern_user has no role, nothing is shown |
