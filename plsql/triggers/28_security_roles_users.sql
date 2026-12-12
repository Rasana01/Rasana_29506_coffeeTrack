-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 28 - Phase VI Task 6: access control (least privilege)
-- Run as RASANA_ADMIN in wed_29506_rasana_coffee_db.
-- The password for the lab users is typed at the prompt (hidden) and is never stored in this file.
-- In production use a
-- password vault or external authentication and never store passwords in scripts.
-- Roles carry the privileges; users only get roles. Nobody but RASANA_ADMIN gets direct
-- table privileges, and the business writes happen through the Phase V procedures, which
-- run with the owner's rights (definer's rights), so users need only EXECUTE.
-- The weekday/holiday trigger rule applies to every user, including these.
-- RE-RUNNABLE.

SET SERVEROUTPUT ON
SET DEFINE ON
SET VERIFY OFF
ACCEPT lab_pw CHAR PROMPT 'Choose a password for the lab users (not stored anywhere): ' HIDE
SHOW USER
SHOW CON_NAME

-- Profile: limits for the application users
BEGIN
  EXECUTE IMMEDIATE q'[CREATE PROFILE coffee_app_profile LIMIT
    FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LOCK_TIME 1/24 PASSWORD_LIFE_TIME 90 SESSIONS_PER_USER 3 IDLE_TIME 30]';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -2379 THEN RAISE; END IF;
END;
/

-- Roles
DECLARE
  PROCEDURE mk_role(p IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE 'CREATE ROLE ' || p;
  EXCEPTION WHEN OTHERS THEN IF SQLCODE != -1921 THEN RAISE; END IF;
  END;
BEGIN
  mk_role('ROLE_CUPPER');
  mk_role('ROLE_QUALITY_MGR');
  mk_role('ROLE_WAREHOUSE');
  mk_role('ROLE_AUDITOR');
END;
/

-- Grants to roles (object names are fixed constants, no user input)
DECLARE
  PROCEDURE g(p_sql IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('SKIPPED: ' || p_sql || ' -> ' || SQLERRM);
  END;
BEGIN
  -- Cupper: reads coffee data, registers and corrects assessments
  g('GRANT SELECT ON lot TO role_cupper');
  g('GRANT SELECT ON cupping_assessment TO role_cupper');
  g('GRANT SELECT ON assessment_score TO role_cupper');
  g('GRANT EXECUTE ON proc_register_assessment TO role_cupper');
  g('GRANT EXECUTE ON proc_correct_score TO role_cupper');
  g('GRANT EXECUTE ON fn_total_points TO role_cupper');
  g('GRANT EXECUTE ON fn_get_grade_id TO role_cupper');
  -- Quality manager: reads and reviews alerts
  g('GRANT SELECT ON lot TO role_quality_mgr');
  g('GRANT SELECT ON cupping_assessment TO role_quality_mgr');
  g('GRANT SELECT ON quality_alert TO role_quality_mgr');
  g('GRANT EXECUTE ON proc_review_alert TO role_quality_mgr');
  g('GRANT EXECUTE ON pkg_coffee_quality TO role_quality_mgr');
  -- Warehouse: ships bags
  g('GRANT SELECT ON lot TO role_warehouse');
  g('GRANT EXECUTE ON proc_ship_bags TO role_warehouse');
  g('GRANT EXECUTE ON fn_lot_weight_kg TO role_warehouse');
  -- Auditor: read-only on the audit trail and holidays
  g('GRANT SELECT ON audit_log TO role_auditor');
  g('GRANT SELECT ON holidays TO role_auditor');
  g('GRANT SELECT ON vw_upcoming_holidays TO role_auditor');
  g('GRANT EXECUTE ON fn_day_status TO role_auditor');
END;
/

-- Users
DECLARE
  PROCEDURE mk_user(p_user IN VARCHAR2, p_pwd IN VARCHAR2, p_role IN VARCHAR2) IS
    v_n PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_n FROM dba_users WHERE username = p_user;
    IF v_n = 0 THEN
      EXECUTE IMMEDIATE 'CREATE USER ' || p_user || ' IDENTIFIED BY "' || p_pwd
        || '" DEFAULT TABLESPACE coffee_data TEMPORARY TABLESPACE coffee_temp PROFILE coffee_app_profile';
    END IF;
    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO ' || p_user;
    IF p_role IS NOT NULL THEN
      EXECUTE IMMEDIATE 'GRANT ' || p_role || ' TO ' || p_user;
    END IF;
  END;
BEGIN
  mk_user('CUPPER_USER',    '&lab_pw', 'ROLE_CUPPER');
  mk_user('MANAGER_USER',   '&lab_pw', 'ROLE_QUALITY_MGR');
  mk_user('WAREHOUSE_USER', '&lab_pw', 'ROLE_WAREHOUSE');
  mk_user('AUDITOR_USER',   '&lab_pw', 'ROLE_AUDITOR');
  mk_user('INTERN_USER',    '&lab_pw', NULL);      -- can log in, nothing else
END;
/

COL username FORMAT A16
COL granted_role FORMAT A18
SELECT grantee AS username, granted_role FROM dba_role_privs
WHERE grantee IN ('CUPPER_USER','MANAGER_USER','WAREHOUSE_USER','AUDITOR_USER','INTERN_USER')
ORDER BY 1;
