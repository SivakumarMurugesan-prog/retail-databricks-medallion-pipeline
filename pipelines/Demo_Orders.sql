-- ============================================================
-- Project: Retail Data Pipeline – Databricks Lakehouse
-- Layer: <Bronze | Silver | Gold>
-- Notebook: Demo_Orders.sql
--
-- Description:
-- SQL-based transformations and analytics logic
-- using Delta Lake tables in Databricks.
--
-- ============================================================

--CREATE BRONZE ORDER TABLE FOR PIPELINE 1 DEMO
CREATE OR REFRESH STREAMING TABLE bronze.ETL_PIPE_01_BRONZE_ORDERS 
AS
SELECT *
FROM STREAM read_files('${source1}', format => 'json');

--CREATE SILVER ORDER TABLE FOR PIPELINE 1 DEMO
CREATE OR REFRESH STREAMING TABLE silver.ETL_PIPE_02_SILVER_ORDERS 
(
  CONSTRAINT valid_notifications EXPECT (NOTIFICATIONS IN ('Y','x')),
  CONSTRAINT valid_customer_id EXPECT (customer_id IS NOT NULL) ON VIOLATION FAIL UPDATE,
  CONSTRAINT valid_order_date EXPECT (order_timestamp is NOT NULL)  ON VIOLATION DROP ROW
)
AS
SELECT
customer_id, 
order_id, 
DATE(FROM_UNIXTIME(order_timestamp)) as order_date, 
to_timestamp(order_timestamp) as order_timestamp,
notifications  
FROM STREAM bronze.ETL_PIPE_01_BRONZE_ORDERS;

--CREATE GOLD MV TABLE FOR PIPELINE 1 DEMO
CREATE OR REFRESH MATERIALIZED VIEW gold.ETL_PIPE_03_GOLD_ORDERS 
AS
SELECT order_date, count(*) as total_orders
FROM silver.ETL_PIPE_02_SILVER_ORDERS GROUP BY order_date;