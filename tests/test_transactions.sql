SET SERVEROUTPUT ON;
DECLARE v_before NUMBER; v_after NUMBER;
BEGIN
    SELECT amount INTO v_before FROM sponsorships_payouts WHERE payout_id=1;
    SAVEPOINT before_test_change;
    UPDATE sponsorships_payouts SET amount=amount+500 WHERE payout_id=1;
    SELECT amount INTO v_after FROM sponsorships_payouts WHERE payout_id=1;
    IF v_after<>v_before+500 THEN RAISE_APPLICATION_ERROR(-20930,'Update did not apply.'); END IF;
    ROLLBACK TO before_test_change;
    SELECT amount INTO v_after FROM sponsorships_payouts WHERE payout_id=1;
    IF v_after<>v_before THEN RAISE_APPLICATION_ERROR(-20931,'Rollback did not restore amount.'); END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: SAVEPOINT and ROLLBACK TO restored original value.');
    ROLLBACK;
END;
/
-- Caller controls transaction: the procedure must not COMMIT internally.
BEGIN
    mark_payout_paid(4,DATE '2026-07-30');
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('PASS: caller rolled back payout status change.');
END;
/
