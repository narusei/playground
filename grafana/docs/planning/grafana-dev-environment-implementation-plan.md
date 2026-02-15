# Grafana 開発環境 実装計画

## 1. フェーズ
1. Compose 3 種と共通 `.env.example` 作成
2. Grafana provisioning（datasource auto setup）作成
3. app plugin 雛形作成
4. PostgreSQL 初期 SQL 配置
5. MinIO 初期 seed データ配置（CSV/JSON/Parquet）
6. README と docs の相互リンク整備

## 2. 完了条件
- 3 構成が起動できる
- app plugin を Grafana で認識できる
- Trino/MinIO からデータ参照できる
- PostgreSQL 初期データが参照できる
- Athena datasource（hybrid）が接続確認できる

## 3. リスク
- `latest` タグにより将来の再現性が低下する
- Athena 接続は AWS 側権限と query result location に依存する

## 4. TODO
- TODO: 3 構成それぞれのヘルスチェック定義を追加する
