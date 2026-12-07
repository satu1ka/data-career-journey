-- -- Quest 1 - BD status check
-- SELECT *
-- FROM day103_pipeline_state;

-- SELECT *
-- FROM day102_staging_orders
-- ORDER BY order_id;

-- SELECT *
-- FROM day102_fact_orders
-- ORDER BY order_id;

-- -- Quest 2 — Шаг 2. Подготовка Batch 6
-- BEGIN;

-- DELETE FROM day102_staging_orders;

-- INSERT INTO day102_staging_orders (order_id, amount)
-- VALUES
--     (1004, 2200),
--     (1007, 1200),
--     (1011, 850),
--     (1012, 550),
--     (1013, 950);

-- COMMIT;

-- -- Quest 2 — Шаг 3. Pipeline Refactoring
-- BEGIN;

-- DO $$
-- DECLARE 
--     affected_orders BIGINT;
--     incoming_batch_id BIGINT := 6;
--     last_successful_batch_id BIGINT;
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
--     affected_rows BIGINT;
-- BEGIN
 
--     IF incoming_batch_id <= 0 OR incoming_batch_id IS NULL THEN
--         RAISE EXCEPTION 'Invalid incoming batch ID';
--     END IF;

--     -- last_successful_batch_id
--     SELECT ps.last_successful_batch_id 
--     INTO last_successful_batch_id
--     FROM day103_pipeline_state AS ps
--     WHERE pipeline_name = 'orders_pipeline'
--     FOR UPDATE;

--     -- начало пайплайна
--     -- проверка существования входящего батча:
--     IF last_successful_batch_id IS NULL THEN RAISE EXCEPTION 'There is no checkpoint';
--     -- старый батч
--     ELSIF last_successful_batch_id > incoming_batch_id THEN RAISE EXCEPTION 'Old batch';
--     -- скип - батч уже обработан
--     ELSIF last_successful_batch_id = incoming_batch_id THEN RAISE NOTICE 'Batch already processed';
--     -- следующий номер батча корректный, производим инсерт:
--     ELSIF last_successful_batch_id + 1 = incoming_batch_id THEN RAISE NOTICE 'Batch accepted';
--         INSERT INTO day102_fact_orders (order_id, amount)
--         SELECT
--             order_id,
--             amount
--         FROM day102_staging_orders
--         ON CONFLICT(order_id) DO UPDATE
--         SET amount = EXCLUDED.amount
--         WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount;

--         GET DIAGNOSTICS affected_orders = ROW_COUNT;
--         RAISE NOTICE 'Affected rows: %', affected_orders;

--         SELECT 
--             COUNT(*) INTO expected_orders
--         FROM day102_staging_orders;

--         SELECT
--             COUNT(so.order_id) INTO loaded_orders
--         FROM day102_staging_orders AS so
--         INNER JOIN day102_fact_orders AS fo
--         ON so.order_id = fo.order_id;

--         SELECT 
--             COUNT(so.order_id) INTO mismatched_orders
--         FROM day102_staging_orders AS so
--         INNER JOIN day102_fact_orders AS fo
--         ON so.order_id = fo.order_id
--         WHERE so.amount IS DISTINCT FROM fo.amount;

--             IF loaded_orders != expected_orders 
--                 OR mismatched_orders > 0 
--                 OR expected_orders = 0
--                 THEN
--                 RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--             ELSE 
--                 RAISE NOTICE 'PASS';
--             END IF;
        
--         UPDATE day103_pipeline_state
--         SET last_successful_batch_id = incoming_batch_id
--         WHERE pipeline_name = 'orders_pipeline';

--         GET DIAGNOSTICS affected_rows = ROW_COUNT;

--         IF affected_rows != 1
--             THEN 
--             RAISE EXCEPTION 'Data Quality Failed: affected_rows %, supposed to be 1', affected_rows;
--         ELSE
--             RAISE NOTICE 'Affected rows: %', affected_rows;
--         END IF;

--     ELSIF last_successful_batch_id < incoming_batch_id THEN RAISE EXCEPTION 'There is GAP in batches';
--     END IF;

-- END;
-- $$;

-- COMMIT;

-- -- Quest 3 — Concurrent Pipeline Execution
-- -- Делаем проверку в двух независимых подключениях
-- BEGIN ISOLATION LEVEL READ COMMITTED;

-- DO $$
-- DECLARE 
--     affected_orders BIGINT;
--     incoming_batch_id BIGINT := 6;
--     last_successful_batch_id BIGINT;
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
--     affected_rows BIGINT;
-- BEGIN
 
--     IF incoming_batch_id <= 0 OR incoming_batch_id IS NULL THEN
--         RAISE EXCEPTION 'Invalid incoming batch ID';
--     END IF;

--     -- last_successful_batch_id
--     SELECT ps.last_successful_batch_id 
--     INTO last_successful_batch_id
--     FROM day103_pipeline_state AS ps
--     WHERE pipeline_name = 'orders_pipeline'
--     FOR UPDATE;

--     -- начало пайплайна
--     -- проверка существования входящего батча:
--     IF last_successful_batch_id IS NULL THEN RAISE EXCEPTION 'There is no checkpoint';
--     -- старый батч
--     ELSIF last_successful_batch_id > incoming_batch_id THEN RAISE EXCEPTION 'Old batch';
--     -- скип - батч уже обработан
--     ELSIF last_successful_batch_id = incoming_batch_id THEN RAISE NOTICE 'Batch already processed';
--     -- следующий номер батча корректный, производим инсерт:
--     ELSIF last_successful_batch_id + 1 = incoming_batch_id THEN RAISE NOTICE 'Batch accepted';
--         INSERT INTO day102_fact_orders (order_id, amount)
--         SELECT
--             order_id,
--             amount
--         FROM day102_staging_orders
--         ON CONFLICT(order_id) DO UPDATE
--         SET amount = EXCLUDED.amount
--         WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount;

--         GET DIAGNOSTICS affected_orders = ROW_COUNT;
--         RAISE NOTICE 'Affected rows: %', affected_orders;

--         SELECT 
--             COUNT(*) INTO expected_orders
--         FROM day102_staging_orders;

--         SELECT
--             COUNT(so.order_id) INTO loaded_orders
--         FROM day102_staging_orders AS so
--         INNER JOIN day102_fact_orders AS fo
--         ON so.order_id = fo.order_id;

--         SELECT 
--             COUNT(so.order_id) INTO mismatched_orders
--         FROM day102_staging_orders AS so
--         INNER JOIN day102_fact_orders AS fo
--         ON so.order_id = fo.order_id
--         WHERE so.amount IS DISTINCT FROM fo.amount;

--             IF loaded_orders != expected_orders 
--                 OR mismatched_orders > 0 
--                 OR expected_orders = 0
--                 THEN
--                 RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--             ELSE 
--                 RAISE NOTICE 'PASS';
--             END IF;
        
--         UPDATE day103_pipeline_state
--         SET last_successful_batch_id = incoming_batch_id
--         WHERE pipeline_name = 'orders_pipeline';

--         GET DIAGNOSTICS affected_rows = ROW_COUNT;

--         IF affected_rows != 1
--             THEN 
--             RAISE EXCEPTION 'Data Quality Failed: affected_rows %, supposed to be 1', affected_rows;
--         ELSE
--             RAISE NOTICE 'Affected rows: %', affected_rows;
--         END IF;

--     ELSIF last_successful_batch_id < incoming_batch_id THEN RAISE EXCEPTION 'There is GAP in batches';
--     END IF;

-- END;
-- $$;

-- SELECT *
-- FROM day103_pipeline_state;

-- SELECT COUNT(*)
-- FROM day102_fact_orders;

-- SELECT *
-- FROM day102_fact_orders
-- WHERE order_id IN (1004, 1007, 1011, 1012, 1013)
-- ORDER BY order_id;

-- SELECT *
-- FROM day102_staging_orders
-- ORDER BY order_id;

-- -- -- Quest 4 — Concurrent Failure & Recovery Подготовка Batch 6
-- BEGIN;

-- DELETE FROM day102_staging_orders;

-- INSERT INTO day102_staging_orders (order_id, amount)
-- VALUES
--     (1004, 2400),
--     (1007, 1200),
--     (1012, 650),
--     (1014, 800),
--     (1015, 1500);

-- COMMIT;

-- Quest 4 — Concurrent Pipeline Execution
-- Делаем проверку в двух независимых подключениях с 7 чекпоинтом
BEGIN ISOLATION LEVEL READ COMMITTED;

DO $$
DECLARE 
    affected_orders BIGINT;
    incoming_batch_id BIGINT := 7;
    last_successful_batch_id BIGINT;
    expected_orders BIGINT;
    loaded_orders BIGINT;
    mismatched_orders BIGINT;
    affected_rows BIGINT;
BEGIN

    SET LOCAL lock_timeout = '5s';
 
    IF incoming_batch_id <= 0 OR incoming_batch_id IS NULL THEN
        RAISE EXCEPTION 'Invalid incoming batch ID';
    END IF;

    -- last_successful_batch_id
    SELECT ps.last_successful_batch_id 
    INTO last_successful_batch_id
    FROM day103_pipeline_state AS ps
    WHERE pipeline_name = 'orders_pipeline'
    FOR UPDATE;

    -- начало пайплайна
    -- проверка существования входящего батча:
    IF last_successful_batch_id IS NULL THEN RAISE EXCEPTION 'There is no checkpoint';
    -- старый батч
    ELSIF last_successful_batch_id > incoming_batch_id THEN RAISE EXCEPTION 'Old batch';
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

        GET DIAGNOSTICS affected_orders = ROW_COUNT;
        RAISE NOTICE 'Affected rows: %', affected_orders;

        SELECT 
            COUNT(*) INTO expected_orders
        FROM day102_staging_orders;

        SELECT
            COUNT(so.order_id) INTO loaded_orders
        FROM day102_staging_orders AS so
        INNER JOIN day102_fact_orders AS fo
        ON so.order_id = fo.order_id;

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