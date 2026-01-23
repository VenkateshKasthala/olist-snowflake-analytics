-- CREATE SILVER.PRODUCTS_CLEAN

USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE SILVER.PRODUCTS_CLEAN (
  product_id STRING,
  product_category_name STRING,
  product_category_name_english STRING,
  product_name_length NUMBER(38,0),
  product_description_length NUMBER(38,0),
  product_photos_qty NUMBER(38,0),
  product_weight_g NUMBER(38,0),
  product_length_cm NUMBER(38,0),
  product_height_cm NUMBER(38,0),
  product_width_cm NUMBER(38,0),
  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);


-- PREVIEW

WITH cleaned AS (
  SELECT
    NULLIF(TRIM(p.product_id), '') AS product_id,
    NULLIF(TRIM(p.product_category_name), '') AS product_category_name,
    -- TYPECASTING
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_name_lenght), '')) AS product_name_length,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_description_lenght), '')) AS product_description_length,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_photos_qty), '')) AS product_photos_qty,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_weight_g), '')) AS product_weight_g,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_length_cm), '')) AS product_length_cm,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_height_cm), '')) AS product_height_cm,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_width_cm), '')) AS product_width_cm,
    p.load_ts     AS bronze_load_ts,
    p.batch_id    AS bronze_batch_id,
    p.source_file AS bronze_source_file
  FROM BRONZE.PRODUCTS p
  WHERE NULLIF(TRIM(p.product_id), '') IS NOT NULL
)

SELECT
  c.product_id,
  c.product_category_name,
  t.product_category_name_english,
  c.product_name_length,
  c.product_description_length,
  c.product_photos_qty,
  c.product_weight_g,
  c.product_length_cm,
  c.product_height_cm,
  c.product_width_cm,
  c.bronze_load_ts,
  c.bronze_batch_id,
  c.bronze_source_file
FROM cleaned c
LEFT JOIN BRONZE.CATEGORY_TRANSLATION t
  ON c.product_category_name = t.product_category_name
LIMIT 10;


-- LOAD

INSERT INTO SILVER.PRODUCTS_CLEAN (
  product_id,
  product_category_name,
  product_category_name_english,
  product_name_length,
  product_description_length,
  product_photos_qty,
  product_weight_g,
  product_length_cm,
  product_height_cm,
  product_width_cm,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(p.product_id), '') AS product_id,
    NULLIF(TRIM(p.product_category_name), '') AS product_category_name,

    -- type casting (dataset has "lenght" typo)
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_name_lenght), '')) AS product_name_length,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_description_lenght), '')) AS product_description_length,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_photos_qty), '')) AS product_photos_qty,

    TRY_TO_NUMBER(NULLIF(TRIM(p.product_weight_g), '')) AS product_weight_g,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_length_cm), '')) AS product_length_cm,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_height_cm), '')) AS product_height_cm,
    TRY_TO_NUMBER(NULLIF(TRIM(p.product_width_cm), '')) AS product_width_cm,

    p.load_ts     AS bronze_load_ts,
    p.batch_id    AS bronze_batch_id,
    p.source_file AS bronze_source_file
  FROM BRONZE.PRODUCTS p
  WHERE NULLIF(TRIM(p.product_id), '') IS NOT NULL
),
enriched AS (
  SELECT
    c.*,
    NULLIF(TRIM(t.product_category_name_english), '') AS product_category_name_english
  FROM cleaned c
  LEFT JOIN BRONZE.CATEGORY_TRANSLATION t
    ON c.product_category_name = NULLIF(TRIM(t.product_category_name), '')
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY product_id
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM enriched
)
SELECT
  product_id,
  product_category_name,
  product_category_name_english,
  product_name_length,
  product_description_length,
  product_photos_qty,
  product_weight_g,
  product_length_cm,
  product_height_cm,
  product_width_cm,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;



SELECT COUNT(*) AS products_count
FROM SILVER.PRODUCTS_CLEAN;

SELECT COUNT(*) AS null_product_id_in_products
FROM SILVER.PRODUCTS_CLEAN
WHERE product_id IS NULL;

