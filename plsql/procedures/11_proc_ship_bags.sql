-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 11 - Phase V: PROCEDURE proc_ship_bags
-- Business task: bags of a lot leave the warehouse (traceability of stock). The stock
-- of the lot goes down by the bags shipped and the shipped weight is returned.
--
-- Parameters
--   IN  p_lot_id, p_bags_shipped (a whole number above 0)
--   OUT p_bags_remaining     bags left in the lot (0 is allowed: shipping everything)
--   OUT p_weight_shipped_kg  bags shipped x bag weight; NULL when the weight is unknown
--
-- Transaction: SAVEPOINT + ROLLBACK TO SAVEPOINT on error; no COMMIT.
-- Errors: -20001 lot not found, -20008 bags not a whole number above 0,
-- -20006 more bags requested than in stock, -20099 unexpected.

CREATE OR REPLACE PROCEDURE proc_ship_bags (
  p_lot_id              IN  lot.lot_id%TYPE,
  p_bags_shipped        IN  NUMBER,
  p_bags_remaining      OUT lot.number_of_bags%TYPE,
  p_weight_shipped_kg   OUT NUMBER
)
IS
  v_bags       lot.number_of_bags%TYPE;
  v_bag_weight lot.bag_weight_kg%TYPE;
  v_code       PLS_INTEGER;
  v_msg        VARCHAR2(4000);
BEGIN
  SAVEPOINT sp_ship_bags;

  p_bags_remaining    := NULL;
  p_weight_shipped_kg := NULL;

  IF p_bags_shipped IS NULL OR p_bags_shipped <= 0 OR p_bags_shipped <> TRUNC(p_bags_shipped) THEN
    RAISE_APPLICATION_ERROR(-20008,
      'Bags shipped must be a whole number above 0. Received: ' ||
      NVL(TO_CHAR(p_bags_shipped), 'NULL'));
  END IF;

  BEGIN
    SELECT l.number_of_bags, l.bag_weight_kg
    INTO   v_bags, v_bag_weight
    FROM   lot l
    WHERE  l.lot_id = p_lot_id
    FOR UPDATE;                                  -- lock the lot while stock changes
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001,
        'Lot ' || NVL(TO_CHAR(p_lot_id), 'NULL') || ' does not exist.');
  END;

  IF p_bags_shipped > v_bags THEN
    RAISE_APPLICATION_ERROR(-20006,
      'Lot ' || p_lot_id || ' has only ' || v_bags || ' bags; cannot ship ' ||
      p_bags_shipped || '.');
  END IF;

  UPDATE lot l
  SET    l.number_of_bags = l.number_of_bags - p_bags_shipped
  WHERE  l.lot_id = p_lot_id
  RETURNING l.number_of_bags INTO p_bags_remaining;

  p_weight_shipped_kg := p_bags_shipped * v_bag_weight;   -- NULL if the weight is unknown
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    ROLLBACK TO SAVEPOINT sp_ship_bags;
    p_bags_remaining    := NULL;
    p_weight_shipped_kg := NULL;
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSIF v_code = -2290 THEN
      RAISE_APPLICATION_ERROR(-20006, 'The stock would break a business rule: ' || v_msg);
    ELSE
      RAISE_APPLICATION_ERROR(-20099, 'proc_ship_bags failed: ' || v_msg);
    END IF;
END proc_ship_bags;
/
SHOW ERRORS PROCEDURE proc_ship_bags
