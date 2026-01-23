-- Create SILVER.SELLERS_CLEAN

USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE SILVER.SELLERS_CLEAN (
  seller_id STRING,
  seller_zip_code_prefix NUMBER(10,0),
  seller_city STRING,
  seller_state STRING,
  seller_city_norm STRING,
  seller_state_norm STRING,
  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);


-- Preview

WITH cleaned AS (
  SELECT
    NULLIF(TRIM(seller_id), '') AS seller_id,
    TRY_TO_NUMBER(NULLIF(TRIM(seller_zip_code_prefix), '')) AS seller_zip_code_prefix,
    NULLIF(TRIM(seller_city), '') AS seller_city,
    NULLIF(TRIM(seller_state), '') AS seller_state,
    UPPER(NULLIF(TRIM(seller_city), ''))  AS seller_city_norm,
    UPPER(NULLIF(TRIM(seller_state), '')) AS seller_state_norm,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.SELLERS
  WHERE NULLIF(TRIM(seller_id), '') IS NOT NULL
)

SELECT *
FROM cleaned
LIMIT 10;

-- Load
INSERT INTO SILVER.SELLERS_CLEAN (
  seller_id,
  seller_zip_code_prefix,
  seller_city,
  seller_state,
  seller_city_norm,
  seller_state_norm,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(seller_id), '') AS seller_id,
    TRY_TO_NUMBER(NULLIF(TRIM(seller_zip_code_prefix), '')) AS seller_zip_code_prefix,
    NULLIF(TRIM(seller_city), '') AS seller_city,
    NULLIF(TRIM(seller_state), '') AS seller_state,
    UPPER(NULLIF(TRIM(seller_city), ''))  AS seller_city_norm,
    UPPER(NULLIF(TRIM(seller_state), '')) AS seller_state_norm,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.SELLERS
  WHERE NULLIF(TRIM(seller_id), '') IS NOT NULL
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY seller_id
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM cleaned
)
SELECT
  seller_id,
  seller_zip_code_prefix,
  seller_city,
  seller_state,
  seller_city_norm,
  seller_state_norm,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;


SELECT COUNT(*) AS silver_sellers_clean_count
FROM SILVER.SELLERS_CLEAN;