-- Day 102 — Transactional Quality Gate
-- SELECT 'FAIL' AS quality_status;

-- -- Quest 2
-- CREATE TABLE day102_fact_orders (
--     order_id INTEGER PRIMARY KEY,
--     amount NUMERIC(12,2) NOT NULL CHECK (amount > 0)
-- );

-- BEGIN;

-- INSERT INTO day102_fact_orders
-- VALUES (1001, 500);

-- INSERT INTO day102_fact_orders
-- VALUES (1002, -200);

-- SELECT *
-- FROM day102_fact_orders;

-- COMMIT;

-- -- Quest 3 — PostgreSQL DO & RAISE EXCEPTION
-- DO $$
-- BEGIN  
--     IF 100 != 1000 THEN
--         RAISE EXCEPTION 'Data Quality Check failed';
--     ELSE 
--         RAISE NOTICE 'Data Quality Check passed';
--     END IF;
-- END;
-- $$;

-- SHOW client_min_messages;

-- -- Quest 4 — DECLARE & SELECT INTO
-- DO $$
-- DECLARE 
--     expected_orders BIGINT := 2;
--     loaded_orders BIGINT;
-- BEGIN
--     SELECT COUNT(*)
--     INTO loaded_orders
--     FROM day102_fact_orders;

--     IF loaded_orders != expected_orders THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %', expected_orders, loaded_orders;
--     ELSE 
--         RAISE NOTICE 'everything good. For now';
--     END IF;
-- END;
-- $$;

-- -- Quest 5 — Transactional Quality Gate
-- BEGIN;

-- INSERT INTO day102_fact_orders VALUES
-- (1001, 500),
-- (1002, 300);

-- DO $$
-- DECLARE 
--     expected_orders BIGINT := 3;
--     loaded_orders BIGINT;
-- BEGIN
--     SELECT COUNT(*)
--     INTO loaded_orders
--     FROM day102_fact_orders;

--     IF loaded_orders != expected_orders THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %', expected_orders, loaded_orders;
--     ELSE 
--         RAISE NOTICE 'everything good. For now';
--     END IF;
-- END;
-- $$;

-- COMMIT;

-- SELECT * FROM day102_fact_orders;

-- -- Quest 6 — Positive Test & Recovery
-- BEGIN;

-- INSERT INTO day102_fact_orders VALUES
-- (1001, 500),
-- (1002, 300),
-- (1003, 200);

-- DO $$
-- DECLARE 
--     expected_orders BIGINT := 3;
--     loaded_orders BIGINT;
-- BEGIN
--     SELECT COUNT(*)
--     INTO loaded_orders
--     FROM day102_fact_orders;

--     IF loaded_orders != expected_orders THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %', expected_orders, loaded_orders;
--     ELSE 
--         RAISE NOTICE 'everything good. For now';
--     END IF;
-- END;
-- $$;

-- COMMIT;

-- SELECT * FROM day102_fact_orders;

-- -- Quest 7 — Batch-Level Quality Gate
-- -- CREATE TABLE day102_staging_orders (
-- --     order_id INTEGER PRIMARY KEY,
-- --     amount NUMERIC(12,2) NOT NULL CHECK (amount > 0)
-- -- );

-- -- INSERT INTO day102_staging_orders VALUES
-- --     (1004, 400),
-- --     (1005, 600),
-- --     (1006, 800);

-- -- Transactional Batch Load
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT (order_id) DO NOTHING;

-- DO $$
-- DECLARE
--     expected_orders BIGINT;
--     loaded_orders BIGINT;
-- BEGIN
--     SELECT 
--         COUNT(*) INTO expected_orders
--     FROM day102_staging_orders;

--     SELECT
--         COUNT(so.order_id) INTO loaded_orders
--     FROM day102_staging_orders AS so
--     INNER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

--     IF loaded_orders != expected_orders THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %', expected_orders, loaded_orders;
--     ELSE 
--         RAISE NOTICE 'everything good. For now';
--     END IF;
-- END;
-- $$;

-- COMMIT; 

-- SELECT COUNT(*)
-- FROM day102_fact_orders;

-- -- Quest 8 — Attribute-Level Validation
-- UPDATE day102_staging_orders
-- SET amount = 999
-- WHERE order_id = 1004;

-- -- Extended Transactional Quality Gate
-- BEGIN;

-- INSERT INTO day102_fact_orders (order_id, amount)
-- SELECT
--     order_id,
--     amount
-- FROM day102_staging_orders
-- ON CONFLICT (order_id) DO NOTHING;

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
--         THEN
--         RAISE EXCEPTION 'Data Quality failed: expected %, loaded %, mismatched_orders %', expected_orders, loaded_orders, mismatched_orders;
--     ELSE 
--         RAISE NOTICE 'everything good. For now';
--     END IF;
-- END;
-- $$;

-- COMMIT; 

-- SELECT * FROM day102_fact_orders;
-- SELECT * FROM day102_staging_orders;

-- Quest 9 — Empty Batch & Fail-Closed Logic
-- Final Verification
BEGIN;

DELETE FROM day102_staging_orders;

INSERT INTO day102_fact_orders (order_id, amount)
SELECT
    order_id,
    amount
FROM day102_staging_orders
ON CONFLICT (order_id) DO NOTHING;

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
        RAISE NOTICE 'everything good. For now';
    END IF;
END;
$$;

ROLLBACK;

SELECT * FROM day102_fact_orders;
SELECT * FROM day102_staging_orders;