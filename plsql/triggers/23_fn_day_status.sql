-- ============================================================
-- Name       : NDAGIJIMANA RASANA Bonte
-- Student ID : 29506
-- Group      : D
-- Project    : CoffeeTrack
-- Course     : INSY 8311 - Database Development with PL/SQL
-- ============================================================
-- Script 23 - Phase VI Task 2: FUNCTION fn_day_status (is the day weekday or holiday?)
-- Returns  'HOLIDAY'  when the date is a public holiday that is in force,
--          'WEEKDAY'  when it is Monday-Friday,
--          'ALLOWED'  otherwise (a Saturday or Sunday that is not a holiday).
-- With no parameter it checks TODAY (pkg_test_clock.get_date, i.e. SYSDATE unless the
-- admin has set a test date).
--
-- WHICH HOLIDAYS BELONG TO "THE UPCOMING MONTH":
--   reference day  = today (or the test date)
--   window start   = first day of the reference month        TRUNC(ref, 'MM')
--   window end     = last day of the month AFTER the reference LAST_DAY(ADD_MONTHS(ref, 1))
-- A holiday is in force when its date lies in that window, so from 11 Dec 2026 the window
-- is 1 Dec 2026 - 31 Jan 2027, and from 31 Dec 2026 it is 1 Dec 2026 - 31 Jan 2027 too.
-- ADD_MONTHS moves December to January of the NEXT YEAR and LAST_DAY gives the right
-- month length (28/29/30/31), so month and year ends need no special code. The only
-- requirement is that next year's holidays are loaded in HOLIDAYS.
-- The weekday test uses TRUNC(date,'IW') (ISO week starts Monday), which does not depend
-- on the session language or NLS_TERRITORY (TO_CHAR(date,'D') would).

CREATE OR REPLACE FUNCTION fn_holiday_name (
  p_date IN DATE
) RETURN holidays.holiday_name%TYPE
IS
  v_name holidays.holiday_name%TYPE;
BEGIN
  SELECT h.holiday_name INTO v_name FROM holidays h WHERE h.holiday_date = TRUNC(p_date);
  RETURN v_name;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;
END fn_holiday_name;
/
SHOW ERRORS FUNCTION fn_holiday_name

CREATE OR REPLACE FUNCTION fn_day_status (
  p_date IN DATE DEFAULT NULL
) RETURN VARCHAR2
IS
  v_ref          DATE := TRUNC(pkg_test_clock.get_date);
  v_day          DATE := TRUNC(NVL(p_date, pkg_test_clock.get_date));
  v_window_start DATE;
  v_window_end   DATE;
  v_is_holiday   PLS_INTEGER;
BEGIN
  v_window_start := TRUNC(v_ref, 'MM');
  v_window_end   := LAST_DAY(ADD_MONTHS(v_ref, 1));

  SELECT COUNT(*) INTO v_is_holiday
  FROM   holidays h
  WHERE  h.holiday_date = v_day
  AND    h.holiday_date BETWEEN v_window_start AND v_window_end;

  IF v_is_holiday > 0 THEN
    RETURN 'HOLIDAY';
  ELSIF v_day - TRUNC(v_day, 'IW') <= 4 THEN      -- 0 = Monday ... 4 = Friday
    RETURN 'WEEKDAY';
  ELSE
    RETURN 'ALLOWED';
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'fn_day_status failed: ' || SQLERRM);
END fn_day_status;
/
SHOW ERRORS FUNCTION fn_day_status

-- The holidays of the upcoming month (relative to today or the test date), for reports
-- and for the Holiday Manager to check that next month's dates have been loaded.
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT h.holiday_id,
       h.holiday_date,
       TO_CHAR(h.holiday_date, 'FMDay', 'NLS_DATE_LANGUAGE=ENGLISH') AS weekday,
       h.holiday_name
FROM   holidays h
WHERE  h.holiday_date BETWEEN ADD_MONTHS(TRUNC(pkg_test_clock.get_date, 'MM'), 1)
                          AND LAST_DAY(ADD_MONTHS(pkg_test_clock.get_date, 1));
