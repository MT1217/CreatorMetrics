SET SERVEROUTPUT ON;
-- Variables, SELECT INTO, DBMS_OUTPUT and conditional branching.
DECLARE
    v_name VARCHAR2(120);
    v_total NUMBER;
BEGIN
    SELECT first_name||' '||last_name,total_subscriber_count
    INTO v_name,v_total FROM creators WHERE creator_id=1;
    DBMS_OUTPUT.PUT_LINE('Creator: '||v_name);
    DBMS_OUTPUT.PUT_LINE('Combined followers: '||v_total);
    IF v_total >= 200000 THEN
        DBMS_OUTPUT.PUT_LINE('Audience tier: Large');
    ELSIF v_total >= 100000 THEN
        DBMS_OUTPUT.PUT_LINE('Audience tier: Medium');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Audience tier: Growing');
    END IF;
END;
/
-- One-time aggregate block.
DECLARE
    v_net NUMBER(14,2);
BEGIN
    SELECT NVL(SUM(amount*(1-platform_cut/100)),0) INTO v_net
    FROM sponsorships_payouts WHERE payment_status='Paid';
    DBMS_OUTPUT.PUT_LINE('Total net paid revenue: '||v_net);
END;
/
