SET SERVEROUTPUT ON;
DECLARE v_rate NUMBER;
BEGIN
    calculate_post_engagement_rate(1,v_rate);
    DBMS_OUTPUT.PUT_LINE('Post 1 engagement rate='||v_rate||'%');
    IF v_rate<=0 THEN RAISE_APPLICATION_ERROR(-20901,'Expected positive engagement rate.'); END IF;
END;
/
BEGIN
    generate_creator_performance_audit(1,DATE '2026-06-01',DATE '2026-06-30');
END;
/
BEGIN
    generate_creator_performance_audit(1,DATE '2026-07-01',DATE '2026-06-01');
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE<>-20001 THEN RAISE; END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: invalid date range rejected.');
END;
/
