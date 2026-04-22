
-- ============================================================
-- Project: Retail Data Pipeline – Databricks Lakehouse
-- Architecture: Medallion (Bronze / Silver / Gold)
-- Platform: Databricks Community Edition
-- Purpose: End-to-End Retail Analytics Pipeline
-- ============================================================


--============================================================
-- Layer: Bronze (Raw Ingestion)
-- Notebook: Demo_Customers.sql
--
-- Description:
-- Ingest raw retail source data into the Bronze layer.
-- Applies minimal transformations, schema enforcement,
-- and stores data as Delta tables for downstream processing.
--
-- Key Responsibilities:
-- - Read raw source files
-- - Apply schema and basic validation
-- - Persist raw data as Delta tables
--
--============================================================

CREATE OR REFRESH STREAMING TABLE bronze.etl_pipe_01_bronze_customers
COMMENT "Ingest Customer Raw Data"
TBLPROPERTIES (
  "pipelines.reset.allowed" = "false",
  "quality" = "bronze"
)
AS 
SELECT
  *,
  _metadata.file_name,
  current_timestamp() AS ingest_ts
FROM STREAM read_files(
  '/Volumes/retail_project/default/file_input/customers/',
  format => 'json'
);


CREATE OR REFRESH STREAMING TABLE bronze.etl_pipe_02_clean_customers
(
  CONSTRAINT customer_id_ck
    EXPECT (customer_id IS NOT NULL)
    ON VIOLATION FAIL UPDATE,

  CONSTRAINT valid_email_ck
    EXPECT (
      rlike(
        email,
        '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$'
      )
      OR OPERATION = 'DELETE'
    ),

  CONSTRAINT valid_name_ck
    EXPECT (name IS NOT NULL OR OPERATION = 'DELETE')
)
COMMENT "Clean Customer Raw Data"
TBLPROPERTIES (
  "quality" = "bronze"
)
AS 
SELECT *,CAST(from_unixtime(timestamp) AS TIMESTAMP) AS process_ts
FROM STREAM bronze.etl_pipe_01_bronze_customers;

-- ============================================================
-- Layer: Silver (Cleaned / Curated Data)
-- Notebook: Demo_Customers.sql
--
-- Description:
-- Transform Bronze layer data into curated Silver datasets.
-- Applies data cleansing, deduplication, standardization,
-- and business rule validations.
--
-- Key Responsibilities:
-- - Data cleansing and normalization
-- - Apply business rules
-- - Deduplication and enrichment
-- - Persist clean Delta tables
-- ============================================================


CREATE OR REFRESH STREAMING TABLE silver.etl_pipe_03_silver_customers
COMMENT "Customer Silver Table"
TBLPROPERTIES ("quality"="silver");
CREATE FLOW scd_type_1_flow AS
AUTO CDC INTO silver.etl_pipe_03_silver_customers
FROM STREAM bronze.etl_pipe_02_clean_customers
KEYS (customer_id)
APPLY AS DELETE WHEN OPERATION = 'DELETE'
SEQUENCE BY process_ts
COLUMNS * EXCEPT(ingest_ts,_rescued_data,operation)
STORED AS SCD TYPE 1;



