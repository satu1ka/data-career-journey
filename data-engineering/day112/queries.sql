-- SELECT
--     COUNT(COALESCE(so.order_id, fo.order_id)) AS total_orders,
--     COUNT(so.order_id) AS staging_orders,
--     COUNT(fo.order_id) AS fact_orders,
--     COUNT(so.order_id) FILTER (
--         WHERE fo.order_id IS NULL
--     ) AS new_orders,
--     COUNT(fo.order_id) FILTER (
--         WHERE so.order_id IS NULL
--     ) AS fact_only_orders,
--     COUNT(*) FILTER (
--         WHERE so.amount IS DISTINCT FROM fo.amount
--             AND fo.order_id IS NOT NULL 
--             AND so.order_id IS NOT NULL
--     ) AS changed_orders,
--     COUNT(*) FILTER (
--         WHERE so.amount = fo.amount
--     ) AS unchanged_orders,
--     COUNT(so.order_id) FILTER (
--         WHERE fo.order_id IS NULL
--     )
--     +
--     COUNT(*) FILTER (
--         WHERE so.amount IS DISTINCT FROM fo.amount
--             AND fo.order_id IS NOT NULL 
--             AND so.order_id IS NOT NULL
--     ) AS total_issues
-- FROM day102_staging_orders AS so
-- FULL OUTER JOIN day102_fact_orders AS fo
--     ON so.order_id = fo.order_id;

SELECT order_id, amount
FROM day102_fact_orders
WHERE order_id IN (1004, 1007)
ORDER BY order_id;

SELECT order_id, amount
FROM day102_fact_orders
WHERE order_id IN (1004, 1007, 1012)
ORDER BY order_id;