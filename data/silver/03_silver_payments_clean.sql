-- Create SILVER.PAYMENTS_CLEAN

USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;


CREATE OR REPLACE TABLE SILVER.PAYMENTS_CLEAN (
  order_id STRING,
  payment_sequential NUMBER(38,0),
  payment_type STRING,
  payment_installments NUMBER(38,0),
  payment_value NUMBER(12,2),
  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);


-- Preview

WITH cleaned AS (
  SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    TRY_TO_NUMBER(NULLIF(TRIM(payment_sequential), '')) AS payment_sequential,
    LOWER(NULLIF(TRIM(payment_type), '')) AS payment_type,
    TRY_TO_NUMBER(NULLIF(TRIM(payment_installments), '')) AS payment_installments,
    TRY_TO_NUMBER(NULLIF(TRIM(payment_value), '')) AS payment_value,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.PAYMENTS
  WHERE NULLIF(TRIM(order_id), '') IS NOT NULL
    AND NULLIF(TRIM(payment_sequential), '') IS NOT NULL
)

SELECT *
FROM cleaned
LIMIT 100;


-- LOAD 
TRUNCATE TABLE SILVER.PAYMENTS_CLEAN;

INSERT INTO SILVER.PAYMENTS_CLEAN (
  order_id,
  payment_sequential,
  payment_type,
  payment_installments,
  payment_value,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    TRY_TO_NUMBER(NULLIF(TRIM(payment_sequential), '')) AS payment_sequential,
    LOWER(NULLIF(TRIM(payment_type), '')) AS payment_type,
    TRY_TO_NUMBER(NULLIF(TRIM(payment_installments), '')) AS payment_installments,
    TRY_TO_NUMBER(NULLIF(TRIM(payment_value), '')) AS payment_value,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.PAYMENTS
  WHERE NULLIF(TRIM(order_id), '') IS NOT NULL
    AND NULLIF(TRIM(payment_sequential), '') IS NOT NULL
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id, payment_sequential
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM cleaned
)
SELECT
  order_id,
  payment_sequential,
  payment_type,
  payment_installments,
  payment_value,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;



SELECT COUNT(*) AS silver_payments_clean_count
FROM SILVER.PAYMENTS_CLEAN;

