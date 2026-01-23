USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

-- Create Customers_clean table
CREATE OR REPLACE TABLE SILVER.CUSTOMERS_CLEAN (
  customer_id STRING,
  customer_unique_id STRING,
  customer_zip_code_prefix NUMBER(10,0),
  customer_city STRING,
  customer_state STRING,
  customer_city_norm STRING,
  customer_state_norm STRING,
  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);

-- PREVIEW

WITH cleaned AS (
  SELECT
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
    TRY_TO_NUMBER(NULLIF(TRIM(customer_zip_code_prefix), '')) AS customer_zip_code_prefix,
    NULLIF(TRIM(customer_city), '') AS customer_city,
    NULLIF(TRIM(customer_state), '') AS customer_state,
    UPPER(NULLIF(TRIM(customer_city), ''))  AS customer_city_norm,
    UPPER(NULLIF(TRIM(customer_state), '')) AS customer_state_norm,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.CUSTOMERS
  WHERE NULLIF(TRIM(customer_id), '') IS NOT NULL
)

SELECT *
FROM cleaned
LIMIT 10;


-- Load 

TRUNCATE TABLE SILVER.CUSTOMERS_CLEAN;
INSERT INTO SILVER.CUSTOMERS_CLEAN (
  customer_id,
  customer_unique_id,
  customer_zip_code_prefix,
  customer_city,
  customer_state,
  customer_city_norm,
  customer_state_norm,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(customer_unique_id), '') AS customer_unique_id,
    TRY_TO_NUMBER(NULLIF(TRIM(customer_zip_code_prefix), '')) AS customer_zip_code_prefix,
    NULLIF(TRIM(customer_city), '') AS customer_city,
    NULLIF(TRIM(customer_state), '') AS customer_state,
    UPPER(NULLIF(TRIM(customer_city), ''))  AS customer_city_norm,
    UPPER(NULLIF(TRIM(customer_state), '')) AS customer_state_norm,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.CUSTOMERS
  WHERE NULLIF(TRIM(customer_id), '') IS NOT NULL
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM cleaned
)
SELECT
  customer_id,
  customer_unique_id,
  customer_zip_code_prefix,
  customer_city,
  customer_state,
  customer_city_norm,
  customer_state_norm,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;


SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT customer_id) AS distinct_customer_ids
FROM SILVER.CUSTOMERS_CLEAN;