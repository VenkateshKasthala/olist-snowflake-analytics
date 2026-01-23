USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE SILVER.REVIEWS_CLEAN (
  review_id STRING,
  order_id STRING,
  -- TYPECASTING
  review_score NUMBER(38,0),
  review_comment_title STRING,
  review_comment_message STRING,
  review_creation_dt DATE,
  review_answer_ts TIMESTAMP_NTZ,
  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);


-- PREVIEW 

WITH cleaned AS (
  SELECT
    NULLIF(TRIM(review_id), '') AS review_id,
    NULLIF(TRIM(order_id), '')  AS order_id,
    TRY_TO_NUMBER(NULLIF(TRIM(review_score), '')) AS review_score,
    NULLIF(TRIM(review_comment_title), '')   AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,
    TRY_TO_DATE(NULLIF(TRIM(review_creation_date), '')) AS review_creation_dt,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(review_answer_timestamp), '')) AS review_answer_ts,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.REVIEWS
  WHERE NULLIF(TRIM(review_id), '') IS NOT NULL
)

SELECT *
FROM cleaned
LIMIT 10;

-- LOAD 

INSERT INTO SILVER.REVIEWS_CLEAN (
  review_id,
  order_id,
  review_score,
  review_comment_title,
  review_comment_message,
  review_creation_dt,
  review_answer_ts,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(review_id), '') AS review_id,
    NULLIF(TRIM(order_id), '')  AS order_id,

    TRY_TO_NUMBER(NULLIF(TRIM(review_score), '')) AS review_score,

    NULLIF(TRIM(review_comment_title), '')   AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,

    TRY_TO_DATE(NULLIF(TRIM(review_creation_date), '')) AS review_creation_dt,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(review_answer_timestamp), '')) AS review_answer_ts,

    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.REVIEWS
  WHERE NULLIF(TRIM(review_id), '') IS NOT NULL
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY review_id
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM cleaned
)
SELECT
  review_id,
  order_id,
  review_score,
  review_comment_title,
  review_comment_message,
  review_creation_dt,
  review_answer_ts,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;


-- Validation
SELECT COUNT(*) AS silver_reviews_clean_count
FROM SILVER.REVIEWS_CLEAN;


SELECT COUNT(*) AS null_order_id_reviews
FROM SILVER.REVIEWS_CLEAN
WHERE order_id IS NULL;