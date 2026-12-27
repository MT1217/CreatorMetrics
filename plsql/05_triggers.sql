-- Compound trigger prevents ORA-04091: row section records account IDs;
-- AFTER STATEMENT safely queries DAILY_METRICS after the DML statement completes.
CREATE OR REPLACE TRIGGER trg_refresh_follower_cache
FOR INSERT OR UPDATE OR DELETE ON daily_metrics
COMPOUND TRIGGER
    TYPE t_account_ids IS TABLE OF BOOLEAN INDEX BY VARCHAR2(40);
    g_ids t_account_ids;
    PROCEDURE remember_id(p_id NUMBER) IS
    BEGIN IF p_id IS NOT NULL THEN g_ids(TO_CHAR(p_id)):=TRUE; END IF; END;

    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            IF :NEW.post_id IS NULL THEN remember_id(:NEW.account_id); END IF;
        END IF;
        IF DELETING OR UPDATING THEN
            IF :OLD.post_id IS NULL THEN remember_id(:OLD.account_id); END IF;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_key VARCHAR2(40); v_account_id NUMBER;
        v_followers NUMBER; v_creator_id NUMBER;
    BEGIN
        v_key:=g_ids.FIRST;
        WHILE v_key IS NOT NULL LOOP
            v_account_id:=TO_NUMBER(v_key);
            BEGIN
                SELECT followers INTO v_followers FROM (
                    SELECT followers FROM daily_metrics
                    WHERE account_id=v_account_id AND post_id IS NULL
                    ORDER BY log_date DESC,metric_id DESC
                ) WHERE ROWNUM=1;
            EXCEPTION WHEN NO_DATA_FOUND THEN v_followers:=0;
            END;
            UPDATE platform_accounts SET follower_count=v_followers,updated_at=SYSTIMESTAMP
            WHERE account_id=v_account_id;
            BEGIN
                SELECT creator_id INTO v_creator_id FROM platform_accounts WHERE account_id=v_account_id;
                UPDATE creators c SET total_subscriber_count=(
                    SELECT NVL(SUM(follower_count),0) FROM platform_accounts WHERE creator_id=v_creator_id
                ),updated_at=SYSTIMESTAMP WHERE c.creator_id=v_creator_id;
            EXCEPTION WHEN NO_DATA_FOUND THEN NULL; END;
            v_key:=g_ids.NEXT(v_key);
        END LOOP;
    END AFTER STATEMENT;
END trg_refresh_follower_cache;
/

CREATE OR REPLACE TRIGGER trg_creators_updated_at
BEFORE UPDATE ON creators FOR EACH ROW
BEGIN :NEW.updated_at:=SYSTIMESTAMP; END;
/
CREATE OR REPLACE TRIGGER trg_accounts_updated_at
BEFORE UPDATE ON platform_accounts FOR EACH ROW
BEGIN :NEW.updated_at:=SYSTIMESTAMP; END;
/
