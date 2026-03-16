-- ============================================================
-- Step 3: Create Catalog-Linked Database
-- ============================================================
-- Creates a database that mirrors the Unity Catalog structure

CREATE DATABASE IF NOT EXISTS UNITY_DEMO_DB
  LINKED_CATALOG = (
    CATALOG = 'UNITY_CATALOG_INT',
    ALLOWED_NAMESPACES = ('demo_schema'),
    ALLOWED_WRITE_OPERATIONS = ALL
  )
  EXTERNAL_VOLUME = 'unity_ext_vol'
  CATALOG_CASE_SENSITIVITY = CASE_INSENSITIVE;

-- Verify database creation
SHOW DATABASES LIKE 'UNITY_DEMO_DB';

-- List tables from Unity Catalog
SHOW TABLES IN UNITY_DEMO_DB.demo_schema;

-- Verify table is accessible
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets;
