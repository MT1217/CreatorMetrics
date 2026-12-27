CREATE OR REPLACE FUNCTION get_creator_net_revenue(p_creator_id IN creators.creator_id%TYPE)
RETURN NUMBER AS
    v_total NUMBER(14,2);
BEGIN
    SELECT NVL(SUM(amount*(1-platform_cut/100)),0) INTO v_total
    FROM sponsorships_payouts
    WHERE creator_id=p_creator_id AND payment_status='Paid';
    RETURN ROUND(v_total,2);
END;
/

CREATE OR REPLACE FUNCTION get_latest_follower_count(p_account_id IN platform_accounts.account_id%TYPE)
RETURN NUMBER AS
    v_followers NUMBER;
BEGIN
    SELECT followers INTO v_followers FROM (
        SELECT followers FROM daily_metrics
        WHERE account_id=p_account_id AND post_id IS NULL
        ORDER BY log_date DESC,metric_id DESC
    ) WHERE ROWNUM=1;
    RETURN v_followers;
EXCEPTION WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

CREATE OR REPLACE FUNCTION classify_engagement(p_rate IN NUMBER)
RETURN VARCHAR2 DETERMINISTIC AS
BEGIN
    IF p_rate IS NULL OR p_rate<0 THEN RETURN 'INVALID';
    ELSIF p_rate>=10 THEN RETURN 'EXCELLENT';
    ELSIF p_rate>=5 THEN RETURN 'GOOD';
    ELSIF p_rate>=2 THEN RETURN 'AVERAGE';
    ELSE RETURN 'LOW'; END IF;
END;
/
