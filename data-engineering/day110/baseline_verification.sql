SELECT 
    COUNT(*) AS fact_row_count,
    SUM(amount) AS fact_total_amount
FROM day102_fact_orders;

SELECT 
    COUNT(so.order_id) AS staging_row_count,
    SUM(so.amount) AS staging_total_amount,
    COUNT(*) FILTER (
        WHERE fo.order_id IS NULL
            OR fo.amount IS DISTINCT FROM so.amount
    ) AS missmatched_orders
FROM day102_staging_orders AS so
LEFT JOIN day102_fact_orders AS fo
    ON so.order_id = fo.order_id;

SELECT
    MAX(last_successful_batch_id) FILTER (
        WHERE pipeline_name = 'orders_pipeline'
    ) AS pipeline_checkpoint,
    COUNT(*) AS pipeline_state_row_count
FROM day103_pipeline_state;


