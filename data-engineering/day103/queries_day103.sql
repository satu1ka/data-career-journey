-- -- Day 103 — Transactional UPSERT & Recovery
-- -- -- Quest 2 — Change Detection
-- SELECT
--     so.order_id,
--     so.amount AS staging_amount,
--     fo.amount AS fact_amount,
--     CASE
--         WHEN fo.order_id IS NULL THEN 'NEW'
--         WHEN so.amount IS DISTINCT FROM fo.amount THEN 'CHANGED'
--         ELSE 'UNCHANGED'
--     END AS change_type
-- FROM day102_staging_orders AS so
-- LEFT JOIN day102_fact_orders AS fo
-- ON so.order_id = fo.order_id
-- ORDER BY so.order_id;

-- -- Quest 3 — Conditional UPSERT
-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- SELECT *
-- FROM day102_fact_orders
-- ORDER BY order_id;

-- -- Quest 4 — Complete Transactional Pipeline
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     SELECT 
--         COUNT(so.order_id) INTO mismatched_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
--     WHERE so.amount IS DISTINCT FROM fo.amount;

--     IF loaded_orders != expected_orders 
--         OR mismatched_orders > 0 
--         OR expected_orders = 0
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'PASS';
--     END IF;
-- END;
-- $$;

-- COMMIT;

-- SELECT * FROM day102_fact_orders;
-- SELECT * FROM day102_staging_orders;

-- SELECT
--     COUNT(so.order_id) AS expected_orders,
--     COUNT(fo.order_id) AS loaded_orders,
--     COUNT(*) FILTER (
--         WHERE fo.order_id IS NOT NULL
--           AND so.amount IS DISTINCT FROM fo.amount
--     ) AS mismatched_orders
-- FROM day102_staging_orders AS so
-- LEFT JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

-- -- Quest 5 — Atomicity & Fault Injection
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- UPDATE day102_fact_orders
-- SET amount = 1
-- WHERE order_id = 1005;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     SELECT 
--         COUNT(so.order_id) INTO mismatched_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
--     WHERE so.amount IS DISTINCT FROM fo.amount;

--     IF loaded_orders != expected_orders 
--         OR mismatched_orders > 0 
--         OR expected_orders = 0
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'PASS';
--     END IF;
-- END;
-- $$;

-- ROLLBACK;

-- -- Quest 6 — Recovery & Idempotency
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     SELECT 
--         COUNT(so.order_id) INTO mismatched_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
--     WHERE so.amount IS DISTINCT FROM fo.amount;

--     IF loaded_orders != expected_orders 
--         OR mismatched_orders > 0 
--         OR expected_orders = 0
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'PASS';
--     END IF;
-- END;
-- $$;

-- COMMIT;

-- SELECT * FROM day102_fact_orders;
-- SELECT * FROM day102_staging_orders;

-- -- Quest 7 — Atomic Pipeline State
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     SELECT 
--         COUNT(so.order_id) INTO mismatched_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
--     WHERE so.amount IS DISTINCT FROM fo.amount;

--     IF loaded_orders != expected_orders 
--         OR mismatched_orders > 0 
--         OR expected_orders = 0
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'PASS';
--     END IF;
-- END;
-- $$;

-- UPDATE day103_pipeline_state
-- SET last_successful_batch_id = 3
-- WHERE pipeline_name = 'orders_pipeline';

-- COMMIT;

-- SELECT * FROM day102_fact_orders;
-- SELECT * FROM day102_staging_orders;
-- SELECT * FROM day103_pipeline_state;

-- -- Quest 8 — Late Transaction Failure
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     SELECT 
--         COUNT(so.order_id) INTO mismatched_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
--     WHERE so.amount IS DISTINCT FROM fo.amount;

--     IF loaded_orders != expected_orders 
--         OR mismatched_orders > 0 
--         OR expected_orders = 0
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'PASS';
--     END IF;
-- END;
-- $$;

-- UPDATE day103_pipeline_state
-- SET last_successful_batch_id = 4
-- WHERE pipeline_name = 'orders_pipeline';

-- DO $$
-- BEGIN
--     RAISE EXCEPTION 'Intentional failure for testing';
-- END;
-- $$;

-- ROLLBACK;

-- SELECT * FROM day102_fact_orders;
-- SELECT * FROM day102_staging_orders;
-- SELECT * FROM day103_pipeline_state;

-- -- Quest 9 — Pipeline State Validation
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT(order_id) DO UPDATE
-- SET amount = EXCLUDED.amount
-- WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
-- RETURNING order_id, amount;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
--     mismatched_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     SELECT 
--         COUNT(so.order_id) INTO mismatched_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
--     WHERE so.amount IS DISTINCT FROM fo.amount;

--     IF loaded_orders != expected_orders 
--         OR mismatched_orders > 0 
--         OR expected_orders = 0
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'PASS';
--     END IF;
-- END;
-- $$;

-- DO $$
-- DECLARE
--     affected_rows BIGINT;
-- BEGIN
--     UPDATE day103_pipeline_state
--     SET last_successful_batch_id = 4
--     WHERE pipeline_name = 'orders_pipeline';

--     GET DIAGNOSTICS affected_rows = ROW_COUNT;

--     IF affected_rows != 1
--         THEN 
--         RAISE EXCEPTION 'Data Quality Failed: affected_rows %, supposed to be 1', affected_rows;
--     ELSE
--         RAISE NOTICE 'Affected rows: %', affected_rows;
--     END IF;
-- END;
-- $$;

-- COMMIT;

-- SELECT * FROM day102_fact_orders;
-- SELECT * FROM day102_staging_orders;
-- SELECT * FROM day103_pipeline_state;

-- Quest 9 — Final Negative Test
BEGIN;

DELETE FROM day103_pipeline_state;

INSERT INTO day102_fact_orders (order_id, amount)
SELECT
    order_id,
    amount
FROM day102_staging_orders
ON CONFLICT(order_id) DO UPDATE
SET amount = EXCLUDED.amount
WHERE day102_fact_orders.amount IS DISTINCT FROM EXCLUDED.amount
RETURNING order_id, amount;

DO $$
DECLARE
    expected_orders BIGINT;
    loaded_orders BIGINT;
    mismatched_orders BIGINT;
BEGIN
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
END;
$$;

DO $$
DECLARE
    affected_rows BIGINT;
BEGIN
    UPDATE day103_pipeline_state
    SET last_successful_batch_id = 4
    WHERE pipeline_name = 'orders_pipeline';

    GET DIAGNOSTICS affected_rows = ROW_COUNT;

    IF affected_rows != 1
        THEN 
        RAISE EXCEPTION 'Data Quality Failed: affected_rows %, supposed to be 1', affected_rows;
    ELSE
        RAISE NOTICE 'Affected rows: %', affected_rows;
    END IF;
END;
$$;

ROLLBACK;

SELECT COUNT(*) FROM day102_fact_orders;

SELECT COUNT(*) FROM day102_staging_orders;

SELECT * FROM day103_pipeline_state;