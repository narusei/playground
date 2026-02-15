# Grafana 開発環境 論理設計

## 1. 目的
Grafana プラグイン開発をローカル中心で実施するため、用途別に 3 つの実行構成を定義する。

1. ローカルオンリー: Grafana + Trino + MinIO + Hive Metastore
2. クラウドハイブリッド: Grafana + AWS Athena/S3
3. PostgreSQL ローカル: Grafana + PostgreSQL

最優先は 1（ローカルオンリー）。

## 2. スコープ
- 対象: Grafana アプリケーションプラグイン開発
- 対象外: datasource/panel プラグインの個別実装

## 3. 論理コンポーネント
- Grafana: 可視化・プラグイン実行基盤
- Plugin Workspace: app plugin ソース管理領域
- Trino: ローカル SQL 実行エンジン
- Hive Metastore: Trino Hive カタログのメタデータ管理
- MinIO: S3 互換オブジェクトストレージ（初期データ配置先）
- PostgreSQL: ローカル RDB データソース検証
- AWS Athena/S3: ハイブリッド検証先

## 4. データフロー
### 4.1 ローカルオンリー
1. 初期データ（CSV/JSON/Parquet）を MinIO に投入
2. Hive Metastore でテーブルメタデータを管理
3. Trino が MinIO 上データをクエリ
4. Grafana が Trino datasource で可視化
5. app plugin を Grafana にマウントして開発検証

主な Trino テーブル:
- `hive.default.iot_sensor_csv`
- `hive.default.iot_sensor_json`
- `hive.default.iot_sensor_parquet`

### 4.2 クラウドハイブリッド
1. S3 上データを Athena でクエリ
2. Grafana Athena datasource で可視化
3. 認証方式は `static key` を採用

### 4.3 PostgreSQL ローカル
1. 初期 SQL でスキーマ・データを投入
2. Grafana PostgreSQL datasource（`postgres-local`）で可視化
3. app plugin と合わせて UI 検証

## 5. 制約
- Docker / Docker Compose 前提
- Grafana は `latest` タグ採用
- ローカルオンリーでは Athena datasource を使わず、Trino datasource を使う

## 6. 設計決定
- Trino カタログ: `Hive + MinIO`
- AWS 認証: `static key`
- プラグイン優先度: `app plugin` のみ
- PostgreSQL は初期データ投入まで設計対象
