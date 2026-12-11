<!--
Name       : NDAGIJIMANA RASANA Bonte
Student ID : 29506
Group      : D
Project    : CoffeeTrack
Course     : INSY 8311 - Database Development with PL/SQL
-->
# Phase VI - Advanced Programming and Auditing

Rule: no INSERT, UPDATE or DELETE on weekdays (Mon-Fri) or on public holidays of the upcoming month.
Every attempt (ALLOWED or DENIED) is written to `AUDIT_LOG` with the user name.
Full explanation and evidence: `docs/phase6_report.pdf`.

## Install (from the repository root, as RASANA_ADMIN, in `wed_29506_rasana_coffee_db`)

Phase V (`plsql/00_run_all.sql`) must already be installed.

```
SET FEEDBACK ON
@plsql/triggers/00_install_phase6.sql
```

It prints `ALL 13 PHASE VI OBJECTS VALID` at the end. The installer drops and recreates `HOLIDAYS`, `AUDIT_LOG`
and `APP_CONFIG`, so the audit history is lost if it is run again.

| Script | Content |
|---|---|
| 20 | HOLIDAYS table, Rwanda 2026 and 2027 (35 rows) |
| 21 | AUDIT_LOG (append-only) and APP_CONFIG |
| 22 | `pkg_test_clock` - admin-only test date that expires |
| 23 | `fn_day_status`, `fn_holiday_name`, `vw_upcoming_holidays` |
| 24, 25 | `pkg_security` (rule and autonomous audit logging) |
| 26 | simple triggers on LOT, ASSESSMENT_SCORE, QUALITY_ALERT |
| 27 | compound trigger on CUPPING_ASSESSMENT |
| 28 | roles, users, profile (lab passwords only) |
| 29 | `proc_search_lots` (SQL-injection-safe search) |

## Tests, queries, trace

```
@tests/phase6/01_test_rule.sql                  -- 48 tests
@tests/phase6/02_test_users_and_privileges.sql  -- users and privileges (demonstration)
@tests/phase6/03_test_sql_injection.sql         -- 13 tests
@queries/02_audit_log_queries.sql               -- audit reports
@trace/01_trace_transaction1_write.sql          -- SQL Trace, then TKPROF (see trace/03_tkprof_commands.txt)
@trace/02_trace_transaction2_read.sql
```

## Important notes

* **Holiday window.** A date is a restricted holiday if it is in HOLIDAYS and between the first day of the current month and the
  last day of the next month. In December the next month is January of the next year, so next year's holidays must be loaded.
* **Testing on a weekday.** The rule uses `pkg_test_clock.get_date`. As the owner:
  `EXEC pkg_test_clock.set_test_date(DATE '2026-12-12')` (a Saturday; lasts 60 minutes) and `EXEC pkg_test_clock.clear_test_date`.
  Audit rows made with a test date have `simulated = 'Y'`.
* **Phase V and Phase IV scripts change data**, so once the triggers exist they are denied on a real weekday. To re-run them,
  first set a test date that is a weekend, for example `EXEC pkg_test_clock.set_test_date(DATE '2026-12-12')`, then clear it.
* **Passwords** in script 28 are lab-only.
