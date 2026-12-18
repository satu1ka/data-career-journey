-- SELECT
--     order_id,
--     amount
-- FROM day102_fact_orders
-- WHERE order_id IN (1004, 1007, 1012);

-- Quest 3 — Friday Database Baseline
SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) FILTER (
        WHERE amount is NULL
    ) AS null_amounts,
    COUNT(*) FILTER (
        WHERE amount <= 0
    ) AS invalid_amounts
FROM day102_fact_orders;

SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'day102_fact_orders'
ORDER BY ordinal_position;

SELECT
    constraint_name,
    constraint_type,
    table_name
FROM information_schema.table_constraints
WHERE table_name = 'day102_fact_orders'
    AND constraint_type = 'PRIMARY KEY';

SELECT
    constraint_name,
    column_name
FROM information_schema.key_column_usage
WHERE table_name = 'day102_fact_orders'
    AND constraint_name = 'day102_fact_orders_pkey';

SELECT 
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_name ILIKE '%state%' 
    OR table_name ILIKE '%checkpoint%';

SELECT *
FROM public.day103_pipeline_state;

SELECT *
FROM public.pipeline_state_day95;