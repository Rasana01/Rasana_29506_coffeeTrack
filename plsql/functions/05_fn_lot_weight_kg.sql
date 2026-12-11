-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 05 - Phase V: FUNCTION fn_lot_weight_kg  (CALCULATION for traceability)
-- Total weight of a lot in kg = number of bags x bag weight.
-- Returns NULL when the bag weight was never recorded (4 lots in the data), because
-- an unknown weight is not the same as a weight of 0.
-- Called from: reports, the lot traceability queries and tests.
-- Errors: -20001 lot not found (also when the id is NULL).

CREATE OR REPLACE FUNCTION fn_lot_weight_kg (
  p_lot_id IN lot.lot_id%TYPE
) RETURN NUMBER
IS
  v_weight NUMBER;
BEGIN
  SELECT l.number_of_bags * l.bag_weight_kg
  INTO   v_weight
  FROM   lot l
  WHERE  l.lot_id = p_lot_id;

  RETURN v_weight;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Lot ' || NVL(TO_CHAR(p_lot_id), 'NULL') || ' does not exist.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_lot_weight_kg failed: ' || SQLERRM);
END fn_lot_weight_kg;
/
SHOW ERRORS FUNCTION fn_lot_weight_kg
