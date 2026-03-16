# Demo Script: Bidirectional Data Access

This script walks through a live demonstration of the Unity Catalog + Snowflake integration.

## Pre-Demo Checklist

- [ ] Databricks workspace open
- [ ] Snowflake worksheet open
- [ ] Sample data loaded in Unity Catalog
- [ ] Existing Snowflake table (SALES_DATA) available for JOIN

---

## Demo Flow

### Part 1: Show the Architecture (2 min)

1. Show the architecture diagram
2. Explain the key components:
   - Unity Catalog as the central metastore
   - REST Catalog API for metadata exchange
   - S3 as shared storage layer
   - Iceberg format enables interoperability

### Part 2: Databricks Side (3 min)

**Show the table in Unity Catalog:**

```sql
-- Show catalog structure
SHOW CATALOGS;
USE CATALOG snowflake_iceberg;
SHOW SCHEMAS;
USE SCHEMA demo_schema;
SHOW TABLES;

-- Query the data
SELECT * FROM sales_targets ORDER BY target_amount DESC;
```

**Key talking points:**
- This is a Managed Iceberg table (not Delta)
- Data stored in our own S3 bucket
- Fully managed by Unity Catalog

### Part 3: Snowflake Side - Read (3 min)

**Show the Catalog-Linked Database:**

```sql
-- Show the linked database
SHOW DATABASES LIKE 'UNITY_DEMO_DB';

-- Show tables (mirrors Unity Catalog)
SHOW TABLES IN UNITY_DEMO_DB.demo_schema;

-- Query the same data!
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets 
ORDER BY target_amount DESC;
```

**Key talking points:**
- Same data, same schema
- No data copying or ETL
- Real-time access via REST API

### Part 4: Cross-Platform JOIN (3 min)

**The power move - JOIN across platforms:**

```sql
SELECT 
    s.REGION,
    s.PRODUCT_NAME,
    s.AMOUNT as SALE_AMOUNT,
    t.target_amount as TARGET_AMOUNT,
    ROUND((s.AMOUNT / t.target_amount) * 100, 2) as ACHIEVEMENT_RATE
FROM ICEBERG_DEMO_DB.PUBLIC.SALES_DATA s
JOIN UNITY_DEMO_DB.demo_schema.sales_targets t
    ON s.REGION = t.region
ORDER BY ACHIEVEMENT_RATE DESC;
```

**Key talking points:**
- Snowflake-native table JOINed with Unity Catalog table
- Single query, no data movement
- Full SQL capabilities

### Part 5: Bidirectional Write (5 min)

**Insert from Snowflake:**

```sql
-- Insert new record from Snowflake
INSERT INTO UNITY_DEMO_DB.demo_schema.sales_targets 
VALUES ('Tokyo', 2024, 2, 5500000.00, '田中');

-- Verify in Snowflake
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets 
WHERE target_month = 2;
```

**Switch to Databricks and verify:**

```sql
-- In Databricks: See the new record!
SELECT * FROM snowflake_iceberg.demo_schema.sales_targets 
WHERE target_month = 2;
```

**Delete from Databricks:**

```sql
-- In Databricks: Delete the record
DELETE FROM snowflake_iceberg.demo_schema.sales_targets 
WHERE region = 'Tokyo' AND target_month = 2;
```

**Back to Snowflake - show the sync:**

```sql
-- May need to refresh for immediate visibility
ALTER ICEBERG TABLE UNITY_DEMO_DB.demo_schema.sales_targets REFRESH;

-- Record is gone!
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets 
WHERE target_month = 2;
```

**Key talking points:**
- True bidirectional access
- Both platforms can read AND write
- Iceberg handles the concurrency

---

## Common Questions

**Q: What's the latency for sync?**
A: Reads are near real-time. Writes may have a few seconds of metadata sync delay. Use REFRESH for immediate consistency.

**Q: Does this work with Delta tables?**
A: For reads, yes (using UniForm). For writes from Snowflake, only Managed Iceberg tables are supported.

**Q: What about schema changes?**
A: Schema evolution is supported. Changes in Unity Catalog are reflected in Snowflake after metadata refresh.

**Q: Is there any data copying?**
A: No. Both platforms read/write the same physical files in S3.

---

## Cleanup Commands

If you need to reset the demo:

**Snowflake:**
```sql
DROP DATABASE IF EXISTS UNITY_DEMO_DB;
-- Note: Keep the catalog integration and external volume for next demo
```

**Databricks:**
```sql
-- Reset the table data
DELETE FROM snowflake_iceberg.demo_schema.sales_targets WHERE target_month > 1;
```
