BEGIN;

CREATE TABLE day105_pipeline_state_test
(LIKE day103_pipeline_state INCLUDING ALL);

INSERT INTO day105_pipeline_state_test
SELECT *
FROM day103_pipeline_state
WHERE pipeline_name = 'orders_pipeline';

COMMIT;