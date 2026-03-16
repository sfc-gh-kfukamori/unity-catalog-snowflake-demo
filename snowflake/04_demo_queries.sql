-- ============================================================
-- Demo Queries: Bidirectional Access Examples
-- ============================================================

-- ============================================================
-- 1. READ: Query Unity Catalog table from Snowflake
-- ============================================================
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets
ORDER BY target_amount DESC;

-- ============================================================
-- 2. JOIN: Combine Unity Catalog data with Snowflake data
-- ============================================================
-- Assumes ICEBERG_DEMO_DB.PUBLIC.SALES_DATA exists in Snowflake
SELECT 
    s.REGION,
    s.PRODUCT_NAME,
    s.AMOUNT as SALE_AMOUNT,
    s.SALE_DATE,
    t.target_amount as TARGET_AMOUNT,
    t.sales_rep,
    ROUND((s.AMOUNT / t.target_amount) * 100, 2) as ACHIEVEMENT_RATE
FROM ICEBERG_DEMO_DB.PUBLIC.SALES_DATA s
JOIN UNITY_DEMO_DB.demo_schema.sales_targets t
    ON s.REGION = t.region
ORDER BY s.REGION, s.SALE_DATE;

-- ============================================================
-- 3. WRITE: Insert data from Snowflake to Unity Catalog
-- ============================================================
INSERT INTO UNITY_DEMO_DB.demo_schema.sales_targets 
VALUES ('Tokyo', 2024, 2, 5500000.00, '田中');

-- Verify the insert
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets 
WHERE target_month = 2;

-- ============================================================
-- 4. DELETE: Remove data from Snowflake
-- ============================================================
DELETE FROM UNITY_DEMO_DB.demo_schema.sales_targets 
WHERE region = 'Tokyo' AND target_month = 2;

-- ============================================================
-- 5. REFRESH: Force metadata sync after Databricks changes
-- ============================================================
-- Use this when changes made in Databricks are not immediately visible
ALTER ICEBERG TABLE UNITY_DEMO_DB.demo_schema.sales_targets REFRESH;

-- ============================================================
-- Cleanup (Optional)
-- ============================================================
-- DROP DATABASE UNITY_DEMO_DB;
-- DROP CATALOG INTEGRATION unity_catalog_int;
-- DROP EXTERNAL VOLUME unity_ext_vol;
