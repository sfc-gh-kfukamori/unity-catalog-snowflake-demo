-- ============================================================
-- Step 5: Grant Permissions to Service Principal
-- ============================================================
-- The Service Principal is used by Snowflake for OAuth authentication

-- Grant catalog-level permissions
GRANT USE CATALOG ON CATALOG snowflake_iceberg 
TO `<YOUR_SERVICE_PRINCIPAL_APPLICATION_ID>`;

-- Grant schema-level permissions
GRANT USE SCHEMA ON SCHEMA snowflake_iceberg.demo_schema 
TO `<YOUR_SERVICE_PRINCIPAL_APPLICATION_ID>`;

-- Grant table-level permissions (SELECT for read, MODIFY for write)
GRANT SELECT, MODIFY ON TABLE snowflake_iceberg.demo_schema.sales_targets 
TO `<YOUR_SERVICE_PRINCIPAL_APPLICATION_ID>`;

-- Optional: Grant permissions on all future tables in the schema
GRANT SELECT, MODIFY ON ALL TABLES IN SCHEMA snowflake_iceberg.demo_schema 
TO `<YOUR_SERVICE_PRINCIPAL_APPLICATION_ID>`;

-- Verify grants
SHOW GRANTS ON TABLE snowflake_iceberg.demo_schema.sales_targets;
