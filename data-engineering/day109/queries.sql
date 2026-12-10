SELECT order_id, amount
FROM day102_fact_orders
WHERE order_id IN (1004, 1007, 1012)
ORDER BY order_id;