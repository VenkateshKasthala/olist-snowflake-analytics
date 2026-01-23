# Snowflake SQL-Heavy Data Engineering Project


## Project Overview

The goal of this project is to showcase SQL‑driven data pipeline on Snowflake looks like, end to end. 
It is built to support end‑to‑end analytics for an e‑commerce business.

From a business perspective, the project focuses on enabling analytics around:

How much revenue is generated over time, by marketplace, category, and seller.

How customers behave across multiple orders, payments, and deliveries.

How long deliveries actually take vs. expected dates, and where delays occur.

Which products, categories, and sellers drive most of the volume and value.

The pipeline turns raw marketplace exports into consistent, query‑friendly models that a data analyst or BI tool can plug into directly for decision‑making.


## Data Source

The project uses the Olist e‑commerce dataset from Kaggle as the external source. The files are loaded into Snowflake as is.


## Snowflake Environment

This project follows medallion-style architecture, with a single database(OLIST_DB) and multiple schemas.

- **Database:** `OLIST_DB`
- **Virtual Warehouse:** A dedicated warehouse is used for all loads and transformations(OLIST_WH).

 ### Schemas:

UTIL – utility objects such as stages and file formats
STAGING – raw file landing tables 
BRONZE – minimally processed structured raw data
SILVER – cleaned and standardized tables
GOLD – business‑ready fact and dimension tables


## UTIL Schema

The UTIL schema holds Snowflake infrastructure objects used for ingestion, such as external/internal stages and file formats for CSV loads. It keeps these reusable configs separate from business data.

## STAGING Schema

The STAGING schema is used to load raw data from the Kaggle files as‑is using COPY INTO, stages and file formats.

## BRONZE Schema

The BRONZE schema loads data from STAGING into structured tables, adding basic ingestion metadata such as ingestion_timestamp, batch_id and source_file. 

## SILVER Schema

The SILVER schema applies core transformations: standardizing column names and types, handling nulls and duplicates, and fixing obvious data quality issues. Tables in this layer are cleaned and ready for modeling.

## GOLD Schema

The GOLD schema contains the business‑ready fact and dimension tables built on top of SILVER. These models are designed for reporting and analytics around orders, revenue, customers, products, and delivery performance.

