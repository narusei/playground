# Grafana 開発環境 物理設計（Docker Compose）

## 1. Compose ファイル
- `docker-compose.athena-local.yaml`
- `docker-compose.hybrid-aws.yaml`
- `docker-compose.postgres-local.yaml`
- 各 Compose は `name:` を設定し、プロファイル間でプロジェクト名を分離する

## 2. ディレクトリ配置
```text
.
├── docker-compose.athena-local.yaml
├── docker-compose.hybrid-aws.yaml
├── docker-compose.postgres-local.yaml
├── docker/
│   ├── athena-local/
│   │   ├── grafana/provisioning/
│   │   ├── trino/etc/
│   │   ├── trino/init/
│   │   ├── hive/conf/
│   │   └── minio/
│   │       ├── init/
│   │       └── seed/
│   ├── hybrid-aws/
│   │   └── grafana/provisioning/
│   └── postgres-local/
│       ├── grafana/provisioning/
│       └── postgres/init/001_init.sql
├── plugins/
│   ├── app/<app-plugin-id>/
│   ├── panel/<panel-plugin-id>/
│   ├── datasource/<datasource-plugin-id>/
│   └── ...
└── .env
```

## 3. コンテナ設計
### 3.1 共通
- Grafana image: `grafana/grafana:latest`
- Grafana port:
  - athena-local: `3000:3000`
  - postgres-local: `3001:3000`
  - hybrid-aws: `3000:3000`
- Grafana volume: 開発対象 plugin のみを個別に Grafana plugins ディレクトリへマウント
  - app plugin は `plugins/app/<plugin-id>/dist` をマウント（watch build 出力）
- Grafana volume: `docker/<profile>/grafana/provisioning` を provisioning パスへマウント

### 3.2 ローカルオンリー
- Trino コンテナ
- Trino 初期化ジョブ（CSV/JSON/Parquet テーブル作成）
- Hive Metastore コンテナ
- MinIO コンテナ
- MinIO 初期化ジョブ（バケット作成、seed データ投入）

### 3.3 クラウドハイブリッド
- Grafana コンテナのみ（Athena/S3 は AWS マネージド）
- Athena datasource は `static key` を利用

### 3.4 PostgreSQL ローカル
- PostgreSQL コンテナ
- 初期 SQL: `docker/postgres-local/postgres/init/001_init.sql`

## 4. 環境変数
- `GF_SECURITY_ADMIN_USER`
- `GF_SECURITY_ADMIN_PASSWORD`
- `GF_PLUGINS_ALLOW_LOADING_UNSIGNED_PLUGINS`
- `AWS_REGION`
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `ATHENA_WORKGROUP`
- `ATHENA_OUTPUT_LOCATION`
- `MINIO_ROOT_USER`
- `MINIO_ROOT_PASSWORD`

## 5. 初期データ配置
- PostgreSQL: `docker/postgres-local/postgres/init/001_init.sql`
- MinIO CSV: `docker/athena-local/minio/seed/csv/*.csv`
- MinIO JSON: `docker/athena-local/minio/seed/json/*.json`
- MinIO Parquet:
  - 任意 seed: `docker/athena-local/minio/seed/parquet/*.parquet`
  - bootstrap 生成: `s3://datalake/parquet/iot_sensor`（`trino-init`）

## 6. 既知事項
- Athena query 実行には S3 の query result location が必須。
- Athena datasource と Trino は API 互換でないため、ローカルオンリーでは Trino datasource を使用する。
