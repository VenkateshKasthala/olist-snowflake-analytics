USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;


-- CREATE SILVER.ORDERS_CLEAN

CREATE OR REPLACE TABLE SILVER.ORDERS_CLEAN (
  order_id STRING,
  customer_id STRING,
  order_status STRING,
  -- CONVERT THE DATA TYPE FROM BRONZE STRING  TO TIMESTAMP
  order_purchase_ts TIMESTAMP_NTZ,
  order_approved_ts TIMESTAMP_NTZ,
  order_delivered_carrier_ts TIMESTAMP_NTZ,
  order_delivered_customer_ts TIMESTAMP_NTZ,
  -- DATE TYPE
  order_estimated_delivery_dt DATE,
  purchase_date DATE,
  delivery_days NUMBER(10,2),
  bronze_load_ts TIMESTAMP_NTZ,
  bronze_batch_id STRING,
  bronze_source_file STRING
);

-- PREVIEW BEFORE INSERTING 

SELECT
  NULLIF(TRIM(order_id), '')        AS order_id,
  NULLIF(TRIM(customer_id), '')     AS customer_id,

  -- STANDARDIZATION 
  LOWER(NULLIF(TRIM(order_status), '')) AS order_status,
  TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_purchase_timestamp), ''))        AS order_purchase_ts,
  TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_approved_at), ''))              AS order_approved_ts,
  TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_delivered_carrier_date), ''))   AS order_delivered_carrier_ts,
  TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_delivered_customer_date), ''))  AS order_delivered_customer_ts,
  TRY_TO_DATE(NULLIF(TRIM(order_estimated_delivery_date), '')) AS order_estimated_delivery_dt,

  -- DERIVED COLUMNS
  CAST(
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_purchase_timestamp), ''))
    AS DATE
  ) AS purchase_date,

  CASE
    WHEN TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_purchase_timestamp), '')) IS NOT NULL
     AND TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_delivered_customer_date), '')) IS NOT NULL
    THEN DATEDIFF(
           'second',
           TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_purchase_timestamp), '')),
           TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_delivered_customer_date), ''))
         ) / 86400.0
    ELSE NULL
  END AS delivery_days,
  load_ts     AS bronze_load_ts,
  batch_id    AS bronze_batch_id,
  source_file AS bronze_source_file

FROM BRONZE.ORDERS
LIMIT 10;



-- LOAD SILVER.ORDERS_CLEAN 

INSERT INTO SILVER.ORDERS_CLEAN (
  order_id,
  customer_id,
  order_status,
  order_purchase_ts,
  order_approved_ts,
  order_delivered_carrier_ts,
  order_delivered_customer_ts,
  order_estimated_delivery_dt,
  purchase_date,
  delivery_days,
  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
)
WITH cleaned AS (
  SELECT
    NULLIF(TRIM(order_id), '') AS order_id,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    LOWER(NULLIF(TRIM(order_status), '')) AS order_status,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_purchase_timestamp), '')) AS order_purchase_ts,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_approved_at), '')) AS order_approved_ts,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_delivered_carrier_date), '')) AS order_delivered_carrier_ts,
    TRY_TO_TIMESTAMP_NTZ(NULLIF(TRIM(order_delivered_customer_date), '')) AS order_delivered_customer_ts,
    TRY_TO_DATE(NULLIF(TRIM(order_estimated_delivery_date), '')) AS order_estimated_delivery_dt,
    load_ts     AS bronze_load_ts,
    batch_id    AS bronze_batch_id,
    source_file AS bronze_source_file
  FROM BRONZE.ORDERS
),
dedup AS (
  SELECT
    *,
    ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY bronze_load_ts DESC) AS rn
  FROM cleaned
  WHERE order_id IS NOT NULL
)
SELECT
  order_id,
  customer_id,
  order_status,
  order_purchase_ts,
  order_approved_ts,
  order_delivered_carrier_ts,
  order_delivered_customer_ts,
  order_estimated_delivery_dt,
  CAST(order_purchase_ts AS DATE) AS purchase_date,
  CASE
    WHEN order_purchase_ts IS NOT NULL AND order_delivered_customer_ts IS NOT NULL
      THEN DATEDIFF('second', order_purchase_ts, order_delivered_customer_ts) / 86400.0
    ELSE NULL
  END AS delivery_days,

  bronze_load_ts,
  bronze_batch_id,
  bronze_source_file
FROM dedup
WHERE rn = 1;


SELECT COUNT(*) AS silver_orders_clean_count
FROM SILVER.ORDERS_CLEAN;




SELECT * FROM SILVER.ORDERS_CLEAN;