USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA GOLD;

-- CREATE TABLE

CREATE OR REPLACE TABLE GOLD.AGG_CATEGORY_PERFORMANCE (
  product_category_name_english STRING,

  products_count NUMBER(38,0),
  orders_count NUMBER(38,0),
  items_sold NUMBER(38,0),

  total_item_revenue NUMBER(14,2),
  avg_item_value NUMBER(14,2),

  avg_freight_value NUMBER(14,2),
  freight_share NUMBER(10,4),

  unique_customers NUMBER(38,0),

  reviewed_orders NUMBER(38,0),
  avg_review_score NUMBER(10,2),
  review_rate NUMBER(10,4),

  last_refresh_ts TIMESTAMP_NTZ
);


-- PREVIEW

WITH item_base AS (
  SELECT
    order_id,
    product_id,
    COALESCE(product_category_name_english, 'UNKNOWN') AS product_category_name_english,
    customer_unique_id,
    COALESCE(item_total_value, 0) AS item_total_value,
    COALESCE(freight_value, 0) AS freight_value
  FROM GOLD.FACT_ORDER_ITEMS
  WHERE product_id IS NOT NULL
),

order_reviews AS (
  SELECT
    order_id,
    has_review,
    review_score
  FROM GOLD.FACT_ORDERS
)

SELECT
  item_base.product_category_name_english,

  COUNT(DISTINCT item_base.product_id) AS products_count,
  COUNT(DISTINCT item_base.order_id) AS orders_count,
  COUNT(*) AS items_sold,

  SUM(item_base.item_total_value) AS total_item_revenue,
  CASE WHEN COUNT(*) = 0 THEN 0
       ELSE SUM(item_base.item_total_value) / COUNT(*)
  END AS avg_item_value,

  AVG(item_base.freight_value) AS avg_freight_value,
  CASE WHEN SUM(item_base.item_total_value) = 0 THEN 0
       ELSE SUM(item_base.freight_value) / SUM(item_base.item_total_value)
  END AS freight_share,

  COUNT(DISTINCT item_base.customer_unique_id) AS unique_customers,

  SUM(IFF(order_reviews.has_review, 1, 0)) AS reviewed_orders,
  AVG(order_reviews.review_score) AS avg_review_score,
  AVG(IFF(order_reviews.has_review, 1, 0)) AS review_rate,

  CURRENT_TIMESTAMP() AS last_refresh_ts

FROM item_base
LEFT JOIN order_reviews
  ON item_base.order_id = order_reviews.order_id
GROUP BY item_base.product_category_name_english
ORDER BY total_item_revenue DESC
LIMIT 10;



-- LOAD

TRUNCATE TABLE GOLD.AGG_CATEGORY_PERFORMANCE;

INSERT INTO GOLD.AGG_CATEGORY_PERFORMANCE (
  product_category_name_english,
  products_count,
  orders_count,
  items_sold,
  total_item_revenue,
  avg_item_value,
  avg_freight_value,
  freight_share,
  unique_customers,
  reviewed_orders,
  avg_review_score,
  review_rate,
  last_refresh_ts
)
WITH item_base AS (
  SELECT
    order_id,
    product_id,
    COALESCE(product_category_name_english, 'UNKNOWN') AS product_category_name_english,
    customer_unique_id,
    COALESCE(item_total_value, 0) AS item_total_value,
    COALESCE(freight_value, 0) AS freight_value
  FROM GOLD.FACT_ORDER_ITEMS
  WHERE product_id IS NOT NULL
),

order_reviews AS (
  SELECT
    order_id,
    has_review,
    review_score
  FROM GOLD.FACT_ORDERS
)

SELECT
  item_base.product_category_name_english,

  COUNT(DISTINCT item_base.product_id) AS products_count,
  COUNT(DISTINCT item_base.order_id) AS orders_count,
  COUNT(*) AS items_sold,

  SUM(item_base.item_total_value) AS total_item_revenue,
  CASE WHEN COUNT(*) = 0 THEN 0
       ELSE SUM(item_base.item_total_value) / COUNT(*)
  END AS avg_item_value,

  AVG(item_base.freight_value) AS avg_freight_value,
  CASE WHEN SUM(item_base.item_total_value) = 0 THEN 0
       ELSE SUM(item_base.freight_value) / SUM(item_base.item_total_value)
  END AS freight_share,

  COUNT(DISTINCT item_base.customer_unique_id) AS unique_customers,

  SUM(IFF(order_reviews.has_review, 1, 0)) AS reviewed_orders,
  AVG(order_reviews.review_score) AS avg_review_score,
  AVG(IFF(order_reviews.has_review, 1, 0)) AS review_rate,

  CURRENT_TIMESTAMP() AS last_refresh_ts

FROM item_base
LEFT JOIN order_reviews
  ON item_base.order_id = order_reviews.order_id
GROUP BY item_base.product_category_name_english;



SELECT COUNT(*) AS category_rows
FROM GOLD.AGG_CATEGORY_PERFORMANCE;


SELECT *
FROM GOLD.AGG_CATEGORY_PERFORMANCE
ORDER BY total_item_revenue DESC
LIMIT 20;
