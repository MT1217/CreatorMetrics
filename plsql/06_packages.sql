CREATE OR REPLACE PACKAGE creator_analytics_pkg AS
    PROCEDURE open_creator_summary(p_creator_id IN creators.creator_id%TYPE,p_result OUT SYS_REFCURSOR);
    PROCEDURE approve_payout(p_payout_id IN sponsorships_payouts.payout_id%TYPE,p_payment_date IN DATE DEFAULT SYSDATE);
    FUNCTION creator_engagement_rate(p_creator_id IN creators.creator_id%TYPE) RETURN NUMBER;
END creator_analytics_pkg;
/
CREATE OR REPLACE PACKAGE BODY creator_analytics_pkg AS
    PROCEDURE open_creator_summary(p_creator_id IN creators.creator_id%TYPE,p_result OUT SYS_REFCURSOR) IS
    BEGIN
        OPEN p_result FOR
            SELECT c.creator_id,c.first_name||' '||c.last_name creator_name,
                   pa.platform_name,pa.handle,pa.follower_count,COUNT(DISTINCT cp.post_id) post_count
            FROM creators c JOIN platform_accounts pa ON pa.creator_id=c.creator_id
            LEFT JOIN content_posts cp ON cp.account_id=pa.account_id
            WHERE c.creator_id=p_creator_id
            GROUP BY c.creator_id,c.first_name,c.last_name,pa.platform_name,pa.handle,pa.follower_count
            ORDER BY pa.platform_name;
    END;

    PROCEDURE approve_payout(p_payout_id IN sponsorships_payouts.payout_id%TYPE,p_payment_date IN DATE DEFAULT SYSDATE) IS
        v_status sponsorships_payouts.payment_status%TYPE;
    BEGIN
        SELECT payment_status INTO v_status FROM sponsorships_payouts
        WHERE payout_id=p_payout_id FOR UPDATE;
        IF v_status<>'Pending' THEN
            RAISE_APPLICATION_ERROR(-20020,'Only Pending payouts can be approved.');
        END IF;
        UPDATE sponsorships_payouts SET payment_status='Paid',
          payment_date=NVL(p_payment_date,SYSDATE),updated_at=SYSTIMESTAMP
        WHERE payout_id=p_payout_id;
    EXCEPTION WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20021,'Payout does not exist.');
    END;

    FUNCTION creator_engagement_rate(p_creator_id IN creators.creator_id%TYPE) RETURN NUMBER IS
        v_views NUMBER; v_interactions NUMBER;
    BEGIN
        SELECT NVL(SUM(dm.views),0),NVL(SUM(dm.likes+dm.comments+dm.shares),0)
        INTO v_views,v_interactions
        FROM platform_accounts pa JOIN content_posts cp ON cp.account_id=pa.account_id
        JOIN daily_metrics dm ON dm.post_id=cp.post_id
        WHERE pa.creator_id=p_creator_id;
        RETURN CASE WHEN v_views=0 THEN 0 ELSE ROUND(v_interactions/v_views*100,2) END;
    END;
END creator_analytics_pkg;
/
