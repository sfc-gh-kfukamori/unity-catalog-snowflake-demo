-- ============================================================
-- Step 1: Create External Volume for S3 Access
-- ============================================================
-- The External Volume allows Snowflake to read/write to S3

CREATE OR REPLACE EXTERNAL VOLUME unity_ext_vol
  STORAGE_LOCATIONS = (
    (
      NAME = 'unity_s3'
      STORAGE_PROVIDER = 'S3'
      STORAGE_BASE_URL = 's3://<YOUR_S3_BUCKET>/'
      STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::<YOUR_AWS_ACCOUNT_ID>:role/<YOUR_IAM_ROLE_NAME>'
    )
  )
  ALLOW_WRITES = TRUE;

-- Get the IAM user ARN and External ID for trust policy configuration
DESC EXTERNAL VOLUME unity_ext_vol;

-- IMPORTANT: Note down these values from the output:
--   - STORAGE_AWS_IAM_USER_ARN (e.g., arn:aws:iam::228067886145:user/r57b1000-s)
--   - STORAGE_AWS_EXTERNAL_ID (e.g., ZX48016_SFCRole=6_xxx=)
-- These must be added to the AWS IAM Role trust policy
