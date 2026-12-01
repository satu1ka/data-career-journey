-- INSERT INTO day102_staging_orders (order_id, amount)
-- VALUES (1007, 1200);

UPDATE day102_staging_orders
SET amount = 1500
WHERE order_id = 1004;

INSERT INTO day102_staging_orders (order_id, amount)
VALUES (1008, 750);

CREATE TABLE day103_pipeline_state (
    pipeline_name TEXT PRIMARY KEY,
    last_successful_batch_id INTEGER NOT NULL
        CHECK (last_successful_batch_id >= 0)
);

INSERT INTO day103_pipeline_state
VALUES ('orders_pipeline', 2);

DELETE FROM day102_staging_orders;

INSERT INTO day102_staging_orders
VALUES
    (1004, 1700),
    (1008, 750),
    (1009, 900);

COMMIT;

BEGIN;

DELETE FROM day102_staging_orders;

INSERT INTO day102_staging_orders
VALUES
    (1004, 1800),
    (1009, 900),
    (1010, 450);

COMMIT;