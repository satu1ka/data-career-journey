SELECT amount
FROM day102_fact_orders
WHERE order_id = 1004;

SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_id = 9999) AS missing_order,
    MAX(amount) FILTER (WHERE order_id = 1004) AS original_amount
FROM day102_fact_orders;

SELECT order_id, amount
FROM day102_fact_orders
WHERE order_id IN (1004, 1007)
ORDER BY order_id;