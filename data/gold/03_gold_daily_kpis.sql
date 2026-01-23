USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA GOLD;


-- CREATE GOLD_DAILY_KPIS TABLE

USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA GOLD;

CREATE OR REPLACE TABLE GOLD.AGG_DAILY_KPIS (
  purchase_date DATE,
  orders_count NUMBER(38,0),
  customers_count NUMBER(38,0),
  total_revenue NUMBER(14,2),
  avg_order_value NUMBER(14,2),
  avg_delivery_days NUMBER(10,2),
  review_rate NUMBER(10,4),
  avg_review_score NUMBER(10,2),
  last_refresh_ts TIMESTAMP_NTZ
);


-- PREVIEW

SELECT
  purchase_date,

  COUNT(*) AS orders_count,
  COUNT(DISTINCT customer_unique_id) AS customers_count,

  SUM(total_payment_value) AS total_revenue,
  CASE
    WHEN COUNT(*) = 0 THEN 0
    ELSE SUM(total_payment_value) / COUNT(*)
  END AS avg_order_value,

  AVG(delivery_days) AS avg_delivery_days,

  AVG(IFF(has_review, 1, 0)) AS review_rate,
  AVG(review_score) AS avg_review_score,

  CURRENT_TIMESTAMP() AS last_refresh_ts
FROM GOLD.FACT_ORDERS
WHERE purchase_date IS NOT NULL
GROUP BY purchase_date
ORDER BY purchase_date
LIMIT 20;


-- LOAD

TRUNCATE TABLE GOLD.AGG_DAILY_KPIS;

INSERT INTO GOLD.AGG_DAILY_KPIS (
  purchase_date,
  orders_count,
  customers_count,
  total_revenue,
  avg_order_value,
  avg_delivery_days,
  review_rate,
  avg_review_score,
  last_refresh_ts
)
SELECT
  purchase_date,

  COUNT(*) AS orders_count,
  COUNT(DISTINCT customer_unique_id) AS customers_count,

  SUM(total_payment_value) AS total_revenue,
  CASE
    WHEN COUNT(*) = 0 THEN 0
    ELSE SUM(total_payment_value) / COUNT(*)
  END AS avg_order_value,

  AVG(delivery_days) AS avg_delivery_days,

  AVG(IFF(has_review, 1, 0)) AS review_rate,
  AVG(review_score) AS avg_review_score,

  CURRENT_TIMESTAMP() AS last_refresh_ts
FROM GOLD.FACT_ORDERS
WHERE purchase_date IS NOT NULL
GROUP BY purchase_date;



SELECT COUNT(*) AS daily_rows
FROM GOLD.AGG_DAILY_KPIS;





