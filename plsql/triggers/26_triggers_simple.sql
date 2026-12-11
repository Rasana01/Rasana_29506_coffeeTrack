-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 26 - Phase VI Task 3: SIMPLE triggers (statement level)
-- One BEFORE INSERT OR UPDATE OR DELETE trigger per protected table. It fires once per
-- statement, BEFORE any row is touched, so a denied statement never changes data.
-- Protected: LOT, ASSESSMENT_SCORE, QUALITY_ALERT. CUPPING_ASSESSMENT is protected by the
-- COMPOUND trigger in script 27. Reference/lookup tables are not protected (documented).
-- Note: a simple statement trigger can log "ALLOWED" only BEFORE the statement; it cannot
-- know how many rows changed or whether the statement later failed. The compound trigger
-- solves this (see script 27 and report question 2).

CREATE OR REPLACE TRIGGER trg_lot_rule
  BEFORE INSERT OR UPDATE OR DELETE ON lot
DECLARE
  v_op VARCHAR2(10) := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
BEGIN
  pkg_security.enforce('LOT', v_op);
END trg_lot_rule;
/
SHOW ERRORS TRIGGER trg_lot_rule

CREATE OR REPLACE TRIGGER trg_assessment_score_rule
  BEFORE INSERT OR UPDATE OR DELETE ON assessment_score
DECLARE
  v_op VARCHAR2(10) := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
BEGIN
  pkg_security.enforce('ASSESSMENT_SCORE', v_op);
END trg_assessment_score_rule;
/
SHOW ERRORS TRIGGER trg_assessment_score_rule

CREATE OR REPLACE TRIGGER trg_quality_alert_rule
  BEFORE INSERT OR UPDATE OR DELETE ON quality_alert
DECLARE
  v_op VARCHAR2(10) := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
BEGIN
  pkg_security.enforce('QUALITY_ALERT', v_op);
END trg_quality_alert_rule;
/
SHOW ERRORS TRIGGER trg_quality_alert_rule
