# ============================================================
# Name       : NDAGIJIMANA RASANA Bonte
# Student ID : 29506
# Group      : D
# Project    : CoffeeTrack
# Course     : INSY 8311 - Database Development with PL/SQL
# ============================================================
# CoffeeTrack innovation: a Streamlit app connected to the Oracle PDB wed_29506_rasana_coffee_db.
# Run:  streamlit run innovation/app.py        (see innovation/README.md)
# The app contains NO business rules. It reads through small views and writes only by calling the
# Phase V procedures, so the Phase VI trigger still denies changes on weekdays and public holidays.
# The user logs in with their own database account; no password is stored in the code or in files.
import os
import datetime
import oracledb
import pandas as pd
import streamlit as st

DSN = os.environ.get("COFFEE_DSN", "localhost:1521/wed_29506_rasana_coffee_db")
OWNER = "rasana_admin"   # schema that owns the views and procedures

st.set_page_config(page_title="CoffeeTrack", page_icon="C", layout="wide")


# ---------------------------------------------------------------- database helpers
def conn():
    return st.session_state.get("conn")


def query(sql, params=None):
    """Run a SELECT with bind variables and return a DataFrame."""
    with conn().cursor() as cur:
        cur.execute(sql, params or {})
        cols = [c[0].lower() for c in cur.description]
        return pd.DataFrame(cur.fetchall(), columns=cols)


def oracle_message(err):
    """First line of an Oracle error, e.g. 'ORA-20901: DENIED: INSERT on ...'"""
    text = str(err.args[0].message) if err.args and hasattr(err.args[0], "message") else str(err)
    return text.strip().splitlines()[0]


def login_box():
    st.sidebar.header("Database login")
    st.sidebar.caption("PDB: " + DSN.split("/")[-1].upper())
    with st.sidebar.form("login"):
        user = st.text_input("Database user", placeholder="cupper_user")
        pwd = st.text_input("Password", type="password")
        ok = st.form_submit_button("Connect")
    if ok and not user.strip():
        st.sidebar.error("Type your database user name (the grey text is only an example).")
    elif ok:
        try:
            hostport, service = DSN.split("/", 1)
            host, _, port = hostport.partition(":")
            c = oracledb.connect(user=user.strip().upper(), password=pwd, host=host.strip(),
                                 port=int(port or 1521), service_name=service.strip())
            st.session_state["conn"] = c
            st.session_state["user"] = user.strip().upper()
            with c.cursor() as cur:
                cur.execute("SELECT role FROM session_roles")
                st.session_state["roles"] = {r[0] for r in cur.fetchall()}
            st.rerun()
        except oracledb.DatabaseError as e:
            st.sidebar.error(oracle_message(e))
    if conn():
        st.sidebar.success("Connected as " + st.session_state["user"])
        if st.sidebar.button("Disconnect"):
            conn().close()
            for k in ("conn", "user", "roles"):
                st.session_state.pop(k, None)
            st.rerun()


def day_banner():
    try:
        d = query("SELECT today_date, status, simulated FROM %s.vw_app_day_status" % OWNER).iloc[0]
    except oracledb.DatabaseError:
        return
    text = "Database date: %s | rule status: %s%s" % (
        d["today_date"].strftime("%A %d %B %Y"), d["status"],
        " (simulated test date)" if d["simulated"] == "Y" else "")
    if d["status"] == "ALLOWED":
        st.success(text + " - changes are allowed today.")
    else:
        st.warning(text + " - the database will DENY changes today.")


def call_procedure(action):
    """Run a function that calls a PL/SQL procedure. Commit on success, roll back on any error."""
    try:
        result = action()
        conn().commit()
        return True, result
    except oracledb.DatabaseError as e:
        conn().rollback()
        return False, oracle_message(e)


# ---------------------------------------------------------------- pages
def page_dashboard():
    st.subheader("Quality dashboard")
    base = query("SELECT * FROM %s.vw_app_lot_scores" % OWNER)
    if base.empty:
        st.info("No assessments to show.")
        return
    c1, c2 = st.columns(2)
    countries = c1.multiselect("Country", sorted(base["country_name"].unique()))
    methods = c2.multiselect("Processing method", sorted(base["method_name"].dropna().unique()))
    df = base
    if countries:
        df = df[df["country_name"].isin(countries)]
    if methods:
        df = df[df["method_name"].isin(methods)]
    k1, k2, k3, k4 = st.columns(4)
    k1.metric("Assessed lots", len(df))
    k2.metric("Average cup points", round(float(df["total_cup_points"].mean()), 2) if len(df) else 0)
    k3.metric("Lowest score", float(df["total_cup_points"].min()) if len(df) else 0)
    if "ROLE_QUALITY_MGR" in st.session_state["roles"]:
        n = query("SELECT COUNT(*) AS n FROM %s.vw_app_open_alerts" % OWNER).iloc[0]["n"]
        k4.metric("Open or reviewed alerts", int(n))
    left, right = st.columns(2)
    left.markdown("**Average cup points by country (top 15)**")
    by_country = (df.groupby("country_name")["total_cup_points"].mean().round(2)
                  .sort_values(ascending=False).head(15))
    left.bar_chart(by_country)
    right.markdown("**Average cup points by harvest year**")
    by_year = df.dropna(subset=["harvest_year"]).groupby("harvest_year")["total_cup_points"].mean().round(2)
    right.line_chart(by_year)
    st.markdown("**The 15 lowest-scoring lots**")
    st.dataframe(df.sort_values("total_cup_points").head(15)[
        ["lot_id", "lot_number", "country_name", "region_name", "method_name", "total_cup_points", "grade_name"]],
        use_container_width=True, hide_index=True)


def page_correct_score():
    st.subheader("Correct a score (calls proc_correct_score)")
    text = st.text_input("Find a lot number (part of it)", value="")
    lots = query("SELECT assessment_id, lot_id, lot_number, country_name, total_cup_points, grade_name "
                 "FROM %s.vw_app_lot_scores WHERE UPPER(lot_number) LIKE :t "
                 "ORDER BY lot_id FETCH FIRST 30 ROWS ONLY" % OWNER, {"t": "%" + text.upper() + "%"})
    if lots.empty:
        st.info("No lot found.")
        return
    st.dataframe(lots, use_container_width=True, hide_index=True)
    aid = st.selectbox("Assessment id", lots["assessment_id"].tolist())
    scores = query("SELECT attribute_id, attribute_name, score_value FROM %s.vw_app_score_detail "
                   "WHERE assessment_id = :a ORDER BY attribute_id" % OWNER, {"a": int(aid)})
    st.dataframe(scores, use_container_width=True, hide_index=True)
    with st.form("correct"):
        attr = st.selectbox("Attribute", scores["attribute_id"].tolist(),
                            format_func=lambda i: scores.set_index("attribute_id").loc[i, "attribute_name"])
        new_score = st.number_input("New score", min_value=0.0, max_value=10.0, value=8.0, step=0.25)
        go = st.form_submit_button("Save correction")
    if go:
        def action():
            with conn().cursor() as cur:
                old = cur.var(float)
                tot = cur.var(float)
                grade = cur.var(str)
                cur.callproc("%s.proc_correct_score" % OWNER, [int(aid), int(attr), float(new_score), old, tot, grade])
                return old.getvalue(), tot.getvalue(), grade.getvalue()
        ok, res = call_procedure(action)
        if ok:
            st.success("Saved. Old score %s, new total %s, grade %s." % res)
        else:
            st.error(res)


def page_register():
    st.subheader("Register an assessment (calls proc_register_assessment)")
    lots = query("SELECT lot_id, lot_number, country_name FROM %s.vw_app_unassessed_lots "
                 "ORDER BY lot_id FETCH FIRST 100 ROWS ONLY" % OWNER)
    if lots.empty:
        st.info("Every lot already has an assessment, so there is nothing to register. "
                "(The procedure refuses a second assessment for the same lot.)")
        return
    attrs = query("SELECT attribute_id, attribute_name FROM %s.vw_app_attributes ORDER BY attribute_id" % OWNER)
    bodies = query("SELECT cert_body_id, body_name FROM %s.vw_app_cert_body ORDER BY cert_body_id" % OWNER)
    with st.form("register"):
        lot = st.selectbox("Lot", lots["lot_id"].tolist(),
                           format_func=lambda i: "%s - %s" % (i, lots.set_index("lot_id").loc[i, "lot_number"]))
        body = st.selectbox("Certification body", bodies["cert_body_id"].tolist(),
                            format_func=lambda i: bodies.set_index("cert_body_id").loc[i, "body_name"])
        day = st.date_input("Grading date", value=datetime.date.today())
        vals = [st.number_input(n, min_value=0.0, max_value=10.0, value=7.5, step=0.25, key="a%d" % i)
                for i, n in zip(attrs["attribute_id"], attrs["attribute_name"])]
        go = st.form_submit_button("Register")
    if go:
        def action():
            with conn().cursor() as cur:
                aid, tot, grade, alert = cur.var(int), cur.var(float), cur.var(str), cur.var(str)
                names = ", ".join(":s%d" % i for i in range(len(vals)))
                sql = ("BEGIN %s.proc_register_assessment(:lot, :cb, :dt, NULL, SYS.ODCINUMBERLIST(%s), "
                       ":aid, :tot, :gr, :al); END;" % (OWNER, names))
                binds = {"lot": int(lot), "cb": int(body), "dt": datetime.datetime.combine(day, datetime.time()),
                         "aid": aid, "tot": tot, "gr": grade, "al": alert}
                binds.update({"s%d" % i: float(v) for i, v in enumerate(vals)})
                cur.execute(sql, binds)
                return aid.getvalue(), tot.getvalue(), grade.getvalue(), alert.getvalue()
        ok, res = call_procedure(action)
        if ok:
            st.success("Registered assessment %s: total %s, grade %s, alert raised: %s." % res)
        else:
            st.error(res)


def page_alerts():
    st.subheader("Review quality alerts (calls proc_review_alert)")
    alerts = query("SELECT alert_id, lot_number, country_name, total_cup_points, alert_date, status, review_note "
                   "FROM %s.vw_app_open_alerts ORDER BY alert_date DESC, alert_id FETCH FIRST 50 ROWS ONLY" % OWNER)
    if alerts.empty:
        st.info("No open alerts.")
        return
    st.dataframe(alerts, use_container_width=True, hide_index=True)
    with st.form("review"):
        alert_id = st.selectbox("Alert id", alerts["alert_id"].tolist())
        status = st.selectbox("New status", ["Reviewed", "Closed"])
        note = st.text_area("Note (needed to close an alert)")
        go = st.form_submit_button("Save review")
    if go:
        def action():
            with conn().cursor() as cur:
                note_var = cur.var(str)
                note_var.setvalue(0, note or None)
                cur.callproc("%s.proc_review_alert" % OWNER, [int(alert_id), status, note_var])
                return note_var.getvalue()
        ok, res = call_procedure(action)
        if ok:
            st.success("Alert %s is now %s." % (alert_id, status))
        else:
            st.error(res)


def page_audit():
    st.subheader("Security monitoring: the audit log")
    only = st.radio("Show", ["All", "DENIED", "ALLOWED"], horizontal=True)
    df = query("SELECT audit_id, TO_CHAR(logged_at, 'YYYY-MM-DD HH24:MI:SS') AS logged_at, db_user, table_name, "
               "operation, result, reason, effective_date, simulated, rows_affected, message "
               "FROM %s.audit_log WHERE (:r = 'All' OR result = :r) "
               "ORDER BY audit_id DESC FETCH FIRST 200 ROWS ONLY" % OWNER, {"r": only})
    c1, c2 = st.columns(2)
    c1.markdown("**Attempts per user and result (last 200)**")
    c1.bar_chart(df.groupby(["db_user", "result"]).size().unstack(fill_value=0))
    c2.markdown("**Attempts per table and result (last 200)**")
    c2.bar_chart(df.groupby(["table_name", "result"]).size().unstack(fill_value=0))
    st.dataframe(df, use_container_width=True, hide_index=True)


# ---------------------------------------------------------------- main
st.title("CoffeeTrack - coffee quality traceability")
login_box()
if not conn():
    st.info("Log in with your database user in the sidebar. The app has no password of its own: "
            "what you can see and do depends on your database roles.")
    st.stop()

day_banner()
roles = st.session_state["roles"]
pages = {}
if roles & {"ROLE_CUPPER", "ROLE_QUALITY_MGR"}:
    pages["Dashboard"] = page_dashboard
if "ROLE_CUPPER" in roles:
    pages["Correct a score"] = page_correct_score
    pages["Register an assessment"] = page_register
if "ROLE_QUALITY_MGR" in roles:
    pages["Review alerts"] = page_alerts
if "ROLE_AUDITOR" in roles:
    pages["Audit log"] = page_audit
if not pages:
    st.error("This database user has no role for this application. Nothing can be shown.")
    st.stop()
choice = st.sidebar.radio("Page", list(pages))
pages[choice]()
