-- ============================================================
-- Step 1: Create Storage Credential for S3 Access
-- ============================================================
-- Prerequisites:
--   - AWS IAM Role created with trust policy for Unity Catalog
--   - S3 bucket created for Iceberg tables

CREATE STORAGE CREDENTIAL IF NOT EXISTS unity_iceberg_cred
WITH (
  AWS_ROLE_ARN = 'arn:aws:iam::<YOUR_AWS_ACCOUNT_ID>:role/<YOUR_IAM_ROLE_NAME>'
);

-- Verify the credential
DESCRIBE STORAGE CREDENTIAL unity_iceberg_cred;
