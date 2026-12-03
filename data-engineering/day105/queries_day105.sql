-- Day 105 — Concurrency-safe Pipeline
BEGIN;

DO $$
DECLARE 
    affected_orders BIGINT;
    incoming_batch_id BIGINT := 5;
    last_successful_batch_id BIGINT;
    expected_orders BIGINT;
    loaded_orders BIGINT;
    mismatched_orders BIGINT;
    affected_rows BIGINT;
BEGIN
 
    IF incoming_batch_id <= 0 OR incoming_batch_id IS NULL THEN
        RAISE EXCEPTION 'Invalid incoming batch ID';
    END IF;

    -- last_successful_batch_id
    SELECT ps.last_successful_batch_id 
    INTO last_successful_batch_id
    FROM day103_pipeline_state AS ps
    WHERE pipeline_name = 'orders_pipeline'
    -- pessimistic Concurrency control
    FOR UPDATE;

    -- начало пайплайна
    -- проверка существования входящего батча:
    IF last_successful_batch_id IS NULL THEN RAISE EXCEPTION 'There is no checkpoint';
    -- старый батч
    ELSIF last_successful_batch_id > incoming_batch_id THEN RAISE EXCEPTION 'Old butch';
    -- скип - батч уже обработан
    ELSIF last_successful_batch_id = incoming_batch_id THEN RAISE NOTICE 'Batch already processed';
    -- следующий номер батча корректный, производим инсерт:
    ELSIF last_successful_batch_id + 1 = incoming_batch_id THEN RAISE NOTICE 'Batch accepted';
        INSERT INTO day102_fact_orders (order_id, amount)
        SELECT
            order_id,
            amount
        FROM day102_staging_orders
        ON CONFLICT(order_id) DO UPDATE
        SET amount = EXCLUDED.amount
        WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount;

        -- affected_orders 
        GET DIAGNOSTICS affected_orders = ROW_COUNT;
        RAISE NOTICE 'Affected rows: %', affected_orders;

        -- expected_orders
        SELECT 
            COUNT(*) INTO expected_orders
        FROM day102_staging_orders;

        -- loaded_orders
        SELECT
            COUNT(so.order_id) INTO loaded_orders
        FROM day102_staging_orders AS so
        INNER JOIN day102_fact_orders AS fo
        ON so.order_id = fo.order_id;

        -- mismatched_orders
        SELECT 
            COUNT(so.order_id) INTO mismatched_orders
        FROM day102_staging_orders AS so
        INNER JOIN day102_fact_orders AS fo
        ON so.order_id = fo.order_id
        WHERE so.amount IS DISTINCT FROM fo.amount;

            IF loaded_orders != expected_orders 
                OR mismatched_orders > 0 
                OR expected_orders = 0
                THEN
                RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
            ELSE 
                RAISE NOTICE 'PASS';
            END IF;
        
        UPDATE day103_pipeline_state
        SET last_successful_batch_id = incoming_batch_id
        WHERE pipeline_name = 'orders_pipeline';

        GET DIAGNOSTICS affected_rows = ROW_COUNT;

        IF affected_rows != 1
            THEN 
            RAISE EXCEPTION 'Data Quality Failed: affected_rows %, supposed to be 1', affected_rows;
        ELSE
            RAISE NOTICE 'Affected rows: %', affected_rows;
        END IF;

    ELSIF last_successful_batch_id < incoming_batch_id THEN RAISE EXCEPTION 'There is GAP in batches';
    END IF;

END;
$$;

COMMIT;

SELECT COUNT(*) FROM day102_fact_orders;

SELECT 
    order_id,
    amount
FROM day102_fact_orders
WHERE order_id = 1004;

SELECT * FROM day103_pipeline_state;