-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 21 - Phase VI Task 1: AUDIT_LOG and APP_CONFIG tables
-- AUDIT_LOG records every attempt to change a protected table: who, when, which table,
-- which operation and the result (ALLOWED or DENIED). It is APPEND-ONLY: a trigger
-- refuses UPDATE and DELETE on it, so a denied attempt cannot be erased afterwards.
-- APP_CONFIG holds the optional TEST_DATE that lets us test weekend and holiday
-- behaviour on a normal weekday. It expires automatically (see pkg_test_clock).
-- RE-RUNNABLE: drops and recreates both tables (the audit history is lost).

SET SERVEROUTPUT ON
SHOW USER
SHOW CON_NAME

BEGIN
  FOR t IN (SELECT column_value AS tname FROM TABLE(sys.odcivarchar2list('AUDIT_LOG','APP_CONFIG'))) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'DROP TABLE ' || t.tname || ' CASCADE CONSTRAINTS PURGE';
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE != -942 THEN RAISE; END IF;
    END;
  END LOOP;
END;
/

CREATE TABLE app_config (
  config_key  VARCHAR2(30) CONSTRAINT pk_app_config PRIMARY KEY,
  config_date DATE CONSTRAINT nn_config_date NOT NULL,
  expires_at  TIMESTAMP CONSTRAINT nn_config_expires NOT NULL,
  set_by      VARCHAR2(128),
  set_at      TIMESTAMP DEFAULT SYSTIMESTAMP
) TABLESPACE coffee_data;

CREATE TABLE audit_log (
  audit_id       NUMBER(12) GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_audit_log PRIMARY KEY,
  logged_at      TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_logged_at NOT NULL,
  db_user        VARCHAR2(128) CONSTRAINT nn_audit_db_user NOT NULL,
  os_user        VARCHAR2(128),
  host           VARCHAR2(128),
  table_name     VARCHAR2(30) CONSTRAINT nn_audit_table NOT NULL,
  operation      VARCHAR2(10) CONSTRAINT nn_audit_operation NOT NULL,
  result         VARCHAR2(7) CONSTRAINT nn_audit_result NOT NULL,
  reason         VARCHAR2(200),
  effective_date DATE CONSTRAINT nn_audit_effective_date NOT NULL,
  simulated      CHAR(1) DEFAULT 'N' CONSTRAINT nn_audit_simulated NOT NULL,
  rows_affected  NUMBER(10),
  message        VARCHAR2(500),
  CONSTRAINT ck_audit_operation CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_audit_result CHECK (result IN ('ALLOWED','DENIED')),
  CONSTRAINT ck_audit_simulated CHECK (simulated IN ('Y','N'))
) TABLESPACE coffee_data;

CREATE INDEX idx_audit_log_logged_at ON audit_log (logged_at) TABLESPACE coffee_idx;
CREATE INDEX idx_audit_log_db_user ON audit_log (db_user) TABLESPACE coffee_idx;

CREATE OR REPLACE TRIGGER trg_audit_log_append_only
  BEFORE UPDATE OR DELETE ON audit_log
BEGIN
  RAISE_APPLICATION_ERROR(-20950, 'The audit log is append-only: rows cannot be changed or deleted.');
END;
/
SHOW ERRORS TRIGGER trg_audit_log_append_only
