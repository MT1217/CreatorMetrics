CREATE OR REPLACE PROCEDURE calculate_post_engagement_rate(
    p_post_id IN content_posts.post_id%TYPE,
    p_engagement_rate OUT NUMBER
) AS
    v_views NUMBER := 0;
    v_interactions NUMBER := 0;
BEGIN
    SELECT NVL(SUM(views),0),NVL(SUM(likes+comments+shares),0)
    INTO v_views,v_interactions FROM daily_metrics WHERE post_id=p_post_id;
    p_engagement_rate := CASE WHEN v_views=0 THEN 0 ELSE ROUND(v_interactions/v_views*100,2) END;
END;
/

CREATE OR REPLACE PROCEDURE generate_creator_performance_audit(
    p_creator_id IN creators.creator_id%TYPE,
    p_start_date IN DATE,
    p_end_date IN DATE
) AS
    v_exists NUMBER;
BEGIN
    IF p_start_date IS NULL OR p_end_date IS NULL OR p_start_date>p_end_date THEN
        RAISE_APPLICATION_ERROR(-20001,'Invalid date range.');
    END IF;
    SELECT COUNT(*) INTO v_exists FROM creators WHERE creator_id=p_creator_id;
    IF v_exists=0 THEN RAISE_APPLICATION_ERROR(-20002,'Creator does not exist.'); END IF;

    FOR r IN (
        SELECT pa.platform_name,pa.handle,NVL(SUM(dm.views),0) total_views,
               NVL(SUM(dm.likes),0) total_likes,NVL(SUM(dm.comments),0) total_comments,
               NVL(SUM(dm.shares),0) total_shares,
               CASE WHEN NVL(SUM(dm.views),0)=0 THEN 0
                    ELSE ROUND(SUM(dm.likes+dm.comments+dm.shares)/SUM(dm.views)*100,2) END engagement_rate
        FROM platform_accounts pa
        LEFT JOIN content_posts cp ON cp.account_id=pa.account_id
        LEFT JOIN daily_metrics dm ON dm.post_id=cp.post_id
          AND dm.log_date>=TRUNC(p_start_date) AND dm.log_date<TRUNC(p_end_date)+1
        WHERE pa.creator_id=p_creator_id
        GROUP BY pa.platform_name,pa.handle ORDER BY pa.platform_name
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(r.platform_name||' '||r.handle||' | views='||r.total_views||
          ' | likes='||r.total_likes||' | comments='||r.total_comments||
          ' | shares='||r.total_shares||' | engagement='||r.engagement_rate||'%');
    END LOOP;
END;
/

-- No COMMIT here: transaction ownership belongs to the caller.
CREATE OR REPLACE PROCEDURE mark_payout_paid(
    p_payout_id IN sponsorships_payouts.payout_id%TYPE,
    p_payment_date IN DATE DEFAULT SYSDATE
) AS
    v_status sponsorships_payouts.payment_status%TYPE;
BEGIN
    SELECT payment_status INTO v_status FROM sponsorships_payouts
    WHERE payout_id=p_payout_id FOR UPDATE;
    IF v_status='Paid' THEN
        RAISE_APPLICATION_ERROR(-20003,'Payout is already Paid.');
    ELSIF v_status='Failed' THEN
        RAISE_APPLICATION_ERROR(-20004,'Failed payout requires review before payment.');
    END IF;
    UPDATE sponsorships_payouts SET payment_status='Paid',
      payment_date=NVL(p_payment_date,SYSDATE),updated_at=SYSTIMESTAMP
    WHERE payout_id=p_payout_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20005,'Payout ID not found.');
END;
/
