SET SERVEROUTPUT ON;
DECLARE
    v_revenue NUMBER; v_followers NUMBER; v_label VARCHAR2(20);
BEGIN
    v_revenue:=get_creator_net_revenue(1);
    v_followers:=get_latest_follower_count(1);
    v_label:=classify_engagement(7.5);
    DBMS_OUTPUT.PUT_LINE('Creator 1 net revenue='||v_revenue);
    DBMS_OUTPUT.PUT_LINE('Account 1 followers='||v_followers);
    DBMS_OUTPUT.PUT_LINE('7.5% classification='||v_label);
    IF v_revenue<=0 OR v_followers<>125000 OR v_label<>'GOOD' THEN
        RAISE_APPLICATION_ERROR(-20910,'Function test failed.');
    END IF;
END;
/
SELECT creator_analytics_pkg.creator_engagement_rate(1) creator_engagement_rate FROM dual;
