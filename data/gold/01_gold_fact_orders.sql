USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA GOLD;

-- CREATE ORDERS.FACT TABLE
CREATE OR REPLACE TABLE GOLD.FACT_ORDERS (
  order_id STRING,
  customer_id STRING,
  customer_unique_id STRING,
  order_status STRING,

  order_purchase_ts TIMESTAMP_NTZ,
  purchase_date DATE,
  order_delivered_customer_ts TIMESTAMP_NTZ,
  delivery_days NUMBER(10,2),

  -- PAYMENTS (aggregated per order)
  payment_count NUMBER(38,0),
  total_payment_value NUMBER(12,2),

  -- Reviews (aggregated per order)
  has_review BOOLEAN,
  review_score NUMBER(38,0),
  review_comment_present BOOLEAN,

  -- Customer Location
  customer_state_norm STRING,
  customer_city_norm STRING,

  -- LINEAGE (helps in debugging)
  max_bronze_load_ts TIMESTAMP_NTZ
);



-- Preview

WITH base_orders AS (
  SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_ts,
    purchase_date,
    order_delivered_customer_ts,
    delivery_days,
    bronze_load_ts
  FROM SILVER.ORDERS_CLEAN
),

customers AS (
  SELECT
    customer_id,
    customer_unique_id,
    customer_city_norm,
    customer_state_norm
  FROM SILVER.CUSTOMERS_CLEAN
),

payments_agg AS (
  SELECT
    order_id,
    COUNT(*) AS payment_count,
    SUM(payment_value) AS total_payment_value
  FROM SILVER.PAYMENTS_CLEAN
  GROUP BY order_id
),

reviews_ranked AS (
  SELECT
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_answer_ts,
    bronze_load_ts,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY review_answer_ts DESC NULLS LAST, bronze_load_ts DESC
    ) AS rn
  FROM SILVER.REVIEWS_CLEAN
  WHERE order_id IS NOT NULL
),

reviews_one AS (
  SELECT
    order_id,
    review_score,
    IFF(review_score IS NOT NULL, TRUE, FALSE) AS has_review,
    IFF(
      NULLIF(TRIM(review_comment_title), '') IS NOT NULL
      OR NULLIF(TRIM(review_comment_message), '') IS NOT NULL,
      TRUE,
      FALSE
    ) AS review_comment_present
  FROM reviews_ranked
  WHERE rn = 1
)

SELECT
  base_orders.order_id,

  base_orders.customer_id,
  customers.customer_unique_id,

  base_orders.order_status,
  base_orders.order_purchase_ts,
  base_orders.purchase_date,
  base_orders.order_delivered_customer_ts,
  base_orders.delivery_days,

  COALESCE(payments_agg.payment_count, 0) AS payment_count,
  COALESCE(payments_agg.total_payment_value, 0) AS total_payment_value,

  COALESCE(reviews_one.has_review, FALSE) AS has_review,
  reviews_one.review_score,
  COALESCE(reviews_one.review_comment_present, FALSE) AS review_comment_present,

  customers.customer_state_norm,
  customers.customer_city_norm,

  base_orders.bronze_load_ts AS max_bronze_load_ts

FROM base_orders
LEFT JOIN customers
  ON base_orders.customer_id = customers.customer_id
LEFT JOIN payments_agg
  ON base_orders.order_id = payments_agg.order_id
LEFT JOIN reviews_one
  ON base_orders.order_id = reviews_one.order_id
LIMIT 20;



-- INSERT

TRUNCATE TABLE GOLD.FACT_ORDERS;


INSERT INTO GOLD.FACT_ORDERS (
  order_id,
  customer_id,
  customer_unique_id,
  order_status,
  order_purchase_ts,
  purchase_date,
  order_delivered_customer_ts,
  delivery_days,
  payment_count,
  total_payment_value,
  has_review,
  review_score,
  review_comment_present,
  customer_state_norm,
  customer_city_norm,
  max_bronze_load_ts
)
WITH base_orders AS (
  SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_ts,
    purchase_date,
    order_delivered_customer_ts,
    delivery_days,
    bronze_load_ts
  FROM SILVER.ORDERS_CLEAN
),

customers AS (
  SELECT
    customer_id,
    customer_unique_id,
    customer_city_norm,
    customer_state_norm
  FROM SILVER.CUSTOMERS_CLEAN
),

payments_agg AS (
  SELECT
    order_id,
    COUNT(*) AS payment_count,
    SUM(payment_value) AS total_payment_value
  FROM SILVER.PAYMENTS_CLEAN
  GROUP BY order_id
),

reviews_ranked AS (
  SELECT
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_answer_ts,
    bronze_load_ts,
    ROW_NUMBER() OVER (
      PARTITION BY order_id
      ORDER BY review_answer_ts DESC NULLS LAST, bronze_load_ts DESC
    ) AS rn
  FROM SILVER.REVIEWS_CLEAN
  WHERE order_id IS NOT NULL
),

reviews_one AS (
  SELECT
    order_id,
    review_score,
    IFF(review_score IS NOT NULL, TRUE, FALSE) AS has_review,
    IFF(
      NULLIF(TRIM(review_comment_title), '') IS NOT NULL
      OR NULLIF(TRIM(review_comment_message), '') IS NOT NULL,
      TRUE,
      FALSE
    ) AS review_comment_present
  FROM reviews_ranked
  WHERE rn = 1
)

SELECT
  base_orders.order_id,

  base_orders.customer_id,
  customers.customer_unique_id,

  base_orders.order_status,
  base_orders.order_purchase_ts,
  base_orders.purchase_date,
  base_orders.order_delivered_customer_ts,
  base_orders.delivery_days,

  COALESCE(payments_agg.payment_count, 0) AS payment_count,
  COALESCE(payments_agg.total_payment_value, 0) AS total_payment_value,

  COALESCE(reviews_one.has_review, FALSE) AS has_review,
  reviews_one.review_score,
  COALESCE(reviews_one.review_comment_present, FALSE) AS review_comment_present,

  customers.customer_state_norm,
  customers.customer_city_norm,

  base_orders.bronze_load_ts AS max_bronze_load_ts

FROM base_orders
LEFT JOIN customers
  ON base_orders.customer_id = customers.customer_id
LEFT JOIN payments_agg
  ON base_orders.order_id = payments_agg.order_id
LEFT JOIN reviews_one
  ON base_orders.order_id = reviews_one.order_id;



SELECT COUNT(*) AS fact_orders_count
FROM GOLD.FACT_ORDERS;

SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT order_id) AS distinct_order_ids
FROM GOLD.FACT_ORDERS;

SELECT * FROM FACT_ORDERS;


SELECT COUNT(*) AS fact_orders_count
FROM FACT_ORDERS;

SELECT SUM(TOTAL_PAYMENT_VALUE) FROM FACT_ORDERS;

SELECT COUNT(DISTINCT CUSTOMER_ID) FROM FACT_ORDERS; 


SELECT AVG(TOTAL_PAYMENT_VALUE) FROM FACT_ORDERS;


SELECT 
    (COUNT(CASE WHEN HAS_REVIEW = TRUE THEN 1 END) * 100.0 / COUNT(*)) AS review_percentage
FROM FACT_ORDERS;


SELECT COUNT(*) 
    FROM FACT_ORDERS
    WHERE HAS_REVIEW = TRUE;


SELECT AVG(DELIVERY_DAYS)
    FROM FACT_ORDERS;


SELECT PURCHASE_DATE,
    COUNT(ORDER_ID)
    FROM FACT_ORDERS
    GROUP BY PURCHASE_DATE
    ORDER BY PURCHASE_DATE;

SELECT PURCHASE_DATE,
    SUM(TOTAL_PAYMENT_VALUE)
    FROM FACT_ORDERS
    GROUP BY PURCHASE_DATE
    ORDER BY PURCHASE_DATE;