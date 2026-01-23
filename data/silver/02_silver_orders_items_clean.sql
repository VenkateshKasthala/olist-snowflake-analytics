-- CREATE SILVER.ORDER_ITEMS_CLEAN

USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE SILVER.ORDER_ITEMS_CLEAN (
  order_id STRING,
  order_item_id NUMBER(38,0),
  product_id STRING,
  seller_id STRING,

  -- TYPECASTING
  shipping_limit_ts TIMESTAMP_NTZ,
  price NUMBER(12,2),
  freight_value NUMBER(12,2),

  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);


-- PREVIEW
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    TRY_TO_NUMBER(NULLIF(TRIM(order_item_id), '')) AS order_item_id,
    NULLIF(TRIM(product_id), '') AS product_id,
    NULLIF(TRIM(seller_id), '') AS seller_id,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(shipping_limit_date), '')) AS shipping_limit_ts,
    TRY_TO_NUMBER(NULLIF(TRIM(price), '')) AS price,
    TRY_TO_NUMBER(NULLIF(TRIM(freight_value), '')) AS freight_value,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.ORDER_ITEMS
  WHERE NULLIF(TRIM(order_id), '') IS NOT NULL
)
SELECT *
FROM cleaned
LIMIT 10;


CREATE OR REPLACE VIEW SILVER.V_ORDER_ITEMS_CLEANED AS
SELECT
  NULLIF(TRIM(order_id), '') AS order_id,
  TRY_TO_NUMBER(NULLIF(TRIM(order_item_id), '')) AS order_item_id,
  NULLIF(TRIM(product_id), '') AS product_id,
  NULLIF(TRIM(seller_id), '') AS seller_id,
  TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(shipping_limit_date), '')) AS shipping_limit_ts,
  TRY_TO_NUMBER(NULLIF(TRIM(price), '')) AS price,
  TRY_TO_NUMBER(NULLIF(TRIM(freight_value), '')) AS freight_value,
  load_ts     AS bronze_load_ts,
  batch_id    AS bronze_batch_id,
  source_file AS bronze_source_file
FROM BRONZE.ORDER_ITEMS
WHERE NULLIF(TRIM(order_id), '') IS NOT NULL
  AND NULLIF(TRIM(order_item_id), '') IS NOT NULL;

-- LOAD
TRUNCATE TABLE SILVER.ORDER_ITEMS_CLEAN;-- THIS STATEMENT MAKES RE-RUNS IDEMPOTENT

INSERT INTO SILVER.ORDER_ITEMS_CLEAN (
  order_id, order_item_id, product_id, seller_id,
  shipping_limit_ts, price, freight_value,
  bronze_load_ts, bronze_batch_id, bronze_source_file
)
WITH dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY order_id, order_item_id
      ORDER BY bronze_load_ts DESC
    ) AS rn
  FROM SILVER.V_ORDER_ITEMS_CLEANED
)
SELECT
  order_id, order_item_id, product_id, seller_id,
  shipping_limit_ts, price, freight_value,
  bronze_load_ts, bronze_batch_id, bronze_source_file
FROM dedup
WHERE rn = 1;




