# Architecture: Unity Catalog + Snowflake Integration

## Overview

This architecture enables bidirectional data access between Snowflake and Databricks Unity Catalog using the Apache Iceberg table format and REST Catalog API.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              AWS Cloud                                       │
│                                                                              │
│  ┌─────────────────┐                           ┌─────────────────────────┐  │
│  │   Snowflake     │                           │  Databricks Workspace   │  │
│  │                 │                           │                         │  │
│  │ ┌─────────────┐ │      REST Catalog API     │ ┌─────────────────────┐ │  │
│  │ │  Catalog    │ │◄─────────────────────────►│ │   Unity Catalog     │ │  │
│  │ │ Integration │ │    (OAuth + HTTPS)        │ │                     │ │  │
│  │ └─────────────┘ │                           │ │  snowflake_iceberg  │ │  │
│  │        │        │                           │ │    └─demo_schema    │ │  │
│  │        ▼        │                           │ │       └─sales_...   │ │  │
│  │ ┌─────────────┐ │                           │ └─────────────────────┘ │  │
│  │ │  Catalog    │ │                           │           │             │  │
│  │ │  Linked DB  │ │                           │           │             │  │
│  │ │ (UNITY_...) │ │                           │   Storage Credential    │  │
│  │ └─────────────┘ │                           │           │             │  │
│  │        │        │                           └───────────┼─────────────┘  │
│  │        │        │                                       │                │
│  │  External Vol   │                                       │                │
│  │        │        │                                       │                │
│  └────────┼────────┘                                       │                │
│           │                                                │                │
│           │              ┌─────────────────┐               │                │
│           │              │   IAM Role      │               │                │
│           └─────────────►│ (Trust Policy)  │◄──────────────┘                │
│                          └────────┬────────┘                                │
│                                   │                                         │
│                                   ▼                                         │
│                          ┌─────────────────┐                                │
│                          │    S3 Bucket    │                                │
│                          │                 │                                │
│                          │  /managed/      │  ◄── Iceberg table data        │
│                          │   └─demo_schema │      (Parquet + metadata)      │
│                          │      └─sales_.. │                                │
│                          └─────────────────┘                                │
│                                                                              │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Key Components

### 1. Unity Catalog (Databricks)

- **Catalog**: `snowflake_iceberg` with custom `MANAGED LOCATION`
- **Schema**: `demo_schema`
- **Table**: Managed Iceberg table (not Delta+UniForm)
- **Service Principal**: OAuth credentials for Snowflake authentication

### 2. Snowflake Objects

- **Catalog Integration**: REST API connection to Unity Catalog
- **External Volume**: S3 access configuration with ALLOW_WRITES=TRUE
- **Catalog-Linked Database**: Mirrors Unity Catalog namespace

### 3. AWS Resources

- **S3 Bucket**: Stores Iceberg table data (Parquet files + metadata)
- **IAM Role**: Shared access for both Databricks and Snowflake
- **Trust Policy**: Allows both platforms to assume the role

## Data Flow

### Read Path (Snowflake → Unity Catalog)

1. Query hits Catalog-Linked Database
2. Snowflake calls Unity Catalog REST API to get table metadata
3. Snowflake reads Parquet files directly from S3 via External Volume

### Write Path (Snowflake → Unity Catalog)

1. INSERT/UPDATE/DELETE hits Catalog-Linked Database
2. Snowflake writes data files to S3 via External Volume
3. Snowflake updates Iceberg metadata via REST API
4. Unity Catalog sees the changes

### Metadata Sync

- Changes in Databricks are visible in Snowflake after brief lag (metadata cache)
- Use `ALTER ICEBERG TABLE ... REFRESH` to force immediate sync

## Important Design Decisions

### Why Managed Iceberg (not Delta+UniForm)?

| Aspect | Delta+UniForm | Managed Iceberg |
|--------|---------------|-----------------|
| Snowflake Read | ✅ Yes | ✅ Yes |
| Snowflake Write | ❌ No | ✅ Yes |
| Databricks Read | ✅ Yes | ✅ Yes |
| Databricks Write | ✅ Yes | ✅ Yes |

### Why MANAGED LOCATION?

Without a custom MANAGED LOCATION, Unity Catalog stores data in Databricks-managed storage, which doesn't support vended credentials for external access. Setting MANAGED LOCATION enables full S3 access control.

### Why External Volume (not Vended Credentials)?

Vended credentials require the metastore to have a configured Storage Root. If using Databricks-managed storage, External Volume provides equivalent functionality.
