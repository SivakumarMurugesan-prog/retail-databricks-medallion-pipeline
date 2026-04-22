###  🛒 Retail Data Pipeline – Databricks Lakehouse (Medallion Architecture)
### 📌 Overview
This project implements an end‑to‑end Retail Data Pipeline using Databricks Delta Live Tables (DLT), following the Medallion Architecture (Bronze, Silver, Gold) pattern.
The pipeline processes Customers, Orders, and Order Status data streams, applying data quality checks, Change Data Capture (CDC), Slowly Changing Dimensions (SCD), and analytics‑ready aggregations using streaming tables and materialized views.
The solution demonstrates enterprise‑grade data engineering patterns, including:

Streaming ingestion
Data quality enforcement using DLT Expectations
CDC with SCD Type 1
Layered Medallion architecture (Bronze → Silver → Gold)
Analytics‑ready Gold tables and KPIs


## 🏗️ Architecture
The pipeline follows a Medallion Architecture, where data progressively moves from raw ingestion to business‑ready analytics.

![Retail Medallion Architecture](diagrams/retail_medallion_architecture.png)


### 🟤 Bronze Layer – Raw Ingestion & Cleansing
The Bronze layer is responsible for streaming ingestion of raw data using read_files() and for applying initial data quality checks via DLT Expectations.

### Customers

Ingests raw customer JSON files as a streaming table
Captures metadata such as file name and ingestion timestamp
Applies data quality rules:

customer_id must not be null
Valid email format enforcement
name must not be null (unless a delete operation)



### Orders

Ingests raw order data as a streaming table
Acts as the source for downstream order processing

### Order Status

Ingests raw order‑status data as a streaming table
Captures ingestion timestamp and metadata
Serves as the base for status validation and delivery metrics

Key Bronze Characteristics

Streaming ingestion
Minimal transformations
Raw data preservation
Early enforcement of quality expectations

### 🟠 Silver Layer – Business‑Ready & CDC
The Silver layer transforms Bronze data into clean, trusted, and business‑ready datasets.
Customers (SCD Type 1 with Auto CDC)

Uses Delta Live Tables Auto CDC
Implements Slowly Changing Dimension Type 1
Maintains only the latest state for each customer
Explicitly handles delete operations
Uses customer_id as the business key

### Orders

Applies business constraints:

Valid customer_id
Valid order timestamp
Valid notification flags


Converts timestamps into standardized formats
Produces a clean, join‑ready orders table

### Order Status

Validates allowed order statuses:

processing, shipped, delivered, canceled


Ensures referential integrity using order_id
Produces a clean status history suitable for analytics

Key Silver Characteristics

Business rule enforcement
CDC handling
Deduplication and validation
Join‑ready datasets


### 🟡 Gold Layer – Analytics & KPIs
The Gold layer exposes analytics‑ready datasets and KPIs using Materialized Views, optimized for reporting and BI consumption.
Orders KPIs

Daily order volume aggregation
Supports trend analysis and reporting

Order Status Analytics

Consolidated view combining orders and status data
Enables delivery lifecycle analysis

Delivery & Cancellation Metrics

Calculates:

days_to_deliver
days_to_cancel


Supports operational insights into fulfillment performance

### Key Gold Characteristics

Business‑focused aggregations
Optimized for analytics use cases
Ready for BI tools (Power BI, dashboards)


### 🔧 Technologies Used

Databricks Community Edition
Databricks Delta Live Tables (DLT)
Delta Lake
Databricks Repos with GitHub
Streaming Tables
Materialized Views
SQL
Medallion Architecture


### ✅ Key Features Demonstrated

End‑to‑end streaming data pipelines
Data quality enforcement using DLT Expectations
Auto CDC with SCD Type 1
Layered Bronze → Silver → Gold architecture
Cross‑entity joins and analytics
KPI‑ready Gold tables


### 🎯 Business Use Cases Enabled

Customer 360 analytics
Daily order volume reporting
Delivery and cancellation performance analysis
Operational efficiency insights


### 📌 Notes

The pipeline is implemented as Delta Live Tables workflows, where execution order and dependencies are automatically managed through lineage.
All Medallion layers (Bronze, Silver, Gold) are defined within DLT pipelines, reflecting real‑world Databricks production patterns.
The project is domain‑agnostic and designed to demonstrate transferable data engineering principles beyond retail.


### 🚀 Why This Project Matters
This project showcases production‑grade data engineering capabilities using Databricks, including:

Scalable streaming ingestion
Data governance and quality enforcement
CDC and dimensional modeling
Analytics‑ready data design

✅ Suitable for Data Engineer, Senior Business Analyst – Data Intelligence, and Analytics Engineer roles.