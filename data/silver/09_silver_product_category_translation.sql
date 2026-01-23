USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE SILVER.CATEGORY_TRANSLATION (
  product_category_name STRING,
  product_category_name_english STRING,

  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);


WITH cleaned AS (
  SELECT
    NULLIF(TRIM(product_category_name), '') AS product_category_name,
    NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.CATEGORY_TRANSLATION
  WHERE NULLIF(TRIM(product_category_name), '') IS NOT NULL
)
SELECT *
FROM cleaned
LIMIT 50;

-- LOAD
TRUNCATE TABLE SILVER.CATEGORY_TRANSLATION;

INSERT INTO SILVER.CATEGORY_TRANSLATION (
  product_category_name,
  product_category_name_english,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(product_category_name), '') AS product_category_name,
    NULLIF(TRIM(product_category_name_english), '') AS product_category_name_english,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.CATEGORY_TRANSLATION
  WHERE NULLIF(TRIM(product_category_name), '') IS NOT NULL
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY product_category_name
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM cleaned
)
SELECT
  product_category_name,
  product_category_name_english,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;


SELECT COUNT(*) AS silver_category_translation_count
FROM SILVER.CATEGORY_TRANSLATION;

SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT product_category_name) AS distinct_categories
FROM SILVER.CATEGORY_TRANSLATION;
