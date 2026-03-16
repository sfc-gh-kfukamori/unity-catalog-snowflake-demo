-- ============================================================
-- Step 3: Create Catalog with Custom Managed Location
-- ============================================================
-- IMPORTANT: For bidirectional writes with Snowflake, the catalog
-- must have a MANAGED LOCATION pointing to your S3 bucket.
-- This enables vended credentials to work properly.

CREATE CATALOG IF NOT EXISTS snowflake_iceberg
MANAGED LOCATION 's3://<YOUR_S3_BUCKET>/managed';

-- Set as current catalog
USE CATALOG snowflake_iceberg;

-- Verify catalog creation
DESCRIBE CATALOG snowflake_iceberg;
