-- Create SILVER.GEOLOCATION_CLEAN


USE WAREHOUSE OLIST_WH;
USE DATABASE OLIST_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE SILVER.GEOLOCATION_CLEAN (
  geolocation_zip_code_prefix NUMBER(10,0),
  geolocation_city STRING,
  geolocation_state STRING,
  
  geolocation_city_norm STRING,
  geolocation_state_norm STRING,
  
  geolocation_lat NUMBER(18,10),
  geolocation_lng NUMBER(18,10),
  
  raw_rows_in_group NUMBER(38,0),
  bronze_min_load_ts TIMESTAMP_NTZ,
  bronze_max_load_ts TIMESTAMP_NTZ
);


-- Preview

WITH cleaned AS (
  SELECT
    TRY_TO_NUMBER(NULLIF(TRIM(geolocation_zip_code_prefix), '')) AS geolocation_zip_code_prefix,

    NULLIF(TRIM(geolocation_city), '')  AS geolocation_city,
    NULLIF(TRIM(geolocation_state), '') AS geolocation_state,
    UPPER(NULLIF(TRIM(geolocation_city), ''))  AS geolocation_city_norm,
    UPPER(NULLIF(TRIM(geolocation_state), '')) AS geolocation_state_norm,

    TRY_TO_DOUBLE(NULLIF(TRIM(geolocation_lat), '')) AS geolocation_lat,
    TRY_TO_DOUBLE(NULLIF(TRIM(geolocation_lng), '')) AS geolocation_lng,

    load_ts AS bronze_load_ts
  FROM BRONZE.GEOLOCATION
  WHERE NULLIF(TRIM(geolocation_zip_code_prefix), '') IS NOT NULL
    AND NULLIF(TRIM(geolocation_city), '') IS NOT NULL
    AND NULLIF(TRIM(geolocation_state), '') IS NOT NULL
)

SELECT *
FROM cleaned
ORDER BY geolocation_zip_code_prefix, geolocation_city_norm
LIMIT 20;


-- Load 
-- Many raw rows per place -> 1 row per (zip_prefix, city_norm, state_norm)

INSERT INTO SILVER.GEOLOCATION_CLEAN (
  geolocation_zip_code_prefix,
  geolocation_city,
  geolocation_state,
  geolocation_city_norm,
  geolocation_state_norm,
  geolocation_lat,
  geolocation_lng,
  raw_rows_in_group,
  bronze_min_load_ts,
  bronze_max_load_ts
)
WITH cleaned AS (
  SELECT
    TRY_TO_NUMBER(NULLIF(TRIM(geolocation_zip_code_prefix), '')) AS geolocation_zip_code_prefix,

    NULLIF(TRIM(geolocation_city), '')  AS geolocation_city,
    NULLIF(TRIM(geolocation_state), '') AS geolocation_state,

    UPPER(NULLIF(TRIM(geolocation_city), ''))  AS geolocation_city_norm,
    UPPER(NULLIF(TRIM(geolocation_state), '')) AS geolocation_state_norm,

    TRY_TO_DOUBLE(NULLIF(TRIM(geolocation_lat), '')) AS geolocation_lat,
    TRY_TO_DOUBLE(NULLIF(TRIM(geolocation_lng), '')) AS geolocation_lng,

    load_ts AS bronze_load_ts
  FROM BRONZE.GEOLOCATION
  WHERE NULLIF(TRIM(geolocation_zip_code_prefix), '') IS NOT NULL
    AND NULLIF(TRIM(geolocation_city), '') IS NOT NULL
    AND NULLIF(TRIM(geolocation_state), '') IS NOT NULL
),
agg AS (
  SELECT
    geolocation_zip_code_prefix,
    ANY_VALUE(geolocation_city)  AS geolocation_city,
    ANY_VALUE(geolocation_state) AS geolocation_state,

    geolocation_city_norm,
    geolocation_state_norm,

    AVG(geolocation_lat) AS geolocation_lat,
    AVG(geolocation_lng) AS geolocation_lng,

    COUNT(*) AS raw_rows_in_group,
    MIN(bronze_load_ts) AS bronze_min_load_ts,
    MAX(bronze_load_ts) AS bronze_max_load_ts
  FROM cleaned
  WHERE geolocation_lat IS NOT NULL
    AND geolocation_lng IS NOT NULL
    AND geolocation_zip_code_prefix IS NOT NULL
  GROUP BY
    geolocation_zip_code_prefix,
    geolocation_city_norm,
    geolocation_state_norm
)
SELECT
  geolocation_zip_code_prefix,
  geolocation_city,
  geolocation_state,
  geolocation_city_norm,
  geolocation_state_norm,
  CAST(geolocation_lat AS NUMBER(18,10)) AS geolocation_lat,
  CAST(geolocation_lng AS NUMBER(18,10)) AS geolocation_lng,
  raw_rows_in_group,
  bronze_min_load_ts,
  bronze_max_load_ts
FROM agg;


SELECT COUNT(*) AS silver_geolocation_clean_count
FROM SILVER.GEOLOCATION_CLEAN;

SELECT *
FROM SILVER.GEOLOCATION_CLEAN
ORDER BY raw_rows_in_group DESC
LIMIT 20;


