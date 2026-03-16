# Unity Catalog + Snowflake Bidirectional Access Demo

Snowflake と Databricks Unity Catalog 間で REST Catalog Integration を使用した双方向データアクセスのデモリポジトリです。

## 概要

このデモでは、Apache Iceberg テーブルフォーマットを活用して、Snowflake と Databricks Unity Catalog の間でシームレスなデータアクセスを実現します。

### 主な機能

- ✅ **Snowflake から Unity Catalog テーブルを読み取り**
- ✅ **Snowflake から Unity Catalog テーブルに書き込み**
- ✅ **Databricks から同一テーブルを読み書き**
- ✅ **Snowflake ネイティブテーブルとの JOIN**

## アーキテクチャ

```
┌──────────────┐       REST Catalog API        ┌──────────────────┐
│  Snowflake   │◄─────────────────────────────►│    Databricks    │
│              │         (OAuth)               │  Unity Catalog   │
│ Catalog-     │                               │                  │
│ Linked DB    │                               │ snowflake_iceberg│
└──────┬───────┘                               └────────┬─────────┘
       │                                                │
       │           ┌─────────────────┐                  │
       │           │    IAM Role     │                  │
       └──────────►│  (Trust Policy) │◄─────────────────┘
                   └────────┬────────┘
                            │
                   ┌────────▼────────┐
                   │    S3 Bucket    │
                   │   (Iceberg)     │
                   └─────────────────┘
```

詳細は [architecture/architecture.md](architecture/architecture.md) を参照してください。

## 前提条件

### AWS
- S3 バケット（Iceberg テーブル用）
- IAM ロール（Databricks と Snowflake 両方がアクセス可能）

### Databricks
- Unity Catalog が有効なワークスペース
- Service Principal（OAuth 認証用）
- Metastore への管理者アクセス

### Snowflake
- ACCOUNTADMIN ロールまたは必要な権限
- External Volume 作成権限
- Catalog Integration 作成権限

## セットアップ手順

### Step 1: AWS IAM ロールの設定

1. S3 バケットを作成
2. IAM ロールを作成し、S3 への読み書き権限を付与
3. Trust Policy を設定（テンプレート: [aws/iam_trust_policy.json](aws/iam_trust_policy.json)）

### Step 2: Databricks の設定

以下のスクリプトを順番に実行:

```bash
databricks/
├── 01_create_storage_credential.sql   # Storage Credential 作成
├── 02_create_external_location.sql    # External Location 作成
├── 03_create_catalog_with_managed_location.sql  # カタログ作成 (重要!)
├── 04_create_schema_and_table.sql     # スキーマとテーブル作成
└── 05_grant_permissions.sql           # Service Principal への権限付与
```

### Step 3: Snowflake の設定

以下のスクリプトを順番に実行:

```bash
snowflake/
├── 01_create_external_volume.sql      # External Volume 作成
├── 02_create_catalog_integration.sql  # Catalog Integration 作成
├── 03_create_catalog_linked_database.sql  # Catalog-Linked DB 作成
└── 04_demo_queries.sql                # デモクエリ
```

### Step 4: IAM Trust Policy の更新

`DESCRIBE EXTERNAL VOLUME` の出力から以下を取得し、Trust Policy に追加:
- `STORAGE_AWS_IAM_USER_ARN`
- `STORAGE_AWS_EXTERNAL_ID`

## 技術的なポイント

### 🔑 MANAGED LOCATION の重要性

```sql
-- これが双方向書き込みの鍵
CREATE CATALOG snowflake_iceberg
MANAGED LOCATION 's3://your-bucket/managed';
```

MANAGED LOCATION を設定しないと:
- Databricks はデフォルトのマネージドストレージを使用
- Snowflake からの書き込みができない

### 🔄 Managed Iceberg vs Delta+UniForm

| 機能 | Delta+UniForm | Managed Iceberg |
|------|---------------|-----------------|
| Snowflake 読み取り | ✅ | ✅ |
| Snowflake 書き込み | ❌ | ✅ |
| Databricks 読み取り | ✅ | ✅ |
| Databricks 書き込み | ✅ | ✅ |

双方向書き込みには **Managed Iceberg** が必須です。

### ⏱️ メタデータ同期の遅延

Databricks での変更は即座に Snowflake に反映されない場合があります。

```sql
-- 強制的にメタデータを更新
ALTER ICEBERG TABLE UNITY_DEMO_DB.demo_schema.sales_targets REFRESH;
```

### 🔐 認証フロー

1. Snowflake が Service Principal の OAuth 認証情報を使用
2. Unity Catalog REST API にアクセス
3. テーブルメタデータを取得
4. S3 へは External Volume 経由でアクセス

## デモ実行

### 基本的な読み取り

```sql
-- Snowflake から Unity Catalog テーブルを参照
SELECT * FROM UNITY_DEMO_DB.demo_schema.sales_targets;
```

### クロスプラットフォーム JOIN

```sql
-- Snowflake テーブルと Unity Catalog テーブルを結合
SELECT 
    s.REGION,
    s.AMOUNT as SALE_AMOUNT,
    t.target_amount as TARGET_AMOUNT
FROM ICEBERG_DEMO_DB.PUBLIC.SALES_DATA s
JOIN UNITY_DEMO_DB.demo_schema.sales_targets t
    ON s.REGION = t.region;
```

### 双方向書き込み

```sql
-- Snowflake から INSERT
INSERT INTO UNITY_DEMO_DB.demo_schema.sales_targets 
VALUES ('Tokyo', 2024, 2, 5500000.00, '田中');

-- Databricks から DELETE
DELETE FROM snowflake_iceberg.demo_schema.sales_targets 
WHERE region = 'Tokyo' AND target_month = 2;
```

詳細なデモ手順は [demo/demo_script.md](demo/demo_script.md) を参照してください。

## トラブルシューティング

### "Object does not exist" エラー

- Service Principal への権限付与を確認
- `SHOW TABLES` でテーブルが見えるか確認
- Catalog Integration の CATALOG_NAME が正しいか確認

### 書き込みが失敗する

- External Volume の `ALLOW_WRITES = TRUE` を確認
- IAM ロールの Trust Policy に Snowflake の情報が含まれているか確認
- テーブルが Managed Iceberg（Delta ではない）か確認

### 変更が反映されない

```sql
ALTER ICEBERG TABLE UNITY_DEMO_DB.demo_schema.sales_targets REFRESH;
```

### Vended Credentials エラー

Metastore に Storage Root が設定されていない場合に発生。
External Volume を使用することで回避可能。

## ファイル構成

```
unity-catalog-snowflake-demo/
├── README.md                     # このファイル
├── architecture/
│   └── architecture.md           # アーキテクチャ詳細
├── databricks/
│   ├── 01_create_storage_credential.sql
│   ├── 02_create_external_location.sql
│   ├── 03_create_catalog_with_managed_location.sql
│   ├── 04_create_schema_and_table.sql
│   └── 05_grant_permissions.sql
├── snowflake/
│   ├── 01_create_external_volume.sql
│   ├── 02_create_catalog_integration.sql
│   ├── 03_create_catalog_linked_database.sql
│   └── 04_demo_queries.sql
├── aws/
│   └── iam_trust_policy.json
└── demo/
    └── demo_script.md            # デモ手順書
```

## 参考リンク

- [Snowflake: Catalog Integration](https://docs.snowflake.com/en/user-guide/tables-iceberg-configure-catalog-integration)
- [Databricks: Unity Catalog REST API](https://docs.databricks.com/api/workspace/unitycatalog)
- [Apache Iceberg](https://iceberg.apache.org/)

## License

MIT
