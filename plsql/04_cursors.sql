SET SERVEROUTPUT ON;
-- Explicit parameterized cursor: OPEN, FETCH, EXIT and CLOSE are controlled manually.
DECLARE
    CURSOR c_accounts(p_creator_id NUMBER) IS
        SELECT platform_name,handle,follower_count FROM platform_accounts
        WHERE creator_id=p_creator_id ORDER BY platform_name;
    v_platform platform_accounts.platform_name%TYPE;
    v_handle platform_accounts.handle%TYPE;
    v_followers platform_accounts.follower_count%TYPE;
BEGIN
    OPEN c_accounts(1);
    LOOP
        FETCH c_accounts INTO v_platform,v_handle,v_followers;
        EXIT WHEN c_accounts%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(v_platform||' | '||v_handle||' | followers='||v_followers);
    END LOOP;
    CLOSE c_accounts;
EXCEPTION
    WHEN OTHERS THEN
        IF c_accounts%ISOPEN THEN CLOSE c_accounts; END IF;
        RAISE;
END;
/
-- Cursor FOR loop: Oracle manages cursor lifecycle automatically.
BEGIN
    FOR r IN (
        SELECT c.creator_id,c.first_name||' '||c.last_name creator_name,
               COUNT(sp.payout_id) paid_transactions,
               NVL(SUM(sp.amount*(1-sp.platform_cut/100)),0) net_revenue
        FROM creators c LEFT JOIN sponsorships_payouts sp
          ON sp.creator_id=c.creator_id AND sp.payment_status='Paid'
        GROUP BY c.creator_id,c.first_name,c.last_name ORDER BY net_revenue DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(r.creator_name||' | paid txns='||r.paid_transactions||
          ' | net revenue='||r.net_revenue);
    END LOOP;
END;
/
