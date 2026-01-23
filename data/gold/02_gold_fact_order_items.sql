USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA GOLD;


--  CREATE FACT.ORDER_ITEMS TABLE

CREATE OR REPLACE TABLE GOLD.FACT_ORDER_ITEMS (
  order_id STRING,
  order_item_id NUMBER(38,0),

  customer_id STRING,
  customer_unique_id STRING,

  product_id STRING,
  product_category_name_english STRING,

  seller_id STRING,
  seller_state_norm STRING,
  seller_city_norm STRING,

  shipping_limit_ts TIMESTAMP_NTZ,

  price NUMBER(12,2),
  freight_value NUMBER(12,2),
  item_total_value NUMBER(12,2),

  purchase_date DATE,
  order_status STRING,

  max_bronze_load_ts TIMESTAMP_NTZ
);


-- Preview


WITH order_items AS (
  SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_ts,
    price,
    freight_value,
    bronze_load_ts
  FROM SILVER.ORDER_ITEMS_CLEAN
),

orders AS (
  SELECT
    order_id,
    customer_id,
    purchase_date,
    order_status
  FROM SILVER.ORDERS_CLEAN
),

customers AS (
  SELECT
    customer_id,
    customer_unique_id
  FROM SILVER.CUSTOMERS_CLEAN
),

products AS (
  SELECT
    product_id,
    product_category_name_english
  FROM SILVER.PRODUCTS_CLEAN
),

sellers AS (
  SELECT
    seller_id,
    seller_state_norm,
    seller_city_norm
  FROM SILVER.SELLERS_CLEAN
)

SELECT
  order_items.order_id,
  order_items.order_item_id,

  orders.customer_id,
  customers.customer_unique_id,

  order_items.product_id,
  products.product_category_name_english,

  order_items.seller_id,
  sellers.seller_state_norm,
  sellers.seller_city_norm,

  order_items.shipping_limit_ts,

  order_items.price,
  order_items.freight_value,
  COALESCE(order_items.price, 0) + COALESCE(order_items.freight_value, 0) AS item_total_value,

  orders.purchase_date,
  orders.order_status,

  order_items.bronze_load_ts AS max_bronze_load_ts

FROM order_items
LEFT JOIN orders
  ON order_items.order_id = orders.order_id
LEFT JOIN customers
  ON orders.customer_id = customers.customer_id
LEFT JOIN products
  ON order_items.product_id = products.product_id
LEFT JOIN sellers
  ON order_items.seller_id = sellers.seller_id
LIMIT 20;


-- LOAD

TRUNCATE TABLE GOLD.FACT_ORDER_ITEMS;

INSERT INTO GOLD.FACT_ORDER_ITEMS (
  order_id,
  order_item_id,
  customer_id,
  customer_unique_id,
  product_id,
  product_category_name_english,
  seller_id,
  seller_state_norm,
  seller_city_norm,
  shipping_limit_ts,
  price,
  freight_value,
  item_total_value,
  purchase_date,
  order_status,
  max_bronze_load_ts
)
WITH order_items AS (
  SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_ts,
    price,
    freight_value,
    bronze_load_ts
  FROM SILVER.ORDER_ITEMS_CLEAN
),

orders AS (
  SELECT
    order_id,
    customer_id,
    purchase_date,
    order_status
  FROM SILVER.ORDERS_CLEAN
),

customers AS (
  SELECT
    customer_id,
    customer_unique_id
  FROM SILVER.CUSTOMERS_CLEAN
),

products AS (
  SELECT
    product_id,
    product_category_name_english
  FROM SILVER.PRODUCTS_CLEAN
),

sellers AS (
  SELECT
    seller_id,
    seller_state_norm,
    seller_city_norm
  FROM SILVER.SELLERS_CLEAN
)

SELECT
  order_items.order_id,
  order_items.order_item_id,

  orders.customer_id,
  customers.customer_unique_id,

  order_items.product_id,
  products.product_category_name_english,

  order_items.seller_id,
  sellers.seller_state_norm,
  sellers.seller_city_norm,

  order_items.shipping_limit_ts,

  order_items.price,
  order_items.freight_value,
  COALESCE(order_items.price, 0) + COALESCE(order_items.freight_value, 0) AS item_total_value,

  orders.purchase_date,
  orders.order_status,

  order_items.bronze_load_ts AS max_bronze_load_ts

FROM order_items
LEFT JOIN orders
  ON order_items.order_id = orders.order_id
LEFT JOIN customers
  ON orders.customer_id = customers.customer_id
LEFT JOIN products
  ON order_items.product_id = products.product_id
LEFT JOIN sellers
  ON order_items.seller_id = sellers.seller_id;



SELECT * FROM FACT_ORDER_ITEMS;