BEGIN;

DELETE FROM day102_staging_orders;

INSERT INTO day102_staging_orders
VALUES
    (1004, 2000),
    (1009, 900),
    (1010, 450),
    (1011, 700);

COMMIT;