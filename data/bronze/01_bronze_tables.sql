USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA BRONZE;


-- BRONZE_ORDERS

CREATE OR REPLACE TABLE BRONZE.ORDERS (
  order_id STRING,
  customer_id STRING,
  order_status STRING,
  order_purchase_timestamp STRING,
  order_approved_at STRING,
  order_delivered_carrier_date STRING,
  order_delivered_customer_date STRING,
  order_estimated_delivery_date STRING,
  batch_id STRING,              --metadata
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);

INSERT INTO BRONZE.ORDERS (
  order_id,
  customer_id,
  order_status,
  order_purchase_timestamp,
  order_approved_at,
  order_delivered_carrier_date,
  order_delivered_customer_date,
  order_estimated_delivery_date,
  batch_id,
  load_ts,
  source_file
)
SELECT
  order_id,
  customer_id,
  order_status,
  order_purchase_timestamp,
  order_approved_at,
  order_delivered_carrier_date,
  order_delivered_customer_date,
  order_estimated_delivery_date,
  'INITIAL_LOAD'        AS batch_id,
  CURRENT_TIMESTAMP()  AS load_ts,
  'olist_orders_dataset.csv' AS source_file
FROM STAGING.ORDERS;


SELECT COUNT(*) AS bronze_orders_count
FROM BRONZE.ORDERS;


-- BRONZE_ORDER_ITEMS

CREATE OR REPLACE TABLE BRONZE.ORDER_ITEMS (
  order_id STRING,
  order_item_id STRING,
  product_id STRING,
  seller_id STRING,
  shipping_limit_date STRING,
  price STRING,
  freight_value STRING,
  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.ORDER_ITEMS (
  order_id,
  order_item_id,
  product_id,
  seller_id,
  shipping_limit_date,
  price,
  freight_value,
  batch_id,
  load_ts,
  source_file
)
SELECT
  order_id,
  order_item_id,
  product_id,
  seller_id,
  shipping_limit_date,
  price,
  freight_value,
  'INITIAL_LOAD'               AS batch_id,
  CURRENT_TIMESTAMP()          AS load_ts,
  'olist_order_items_dataset.csv' AS source_file
FROM STAGING.ORDER_ITEMS;


SELECT COUNT(*) AS bronze_order_items_count
FROM BRONZE.ORDER_ITEMS;



-- BRONZE_PAYMENTS

CREATE OR REPLACE TABLE BRONZE.PAYMENTS (
  order_id STRING,
  payment_sequential STRING,
  payment_type STRING,
  payment_installments STRING,
  payment_value STRING,
  
  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.PAYMENTS (
  order_id,
  payment_sequential,
  payment_type,
  payment_installments,
  payment_value,
  batch_id,
  load_ts,
  source_file
)
SELECT
  order_id,
  payment_sequential,
  payment_type,
  payment_installments,
  payment_value,
  'INITIAL_LOAD'                  AS batch_id,
  CURRENT_TIMESTAMP()             AS load_ts,
  'olist_order_payments_dataset.csv' AS source_file
FROM STAGING.PAYMENTS;

SELECT COUNT(*) AS bronze_payments_count
FROM BRONZE.PAYMENTS;



-- BRONZE_REVIEWS

CREATE OR REPLACE TABLE BRONZE.REVIEWS (
  review_id STRING,
  order_id STRING,
  review_score STRING,
  review_comment_title STRING,
  review_comment_message STRING,
  review_creation_date STRING,
  review_answer_timestamp STRING,
  
  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.REVIEWS (
  review_id,
  order_id,
  review_score,
  review_comment_title,
  review_comment_message,
  review_creation_date,
  review_answer_timestamp,
  batch_id,
  load_ts,
  source_file
)
SELECT
  review_id,
  order_id,
  review_score,
  review_comment_title,
  review_comment_message,
  review_creation_date,
  review_answer_timestamp,
  'INITIAL_LOAD'                    AS batch_id,
  CURRENT_TIMESTAMP()               AS load_ts,
  'olist_order_reviews_dataset.csv' AS source_file
FROM STAGING.REVIEWS;


SELECT COUNT(*) AS bronze_reviews_count
FROM BRONZE.REVIEWS;


--BRONZE_CUSTOMERS

CREATE OR REPLACE TABLE BRONZE.CUSTOMERS (
  customer_id STRING,
  customer_unique_id STRING,
  customer_zip_code_prefix STRING,
  customer_city STRING,
  customer_state STRING,

  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);

INSERT INTO BRONZE.CUSTOMERS (
  customer_id,
  customer_unique_id,
  customer_zip_code_prefix,
  customer_city,
  customer_state,
  batch_id,
  load_ts,
  source_file
)
SELECT
  customer_id,
  customer_unique_id,
  customer_zip_code_prefix,
  customer_city,
  customer_state,
  'INITIAL_LOAD'                     AS batch_id,
  CURRENT_TIMESTAMP()                AS load_ts,
  'olist_customers_dataset.csv'      AS source_file
FROM STAGING.CUSTOMERS;

SELECT COUNT(*) AS bronze_customers_count
FROM BRONZE.CUSTOMERS;


-- BRONZE_SELLERS

CREATE OR REPLACE TABLE BRONZE.SELLERS (
  seller_id STRING,
  seller_zip_code_prefix STRING,
  seller_city STRING,
  seller_state STRING,

  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.SELLERS (
  seller_id,
  seller_zip_code_prefix,
  seller_city,
  seller_state,
  batch_id,
  load_ts,
  source_file
)
SELECT
  seller_id,
  seller_zip_code_prefix,
  seller_city,
  seller_state,
  'INITIAL_LOAD'                   AS batch_id,
  CURRENT_TIMESTAMP()              AS load_ts,
  'olist_sellers_dataset.csv'      AS source_file
FROM STAGING.SELLERS;

SELECT COUNT(*) AS bronze_sellers_count
FROM BRONZE.SELLERS;


-- BRONZE_PRODUCTS

CREATE OR REPLACE TABLE BRONZE.PRODUCTS (
  product_id STRING,
  product_category_name STRING,
  product_name_lenght STRING,
  product_description_lenght STRING,
  product_photos_qty STRING,
  product_weight_g STRING,
  product_length_cm STRING,
  product_height_cm STRING,
  product_width_cm STRING,

  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.PRODUCTS (
  product_id,
  product_category_name,
  product_name_lenght,
  product_description_lenght,
  product_photos_qty,
  product_weight_g,
  product_length_cm,
  product_height_cm,
  product_width_cm,
  batch_id,
  load_ts,
  source_file
)
SELECT
  product_id,
  product_category_name,
  product_name_lenght,
  product_description_lenght,
  product_photos_qty,
  product_weight_g,
  product_length_cm,
  product_height_cm,
  product_width_cm,
  'INITIAL_LOAD'                     AS batch_id,
  CURRENT_TIMESTAMP()                AS load_ts,
  'olist_products_dataset.csv'       AS source_file
FROM STAGING.PRODUCTS;


SELECT COUNT(*) AS bronze_products_count
FROM BRONZE.PRODUCTS;


-- BRONZE_GEOLOCATION

CREATE OR REPLACE TABLE BRONZE.GEOLOCATION (
  geolocation_zip_code_prefix STRING,
  geolocation_lat STRING,
  geolocation_lng STRING,
  geolocation_city STRING,
  geolocation_state STRING,

  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.GEOLOCATION (
  geolocation_zip_code_prefix,
  geolocation_lat,
  geolocation_lng,
  geolocation_city,
  geolocation_state,
  batch_id,
  load_ts,
  source_file
)
SELECT
  geolocation_zip_code_prefix,
  geolocation_lat,
  geolocation_lng,
  geolocation_city,
  geolocation_state,
  'INITIAL_LOAD'                      AS batch_id,
  CURRENT_TIMESTAMP()                 AS load_ts,
  'olist_geolocation_dataset.csv'     AS source_file
FROM STAGING.GEOLOCATION;


SELECT COUNT(*) AS bronze_geolocation_count
FROM BRONZE.GEOLOCATION;


-- BRONZE_CATEGORY_TRANSLATION

CREATE OR REPLACE TABLE BRONZE.CATEGORY_TRANSLATION (
  product_category_name STRING,
  product_category_name_english STRING,
  
  -- metadata
  batch_id STRING,
  load_ts TIMESTAMP_NTZ,
  source_file STRING
);


INSERT INTO BRONZE.CATEGORY_TRANSLATION (
  product_category_name,
  product_category_name_english,
  batch_id,
  load_ts,
  source_file
)
SELECT
  product_category_name,
  product_category_name_english,
  'INITIAL_LOAD'                             AS batch_id,
  CURRENT_TIMESTAMP()                        AS load_ts,
  'product_category_name_translation.csv'   AS source_file
FROM STAGING.CATEGORY_TRANSLATION;


SELECT COUNT(*) AS bronze_category_translation_count
FROM BRONZE.CATEGORY_TRANSLATION;

-- DUPLICATE CHECK
SELECT
  order_id,
  COUNT(*) AS row_count
FROM BRONZE.ORDERS
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT
  order_id,
  order_item_id,
  COUNT(*) AS row_count
FROM BRONZE.ORDER_ITEMS
WHERE order_id IS NOT NULL
  AND order_item_id IS NOT NULL
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

--DUPLICATE CHECK FOR PAYMENTS TABLE
SELECT
  order_id,
  payment_sequential,
  COUNT(*) AS row_count
FROM BRONZE.PAYMENTS
WHERE order_id IS NOT NULL
  AND payment_sequential IS NOT NULL
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
ORDER BY row_count DESC
LIMIT 20;
