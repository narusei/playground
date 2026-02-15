# Grafana プラグイン開発環境設計（インデックス）

このドキュメントは入口ページです。詳細は以下の分割ドキュメントを参照してください。

## 設計ドキュメント
- 論理設計: `docs/02-services/grafana-dev-environment/logical/overview.md`
- 物理設計: `docs/02-services/grafana-dev-environment/physical/docker-compose-spec.md`
- 開発運用: `docs/02-services/grafana-dev-environment/development/plugin-development-workflow.md`
- 実装計画: `docs/planning/grafana-dev-environment-implementation-plan.md`
- 調査メモ: `docs/reference/grafana-dev-environment-research.md`
- ADR: `docs/reference/adr/`

## 決定済み事項（要約）
- ローカルオンリー: `Trino + Hive Metastore + MinIO`
- AWS ハイブリッド認証: `static key`
- Grafana バージョン方針: `grafana/grafana:latest`
- プラグイン開発優先: `app plugin`
- 初期データ投入（PostgreSQL SQL）: `docker/postgres-local/postgres/init/001_init.sql`
- 初期データ投入（MinIO seed）: `docker/athena-local/minio/seed/{csv,json,parquet}/`
