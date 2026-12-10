-- Transaction pipeline baseline: 2026-12-10 (after DE Day 108)
-- Purpose: reproduce the three training tables on a second computer.
-- Run ONLY in a database where these tables do not exist.
-- No DROP, TRUNCATE, or overwrite. Any error prevents this transaction
-- from committing. With psql, use -v ON_ERROR_STOP=1.
-- Schema is based on the original Day 102 and Day 103 setup definitions.
-- Data is based on the SELECT results confirmed on 2026-12-10.

BEGIN;

-- Grain: one loaded order per order_id (primary key).
CREATE TABLE public.day102_fact_orders (
    order_id INTEGER PRIMARY KEY,
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0)
);

INSERT INTO public.day102_fact_orders (order_id, amount)
VALUES
    (1001, 500.00),
    (1002, 300.00),
    (1003, 200.00),
    (1004, 2400.00),
    (1005, 600.00),
    (1006, 800.00),
    (1007, 1200.00),
    (1008, 750.00),
    (1009, 900.00),
    (1010, 450.00),
    (1011, 850.00),
    (1012, 650.00),
    (1013, 950.00),
    (1014, 800.00),
    (1015, 1500.00);

-- Grain: one order per order_id in the current input batch (Batch 7).
CREATE TABLE public.day102_staging_orders (
    order_id INTEGER PRIMARY KEY,
    amount NUMERIC(12,2) NOT NULL CHECK (amount > 0)
);

INSERT INTO public.day102_staging_orders (order_id, amount)
VALUES
    (1004, 2400.00),
    (1007, 1200.00),
    (1012, 650.00),
    (1014, 800.00),
    (1015, 1500.00);

-- Grain: one checkpoint per pipeline_name (primary key).
CREATE TABLE public.day103_pipeline_state (
    pipeline_name TEXT PRIMARY KEY,
    last_successful_batch_id INTEGER NOT NULL
        CHECK (last_successful_batch_id >= 0)
);

INSERT INTO public.day103_pipeline_state
    (pipeline_name, last_successful_batch_id)
VALUES ('orders_pipeline', 7);

-- Baseline integrity gate: fail before COMMIT if expectations differ.
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM public.day102_fact_orders) <> 15
       OR (SELECT SUM(amount) FROM public.day102_fact_orders)
          IS DISTINCT FROM 12850.00
       OR (SELECT COUNT(*) FROM public.day102_staging_orders) <> 5
       OR (SELECT SUM(amount) FROM public.day102_staging_orders)
          IS DISTINCT FROM 6550.00
       OR EXISTS (
           SELECT 1
           FROM public.day102_staging_orders AS s
           LEFT JOIN public.day102_fact_orders AS f USING (order_id)
           WHERE f.order_id IS NULL OR f.amount IS DISTINCT FROM s.amount
       )
       OR (SELECT COUNT(*) FROM public.day103_pipeline_state) <> 1
       OR NOT EXISTS (
           SELECT 1 FROM public.day103_pipeline_state
           WHERE pipeline_name = 'orders_pipeline'
             AND last_successful_batch_id = 7
       ) THEN
        RAISE EXCEPTION 'Transaction pipeline baseline validation failed';
    END IF;
END;
$$;

COMMIT;

-- Read-only verification after successful restore.
SELECT COUNT(*) AS fact_rows, SUM(amount) AS fact_amount
FROM public.day102_fact_orders;

SELECT COUNT(*) AS staging_rows, SUM(amount) AS staging_amount
FROM public.day102_staging_orders;

SELECT pipeline_name, last_successful_batch_id
FROM public.day103_pipeline_state;
