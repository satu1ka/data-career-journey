-- -- SELECT
-- --     COUNT(*) AS expected_orders,

-- --     COUNT(f.order_id) AS loaded_orders,

-- --     COUNT(*) FILTER (
-- --         WHERE f.order_id IS NULL
-- --             OR f.amount IS DISTINCT FROM s.amount
-- --     ) AS mismatched_orders

-- -- FROM staging_orders AS s
-- -- LEFT JOIN fact_orders AS f
-- --     ON s.order_id = f.order_id;

-- -- Quest 2.1 — Data Reconciliation
-- SELECT
--     COUNT(s.product_id) AS expected_products,
--     COUNT(*) FILTER (
--         WHERE f.product_id IS NOT NULL
--     ) AS loaded_products,
--     COUNT(*) FILTER (
--         WHERE f.product_id IS NULL
--     ) AS missing_products,
--     COUNT(*) FILTER (
--         WHERE f.price IS DISTINCT FROM s.price
--             AND f.price IS NOT NULL
--     ) AS mismatched_prices,
--     COUNT(*) FILTER (
--         WHERE f.price = s.price
--             AND f.product_id IS NOT NULL
--     ) AS valid_products,
--     COUNT(*) FILTER (
--         WHERE f.product_id IS NULL
--             OR (f.price IS DISTINCT FROM s.price
--                 AND f.product_id IS NOT NULL)
--     ) AS total_issues
-- FROM staging_products AS s
-- LEFT JOIN fact_products AS f
--     ON s.product_id = f.product_id;

-- -- Quest 2.2 — Conditional Aggregation
-- SELECT
--     MAX(last_successful_batch_id) FILTER (
--         WHERE pipeline_name = 'orders_pipeline'
--     ) AS orders_checkpoint,
--     MAX(last_successful_batch_id) FILTER (
--         WHERE pipeline_name = 'products_pipeline'
--     ) AS products_checkpoint,
--     COUNT(*) AS total_pipelines,
--     COUNT(*) FILTER (
--         WHERE last_successful_batch_id > 5
--     ) AS advanced_pipelines
-- FROM pipeline_state;

-- -- Quest 4.2 — Positive Integration Test
-- SELECT order_id, amount
-- FROM day102_fact_orders
-- WHERE order_id IN (1004, 1007, 1012)
-- ORDER BY order_id;

-- -- SQL Reinforcement — Quest 1
-- SELECT
--     so.order_id,
--     so.amount AS staging_amount,
--     fo.amount AS fact_amount,
--     so.amount - fo.amount AS amount_difference,
--     CASE
--         WHEN fo.order_id IS NULL THEN 'NEW'
--         WHEN so.amount IS DISTINCT FROM fo.amount THEN 'CHANGED'
--         ELSE 'UNCHANGED'
--     END AS order_status
-- FROM day102_staging_orders AS so
-- LEFT JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id
-- ORDER BY so.order_id;

-- SQL Reinforcement — Quest 2
SELECT
    COALESCE(so.order_id, fo.order_id) AS order_id,
    so.amount AS staging_amount,
    fo.amount AS fact_amount,
    CASE
        WHEN fo.order_id IS NULL THEN 'NEW'
        WHEN so.order_id IS NULL THEN 'FACT_ONLY'
        WHEN so.amount IS DISTINCT FROM fo.amount THEN 'CHANGED'
        WHEN so.amount = fo.amount THEN 'UNCHANGED'
    END as order_status
FROM day102_fact_orders AS fo
FULL OUTER JOIN day102_staging_orders AS so
    ON fo.order_id = so.order_id
ORDER BY order_id;