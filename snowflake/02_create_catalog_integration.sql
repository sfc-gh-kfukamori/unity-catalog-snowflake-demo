-- ============================================================
-- Step 2: Create Catalog Integration for Unity Catalog
-- ============================================================
-- Connects Snowflake to Databricks Unity Catalog via REST API

CREATE OR REPLACE CATALOG INTEGRATION unity_catalog_int
  CATALOG_SOURCE = ICEBERG_REST
  TABLE_FORMAT = ICEBERG
  CATALOG_NAMESPACE = 'demo_schema'
  REST_CONFIG = (
    CATALOG_URI = 'https://<YOUR_DATABRICKS_WORKSPACE>.cloud.databricks.com/api/2.1/unity-catalog/iceberg-rest'
    CATALOG_NAME = 'snowflake_iceberg'
  )
  REST_AUTHENTICATION = (
    TYPE = OAUTH
    OAUTH_TOKEN_URI = 'https://<YOUR_DATABRICKS_WORKSPACE>.cloud.databricks.com/oidc/v1/token'
    OAUTH_CLIENT_ID = '<YOUR_SERVICE_PRINCIPAL_APPLICATION_ID>'
    OAUTH_CLIENT_SECRET = '<YOUR_SERVICE_PRINCIPAL_SECRET>'
    OAUTH_ALLOWED_SCOPES = ('all-apis')
  )
  ENABLED = TRUE;

-- Verify the catalog integration
DESC CATALOG INTEGRATION unity_catalog_int;
