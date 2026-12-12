# ============================================================
# Name       : NDAGIJIMANA RASANA Bonte
# Student ID : 29506
# Group      : D
# Project    : CoffeeTrack
# Course     : INSY 8311 - Database Development with PL/SQL
# ============================================================
# Builds docs/phase6_report.pdf from the text below and the screenshots in ../screenshots.
# Edit the text (especially section 8, the feedback) and run:  python docs/build_phase6_report.py
import os
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.utils import ImageReader
from reportlab.platypus import (SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle,
                                Image, KeepTogether, PageBreak)

HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.path.join(HERE, '..', 'screenshots')
OUT = os.path.join(HERE, 'phase6_report.pdf')
PDB = 'WED_29506_RASANA_COFFEE_DB'

ss = getSampleStyleSheet()
BODY = ParagraphStyle('b', parent=ss['BodyText'], fontName='Helvetica', fontSize=10, leading=14, spaceAfter=5)
H1 = ParagraphStyle('h1', parent=ss['Heading1'], fontName='Helvetica-Bold', fontSize=15, spaceBefore=12, spaceAfter=6, textColor=colors.HexColor('#3b2314'))
H2 = ParagraphStyle('h2', parent=ss['Heading2'], fontName='Helvetica-Bold', fontSize=11.5, spaceBefore=8, spaceAfter=4, textColor=colors.HexColor('#5a3a22'))
CAP = ParagraphStyle('c', parent=BODY, fontSize=8.5, leading=11, textColor=colors.HexColor('#444444'), spaceAfter=10)
CELL = ParagraphStyle('cell', parent=BODY, fontSize=8.5, leading=11, spaceAfter=0)
CELLB = ParagraphStyle('cellb', parent=CELL, fontName='Helvetica-Bold')
BUL = ParagraphStyle('bul', parent=BODY, leftIndent=14, bulletIndent=4, spaceAfter=2)
TITLE = ParagraphStyle('t', parent=ss['Title'], fontName='Helvetica-Bold', fontSize=21, leading=25, textColor=colors.HexColor('#3b2314'), alignment=0)

fig_no = [0]
def P(t, s=BODY): return Paragraph(t, s)
def bullets(items): return [Paragraph(i, BUL, bulletText='•') for i in items]

def fig(fname, caption, max_w=165*mm, max_h=205*mm):
    path = os.path.join(SHOTS, fname)
    fig_no[0] += 1
    cap = P('<b>Figure %d.</b> %s <i>(PDB %s)</i>' % (fig_no[0], caption, PDB), CAP)
    if not os.path.exists(path):
        return [P('<font color="red">[missing screenshot: %s]</font>' % fname, BODY), cap]
    w, h = ImageReader(path).getSize()
    scale = min(max_w / w, max_h / h)
    img = Image(path, width=w*scale, height=h*scale)
    img.hAlign = 'LEFT'
    t = Table([[img]], style=[('BOX', (0,0), (-1,-1), 0.5, colors.HexColor('#999999')),
                              ('LEFTPADDING',(0,0),(-1,-1),2),('RIGHTPADDING',(0,0),(-1,-1),2),
                              ('TOPPADDING',(0,0),(-1,-1),2),('BOTTOMPADDING',(0,0),(-1,-1),2)])
    t.hAlign = 'LEFT'
    return [KeepTogether([t, Spacer(1, 3), cap])]

def table(rows, widths, header=True):
    data = [[P(str(c), CELLB if (header and i == 0) else CELL) for c in r] for i, r in enumerate(rows)]
    t = Table(data, colWidths=widths, repeatRows=1 if header else 0)
    st = [('GRID', (0,0), (-1,-1), 0.4, colors.HexColor('#999999')), ('VALIGN', (0,0), (-1,-1), 'TOP'),
          ('LEFTPADDING',(0,0),(-1,-1),4),('RIGHTPADDING',(0,0),(-1,-1),4),
          ('TOPPADDING',(0,0),(-1,-1),3),('BOTTOMPADDING',(0,0),(-1,-1),3)]
    if header: st.append(('BACKGROUND', (0,0), (-1,0), colors.HexColor('#efe4d8')))
    t.setStyle(TableStyle(st))
    return t

S = []
# ------------------------------------------------------------ title block
S += [P('Phase VI: Advanced Programming and Auditing', TITLE),
      P('CoffeeTrack: coffee cupping and quality traceability', H2),
      table([['Student', 'NDAGIJIMANA RASANA Bonte (ID 29506)'],
             ['Group', 'D'],
             ['Course', 'INSY 8311 - Database Development with PL/SQL (instructor: Eric Maniraguha)'],
             ['Database', 'Oracle 21c XE, pluggable database %s, schema RASANA_ADMIN' % PDB],
             ['Date', '11 December 2026'],
             ['Repository', 'github.com/Rasana01/Rasana_29506_coffeeTrack (folders plsql/triggers, tests/phase6, queries, trace, docs, screenshots)']],
            [32*mm, 138*mm], header=False),
      Spacer(1, 6),
      P('1. What I built', H1),
      P('The rule for this phase is simple: <b>employees cannot INSERT, UPDATE or DELETE on weekdays (Monday to Friday) or on public holidays of the upcoming month</b>. '
        'The holiday dates have to be kept in a HOLIDAYS table. Every time someone tries to change data, the attempt must be saved in an audit log with the user name, '
        'whether it was allowed or denied.'),
      table([['What', 'What it does'],
             ['HOLIDAYS table', 'Rwanda public holidays for 2026 and 2027 (35 rows, from officeholidays.com).'],
             ['AUDIT_LOG table', 'Saves who tried, when, on which table, which operation, ALLOWED or DENIED, the reason and a message. Nobody can update or delete rows in it (a trigger blocks that).'],
             ['fn_day_status, fn_holiday_name, vw_upcoming_holidays', 'The function that tells if a day is a WEEKDAY, a HOLIDAY or ALLOWED, the function that gives the holiday name, and a view of next month\'s holidays.'],
             ['pkg_security', 'enforce() checks the rule and raises a clear error. log_attempt() saves the audit row in an autonomous transaction.'],
             ['pkg_test_clock, APP_CONFIG', 'Lets the admin pretend that today is another date, so I can test weekends and holidays on a normal weekday.'],
             ['Simple triggers', 'trg_lot_rule, trg_assessment_score_rule, trg_quality_alert_rule (statement level, BEFORE INSERT OR UPDATE OR DELETE).'],
             ['Compound trigger', 'trg_cupping_assessment_rule on CUPPING_ASSESSMENT.'],
             ['Security', 'Four roles, five users, a profile, and a search procedure that is safe against SQL injection.']],
            [58*mm, 112*mm]),
      Spacer(1, 6),
      P('Results: <b>Test 01</b> (rule, audit log, day function) passed 48 out of 48. <b>Test 03</b> (SQL injection) passed 13 out of 13. '
        '<b>Test 02</b> (users and privileges) is a demonstration: every blocked action shows the Oracle error I expected. '
        'The table below shows where each required test can be seen.'),
      table([['Required test', 'What happened', 'Where to see it'],
             ['INSERT, UPDATE, DELETE denied on a weekday', 'Denied on all 4 protected tables, error ORA-20901', 'Figure 6'],
             ['INSERT allowed on a weekend', 'Allowed (UPDATE and DELETE too)', 'Figures 5 and 14'],
             ['INSERT denied on a holiday', 'Denied, error ORA-20902 with the holiday name', 'Figure 6'],
             ['Every attempt in the audit log with the user name', '185+ rows, users RASANA_ADMIN and CUPPER_USER', 'Figures 7, 8 and 14'],
             ['Clear denial message', '"DENIED: INSERT on LOT is not allowed on weekdays ..."', 'Figures 6 and 14'],
             ['TKPROF output of two transactions', 'One write transaction and one read transaction', 'Figures 9 to 11, folder trace/'],
             ['SQL injection attempt fails', '4 attacks work on the unsafe version and fail on the safe one', 'Figure 16'],
             ['User without privileges blocked', 'INTERN_USER, CUPPER_USER, AUDITOR_USER blocked', 'Figures 12 to 15']],
            [62*mm, 70*mm, 38*mm]),
      Spacer(1, 4)]
S += fig('ph6_01a_status_objects.png', 'All the Phase VI objects are VALID.', max_w=120*mm, max_h=150*mm)
S += fig('ph6_01b_status_triggers_roles.png', 'The triggers on the protected tables and the roles and users.', max_w=130*mm, max_h=150*mm)

# ------------------------------------------------------------ Q1
S += [PageBreak(), P('2. Questions', H1),
      P('Question 1: How does the function pick the holidays of "the upcoming month", and what happens at the end of a month or a year?', H2),
      P('The brief does not say exactly what "upcoming month" means, so I had to choose a meaning and then test it. My function <b>fn_day_status</b> takes a reference day '
        '(today, or the test date I set) and builds a window. The window starts on the first day of the current month, <font face="Courier">TRUNC(ref, \'MM\')</font>, '
        'and ends on the last day of the next month, <font face="Courier">LAST_DAY(ADD_MONTHS(ref, 1))</font>. A day is a holiday for the rule only if it is in the HOLIDAYS table '
        '<i>and</i> it is inside that window. For example, on 11 December 2026 the window is 1 December 2026 to 31 January 2027. '
        'I also made a view, <b>vw_upcoming_holidays</b>, which shows only the holidays of the next calendar month.'),
      P('<b>Month end and year end.</b> I did not need special code. ADD_MONTHS moves December to January of the <i>next year</i>, and LAST_DAY gives the correct last day for any month (28, 29, 30 or 31). '
        'Tests A-12 to A-16 check this. From 31 December 2026 the window still reaches 2 January 2027. From 15 January 2027 the window moves to February, so 1 February 2027 (Heroes Day) becomes a holiday. '
        'From 10 April 2027, Saturday 1 May 2027 becomes a holiday, but on 11 December it is just a normal Saturday (A-08). '
        'The only thing needed is the data: next year\'s holidays must already be in the table. That is why I loaded 2027 now. '
        'For weekdays I used <font face="Courier">TRUNC(d) - TRUNC(d, \'IW\') &lt;= 4</font> because it works whatever the language or NLS settings of the session are (TO_CHAR(d, \'D\') does not). '
        'The holiday is checked first, so Friday 25 December 2026 gives the holiday message and not the weekday one.'),
      P('<i>Note:</i> I understood "upcoming month" as the current month plus the next month. If the instructor means only the next month, only the start of the window changes.')]
S += fig('ph6_02_rule_day_function.png', 'Test 01 section A: the day function, including year end and the moving window (A-06 to A-16).', max_w=150*mm, max_h=190*mm)
S += fig('ph6_08c_audit_q5_q7.png', 'Query Q7: the holidays of the upcoming month (1 and 2 January 2027), and the simulated flag in Q6.', max_w=150*mm, max_h=100*mm)

# ------------------------------------------------------------ Q2
S += [P('Question 2: Why a compound trigger, and what problem do we get with only simple triggers?', H2),
      P('A simple statement-level trigger runs <i>before</i> the statement, so it can apply the rule, but it does not know how many rows the statement will change, or if the statement will even work. '
        'A row-level trigger sees every row, but it has two problems. First, if it writes to the audit log, it writes <b>one audit row for each row</b>, so a statement that changes 1,000 rows gives 1,000 audit rows. '
        'Second, if it reads the same table it is working on, Oracle gives <b>ORA-04091 (mutating table)</b>. We could share a counter between a row trigger and a statement trigger with a package variable, '
        'but then we must reset it by hand, and it can keep old values from the previous statement.'),
      P('For CUPPING_ASSESSMENT I used one compound trigger, <b>trg_cupping_assessment_rule</b>. It has four parts that share the same variables, and Oracle resets them for every statement. '
        'BEFORE STATEMENT applies the rule and logs DENIED. AFTER EACH ROW only counts the rows and keeps up to 20 ids (it never queries the table, so there is no mutating table error). '
        'AFTER STATEMENT writes <b>one</b> ALLOWED row with the real number of rows and the ids. '
        'Test D-02 shows exactly one allowed INSERT row with rows = 1, and D-05 shows an UPDATE row with the changed id in the message.'),
      P('<b>The difference is visible in my audit log.</b> The three simple triggers log before the statement, so their ALLOWED rows have no number of rows (the ROWS_AFFECTED column is empty in Figure 4). '
        'Also, because the Phase V procedure inserts the ten scores one by one, ASSESSMENT_SCORE has 70 allowed INSERT rows in Query Q3 instead of 7. '
        'This is exactly the noise a compound trigger avoids, so changing those three triggers to compound ones is the first thing I would improve. '
        'One limit of the compound trigger: if a statement fails after the BEFORE STATEMENT part, no ALLOWED row is written because the statement did not finish. The DENIED case is always logged.')]
S += fig('ph6_04_rule_weekend_audit.png', 'Test 01 sections D and E: one allowed INSERT row with rows = 1 from the compound trigger (D-02), allowed UPDATE and DELETE, and the audit log that cannot be changed.', max_w=150*mm, max_h=190*mm)

# ------------------------------------------------------------ Q3
S += [P('Question 3: How does a denied attempt still get saved in the audit log?', H2),
      P('When the rule denies a change, the trigger raises an error and Oracle undoes (rolls back) the statement. If I saved the audit row in the same transaction, it would disappear with the rollback. '
        'To avoid that, <b>pkg_security.log_attempt</b> uses <font face="Courier">PRAGMA AUTONOMOUS_TRANSACTION</font>. It works in its own separate transaction and commits by itself, '
        'so the audit row is already saved when the error is raised. Test B-LOG shows it: I did 12 denied attempts, each followed by a ROLLBACK, and the 12 rows are still in the audit log. '
        'The procedure also <b>fails closed</b>: if the audit row cannot be written, the change is refused with ORA-20903, so no change is ever made without a trace. '
        'The user name comes from <font face="Courier">SYS_CONTEXT(\'USERENV\', \'SESSION_USER\')</font>. The database sets it when the user logs in, so the user cannot fake it. '
        'The log is also protected: a trigger refuses UPDATE and DELETE on it (ORA-20950, tests E-03 and E-04), and the auditor has only read access.')]
S += fig('ph6_03_rule_weekday_holiday.png', 'Test 01 sections B and C: 12 weekday denials, the clear message, the holiday denial, and the 12 denied attempts still in the log (B-LOG).', max_w=150*mm, max_h=190*mm)
S += fig('ph6_08a_audit_q1_q2.png', 'Audit queries Q1 and Q2: the attempts with user name and time, and the count per user and result.', max_w=150*mm, max_h=190*mm)
S += fig('ph6_08b_audit_q3_q4.png', 'Audit queries Q3 and Q4: attempts per table, and the denied attempts with the message the user saw.', max_w=150*mm, max_h=190*mm)

# ------------------------------------------------------------ Q4
S += [P('Question 4: TKPROF - how are the two transactions different, and what would I change?', H2),
      P('I traced two transactions in the same session with SQL Trace (event 10046, level 12) and formatted the trace files with <font face="Courier">tkprof sys=no sort=prsela,exeela,fchela</font>. '
        '<b>Transaction 1 (write):</b> register one assessment with proc_register_assessment (this fires the compound trigger, the simple triggers and the audit writes) and then update it, on a simulated Saturday. '
        '<b>Transaction 2 (read):</b> analytics query 05, one big SELECT with window functions over all 1,339 lots. Both output files are in the trace/ folder.'),
      table([['', 'Transaction 1 (write)', 'Transaction 2 (read)'],
             ['My own statements: parse / execute / fetch', '8 / 8 / 0', '2 / 2 / 2'],
             ['Their CPU / elapsed time', '0.01 s / 0.03 s', '0.10 s / 0.11 s'],
             ['Buffers: query / current', '24 / 77', '95 / 1'],
             ['Rows', '6', '10'],
             ['Hidden (recursive) SQL from triggers, rule, audit: parse / execute / fetch', '48 / 273 / 250', '16 / 57 / 81'],
             ['Recursive CPU / elapsed time', '0.30 s / 0.35 s', '0.07 s / 0.09 s'],
             ['Waits', 'log file sync (commits)', 'nothing important'],
             ['Where the time goes', 'Executing and committing inside the triggers', 'One hard parse (0.09 s of 0.11 s)']],
            [70*mm, 50*mm, 50*mm]),
      Spacer(1, 6),
      P('<b>What I see.</b> The write transaction is <b>execute-heavy</b> and has no fetches. My own 8 calls cost only 0.03 s, but the hidden SQL that the triggers and the audit rule cause costs 0.35 s, about ten times more. '
        'The biggest statements are the audit INSERT (12 executions, 111 current buffers and one COMMIT each, so 12 commits), the test clock lookup (48 times get_date and 12 times is_simulated) and the holiday lookup (12 times). '
        'The read transaction is <b>parse-heavy</b>: one long query with many joins is parsed once (0.08 s CPU), executed once and fetched in two calls, using only 95 buffer gets for 10 rows. '
        'Its plan uses full table scans on small tables (REGION 379 rows, LOT and CUPPING_ASSESSMENT 1,339 rows each, FARM), which is fine for this size.'),
      P('<b>What I would change.</b>'),
      ] + bullets([
        'Write transaction: read the test clock and the holiday window <b>once per statement</b> (keep the value in a package variable or in the compound trigger) instead of about 60 lookups for one assessment.',
        'Write transaction: change the ASSESSMENT_SCORE trigger to a compound trigger, so ten inserts make <b>one</b> audit row and one commit instead of ten.',
        'Read transaction: the parse cost happens one time, and the next run reuses the cursor. I would keep the query text the same and use bind variables for any parameter. At 1,339 lots no new index is needed.',
        '<i>Limit of my test:</i> I traced each transaction only once, the timer shows only 0.01 s steps, and the first run has library cache misses (29 in the recursive part). To compare better I should run each trace twice and use the second one.'])
S += fig('ph6_09a_tkprof_txn1_totals.png', 'TKPROF, transaction 1: overall totals for my statements and for the hidden (recursive) statements.', max_w=140*mm, max_h=170*mm)
S += fig('ph6_09b_tkprof_txn1_audit_insert.png', 'TKPROF, transaction 1: the audit INSERT was executed 12 times and the score INSERT 10 times.', max_w=150*mm, max_h=190*mm)
S += fig('ph6_10_tkprof_txn2_read.png', 'TKPROF, transaction 2: the read query - Parse 1 (0.09 s), Execute 1, Fetch 2, 95 buffers, 10 rows.', max_w=165*mm, max_h=190*mm)

# ------------------------------------------------------------ Q5
S += [P('Question 5: Access control - who can do what, and how is it enforced?', H2),
      table([['User', 'Role', 'Can do', 'Cannot do'],
             ['CUPPER_USER', 'ROLE_CUPPER', 'Read lots, assessments and scores; EXECUTE proc_register_assessment, proc_correct_score, fn_total_points, fn_get_grade_id, proc_search_lots', 'Insert, update or delete directly; read the audit log; touch the holidays; set the test clock'],
             ['MANAGER_USER', 'ROLE_QUALITY_MGR', 'Read lots, assessments, alerts; EXECUTE proc_review_alert and pkg_coffee_quality', 'Register assessments; change data directly'],
             ['WAREHOUSE_USER', 'ROLE_WAREHOUSE', 'Read lots; EXECUTE proc_ship_bags, fn_lot_weight_kg', 'Anything on assessments, alerts or the audit log'],
             ['AUDITOR_USER', 'ROLE_AUDITOR', 'Read AUDIT_LOG, HOLIDAYS, vw_upcoming_holidays; EXECUTE fn_day_status', 'Insert, update or delete anything; run business procedures'],
             ['INTERN_USER', 'none (CREATE SESSION only)', 'Log in', 'See any table or procedure'],
             ['RASANA_ADMIN', 'DBA (owner)', 'Everything, including the test clock', 'The date rule still applies to the admin too']],
            [27*mm, 30*mm, 62*mm, 51*mm]),
      Spacer(1, 6),
      P('<b>How it is enforced.</b> (1) <i>Least privilege with roles</i>: I give privileges to roles, users only get roles, and nobody except the owner has direct INSERT, UPDATE or DELETE on the tables. '
        '(2) <i>Procedures run with the owner\'s rights</i>, so a cupper only needs EXECUTE, and the trigger still sees the real user as SESSION_USER and logs that name. '
        '(3) <i>The rule is inside the database</i>, in triggers, so it applies to every tool and every user, not only to an application. '
        '(4) <i>The test clock</i> has no EXECUTE for anybody except the owner, and it expires, so a user cannot fake the date. '
        '(5) <i>The audit log</i> cannot be changed (trigger) and the auditor can only read it. '
        '(6) A profile limits the users: 5 wrong passwords lock the account for one hour, passwords expire after 90 days, 3 sessions per user, 30 minutes idle time.'),
      P('<b>Limits.</b> The lab users share one simple password that is typed at a hidden prompt when the script runs, so it is not written in any file. In a real system each user would have a strong password or external login. '
        'Also RASANA_ADMIN has the DBA role, so it could disable a trigger. In a real system the triggers would belong to a separate account, and unified auditing would record any change to them.')]
S += fig('ph6_05a_users_intern.png', 'Test 02 section 1: INTERN_USER has no privileges (ORA-00942, PLS-00201).', max_w=150*mm, max_h=190*mm)
S += fig('ph6_05b_users_cupper.png', 'Test 02 section 2: CUPPER_USER can read lots (1,340 with the temporary test lot) but cannot insert (ORA-01031), read the audit log, change holidays or set the clock.', max_w=140*mm, max_h=170*mm)
S += fig('ph6_06a_users_weekday_weekend_auditor.png', 'Test 02 sections 3 to 5: CUPPER_USER denied on a Monday (ORA-20901) and allowed on a Saturday; the auditor\'s summary shows the user name with the ALLOWED and DENIED attempts.', max_w=150*mm, max_h=190*mm)
S += fig('ph6_06b_users_auditor_blocked.png', 'Test 02 section 5: AUDITOR_USER cannot insert into or delete from the audit log (ORA-01031) and cannot run the business procedure.', max_w=150*mm, max_h=170*mm)

# ------------------------------------------------------------ Q6
S += [P('Question 6: SQL injection - where could it happen, how did I test it, how did I stop it?', H2),
      P('<b>Where.</b> SQL injection can happen when text typed by a user is glued into a SQL statement. In my project the only places where this could happen are searches and sort options. '
        'The Phase V and Phase VI production code has <b>no EXECUTE IMMEDIATE and no glued SQL</b> (test F-01 counts 0), and all inputs are typed parameters (numbers, dates, lists of numbers) used as bind variables. '
        'To show the danger and the fix, I wrote a search by lot number in two versions.'),
      P('<b>How I tested it</b> (Test 03). The unsafe procedure is created only for the test, it is never granted to anybody, and it is dropped at the end. It glues the text into the query. I ran four attacks on both versions:'),
      ] + bullets([
        '<font face="Courier">x\' OR \'1\'=\'1</font> (always true): the unsafe version returns <b>all 1,339 lots</b> (B-01); the safe version returns 0 (B-02).',
        '<font face="Courier">x\' UNION SELECT user_id, username FROM all_users --</font>: the unsafe version <b>shows database user names</b> (C-01); the safe version returns 0 (C-02).',
        '<font face="Courier">x\'; DROP TABLE lot; --</font> (a second statement): Oracle refuses it with a syntax error and the LOT table keeps all its rows (D-01 to D-03).',
        'Injection through the sort column, which cannot be a bind variable: <font face="Courier">lot_id; DROP TABLE lot</font> and a sub-query are both rejected with ORA-20910 (E-01, E-02), and a valid column works (E-03).']) + [
      P('<b>How I stopped it</b> (procedure proc_search_lots): the search text is a <b>bind variable</b> (<font face="Courier">USING p_text</font>), so it is always only data. The sort column is chosen from a <b>whitelist</b> '
        '(a CASE with fixed values) and then checked with <b>DBMS_ASSERT.SIMPLE_SQL_NAME</b>. No user text goes inside the statement. '
        'Also, because of least privilege, the users cannot drop or change tables anyway.')]
S += fig('ph6_07_sql_injection.png', 'Test 03: 13 of 13 passed - the attacks work on the unsafe version and fail on the safe one.', max_w=150*mm, max_h=190*mm)

# ------------------------------------------------------------ Q7
S += [P('Question 7: How did I test weekend and holiday behaviour on a normal weekday?', H2),
      P('The rule does not read the date directly. It asks <b>pkg_test_clock.get_date</b>, which gives SYSDATE unless the admin has set a test date. '
        'I store the test date in the APP_CONFIG table, so all sessions see it, including other users like CUPPER_USER (a setting inside one session would not be seen by them). '
        'I made it safe: (1) only the owner can set it; (2) it <b>expires</b> after 30 to 60 minutes; (3) every audit row saves the effective date and <b>simulated = Y</b>, so a test is never mixed up with a real day (Query Q6); '
        '(4) my tests clear it at the end (test Z-01).'),
      table([['Test date', 'Why I chose it', 'Expected', 'Result'],
             ['Fri 11 Dec 2026', 'a weekday', 'DENIED (ORA-20901)', 'pass (B-LOTI to B-QUAD)'],
             ['Mon 14 Dec 2026', 'a weekday, tried by CUPPER_USER', 'DENIED', 'pass (Test 02 section 3)'],
             ['Sat 12 Dec 2026', 'weekend, not a holiday', 'ALLOWED', 'pass (D-01 to D-07)'],
             ['Sat 2 Jan 2027', 'a Saturday <i>and</i> a holiday, so only the holiday rule can deny it', 'DENIED (ORA-20902)', 'pass (C-01 to C-03)'],
             ['Fri 25 Dec 2026', 'Christmas, a weekday and a holiday', 'DENIED, holiday message', 'pass (C-04)'],
             ['31 Dec 2026, 15 Jan 2027, 10 Apr 2027', 'year end and the moving window', 'window follows the month', 'pass (A-12 to A-16)']],
            [38*mm, 62*mm, 38*mm, 32*mm]),
      Spacer(1, 6),
      P('The simulation changes only the date. The same function, package and triggers run as on a real day. All data changes made by my tests are rolled back or removed, and only the audit rows stay.')]

# ------------------------------------------------------------ Q8
S += [P('Question 8: Feedback - what worked, what was hard, what would I improve?', H2),
      P('<b>What worked.</b> Putting the whole rule in one function and one package was a good idea, because the triggers became very short (they only call enforce) and if the rule changes I change it in one place. '
        'The test clock was the best part for me: without it I could not have tested weekends and holidays, because I was working on a Friday. '
        'Writing the tests with PASS or FAIL, the expected value and the actual value made it easy to see what was wrong. '
        'The autonomous transaction also made the hardest requirement easy to prove: a denied attempt is still in the log.'),
      P('<b>What was hard, and what went wrong on the way.</b> I had several drawbacks, and most of them were in the tests, not in the main code:'),
      ] + bullets([
        'When I started, I copied the commands with the <font face="Courier">SQL&gt;</font> prompt inside, and SQL*Plus answered with SP2-0734 (unknown command). I had to type only the command.',
        'The install check said "PROBLEM" even if all objects were valid, because I counted 12 objects, but a package and its body count as two, so there are 13. I fixed the number.',
        'My first run of Test 01 stopped with an error because the lot id was empty. I found that every lot in the database already had an assessment, so I had to create a temporary lot in the test.',
        'My second run failed with ORA-00933, because I used INSERT ... SELECT together with RETURNING, which Oracle does not allow. I changed it to INSERT ... VALUES.',
        'In the SQL injection test, I expected ORA-00911 for the stacked statement, but Oracle gave ORA-00933. The attack was still refused, so I changed the test to check only that it was refused.',
        'The output of the tests was long and wrapped in SQL*Plus, so the screenshots did not fit one frame. I had to take them in parts, and I changed some column formats to make them readable.',
        'The "upcoming month" was not clear in the brief. I had to decide the meaning myself and test it at month end and year end. I want to confirm it with the instructor.',
        'TKPROF was new for me. At first I looked only at my own statements, then I understood that most of the time was in the hidden recursive SQL from the triggers.'
      ]) + [
      P('<b>What I would improve.</b> I would use compound triggers on all four protected tables so every statement writes one audit row. I would read the test clock and the holiday window once per statement to reduce the 60 lookups per assessment. '
        'I would add a way for a holiday manager to maintain the holidays and a check that next year\'s dates are loaded before December. The Islamic holidays (Eid) must be checked every year because the date depends on the moon. '
        'I would also replace the lab passwords with a safer method, and use unified auditing so that disabling a trigger is recorded too. '
        'Finally, Phase IV and Phase V scripts now need the test date to run on weekdays, and I should have planned that earlier.')]

def footer(c, d):
    c.saveState(); c.setFont('Helvetica', 8); c.setFillColor(colors.HexColor('#666666'))
    c.drawString(18*mm, 10*mm, 'Phase VI - NDAGIJIMANA RASANA Bonte (29506) - Group D - CoffeeTrack - INSY 8311')
    c.drawRightString(A4[0]-18*mm, 10*mm, 'Page %d' % d.page); c.restoreState()

doc = SimpleDocTemplate(OUT, pagesize=A4, leftMargin=18*mm, rightMargin=18*mm, topMargin=16*mm, bottomMargin=18*mm,
                        title='Phase VI - Advanced Programming and Auditing', author='NDAGIJIMANA RASANA Bonte (29506)')
doc.build(S, onFirstPage=footer, onLaterPages=footer)
print('wrote', OUT, 'figures:', fig_no[0])
