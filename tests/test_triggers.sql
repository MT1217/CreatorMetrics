SET SERVEROUTPUT ON;
INSERT INTO daily_metrics(account_id,post_id,log_date,followers)
VALUES(1,NULL,DATE '2026-06-20',130000);
DECLARE v_account NUMBER; v_creator NUMBER;
BEGIN
    SELECT follower_count INTO v_account FROM platform_accounts WHERE account_id=1;
    SELECT total_subscriber_count INTO v_creator FROM creators WHERE creator_id=1;
    DBMS_OUTPUT.PUT_LINE('Account cache='||v_account||'; creator cache='||v_creator);
    IF v_account<>130000 OR v_creator<>218000 THEN
        RAISE_APPLICATION_ERROR(-20920,'Follower cache trigger test failed.');
    END IF;
END;
/
UPDATE sponsorships_payouts SET amount=amount+1 WHERE payout_id=1;
SELECT payout_id,action_type,old_amount,new_amount,changed_by,changed_at
FROM payout_audit_log WHERE payout_id=1 ORDER BY audit_id;
ROLLBACK;
