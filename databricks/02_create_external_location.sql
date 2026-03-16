-- ============================================================
-- Step 2: Create External Location
-- ============================================================
-- Links the Storage Credential to a specific S3 path

CREATE EXTERNAL LOCATION IF NOT EXISTS unity_iceberg_location
URL 's3://<YOUR_S3_BUCKET>/'
WITH (STORAGE CREDENTIAL unity_iceberg_cred);

-- Grant permissions on the external location
GRANT CREATE EXTERNAL TABLE, READ FILES, WRITE FILES 
ON EXTERNAL LOCATION unity_iceberg_location 
TO `<YOUR_SERVICE_PRINCIPAL_APPLICATION_ID>`;

-- Verify the external location
DESCRIBE EXTERNAL LOCATION unity_iceberg_location;
