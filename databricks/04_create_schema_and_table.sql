-- ============================================================
-- Step 4: Create Schema and Managed Iceberg Table
-- ============================================================

CREATE SCHEMA IF NOT EXISTS snowflake_iceberg.demo_schema
MANAGED LOCATION 's3://<YOUR_S3_BUCKET>/managed/demo_schema';

USE SCHEMA snowflake_iceberg.demo_schema;

-- Create Managed Iceberg table (NOT Delta+UniForm)
-- Managed Iceberg tables support bidirectional writes from Snowflake
CREATE TABLE IF NOT EXISTS sales_targets (
  region STRING COMMENT 'Sales region (Tokyo, Osaka, etc.)',
  target_year INT COMMENT 'Target fiscal year',
  target_month INT COMMENT 'Target month (1-12)',
  target_amount DECIMAL(12,2) COMMENT 'Target amount in JPY',
  sales_rep STRING COMMENT 'Sales representative name'
) USING ICEBERG
COMMENT 'Monthly sales targets by region - accessible from both Databricks and Snowflake';

-- Insert sample data
INSERT INTO sales_targets VALUES
  ('Tokyo', 2024, 1, 5000000.00, '田中'),
  ('Osaka', 2024, 1, 4500000.00, '山田'),
  ('Nagoya', 2024, 1, 3500000.00, '佐藤'),
  ('Fukuoka', 2024, 1, 2500000.00, '鈴木'),
  ('Sapporo', 2024, 1, 2000000.00, '高橋'),
  ('Hiroshima', 2024, 1, 1800000.00, '伊藤');

-- Verify data
SELECT * FROM sales_targets ORDER BY target_amount DESC;
