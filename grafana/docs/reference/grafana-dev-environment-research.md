# Grafana 開発環境調査メモ（一次情報）

## 1. 目的
Grafana プラグイン開発環境の設計を、公式情報に基づいて補強する。

## 2. 調査結果
- Grafana Plugin Tools は `@grafana/create-plugin` と Docker Compose 開発環境を提供している。
- app plugin チュートリアルは `npm run dev` + `docker compose up` を標準フローとして示している。
- Docker 開発環境では開発モードにより未署名プラグインの読み込みが可能。
- Athena datasource は OSS Grafana で複数の認証方式を提供し、`Access and secret key` が利用可能。
- Trino Hive connector は Hive Metastore と file system 設定が必要。
- Trino の S3 file system は MinIO 互換がテスト対象に含まれる。
- Athena のデータ形式として CSV/JSON/Parquet を含む各形式がサポートされる。

## 3. 設計への反映
- ローカルオンリー構成を `Trino + Hive Metastore + MinIO` とする。
- AWS ハイブリッド認証は `static key` を採用する。
- MinIO seed データとして `csv/json/parquet` を採用する。

## 4. 設計書駆動開発の提案
1. ADR を採用する
- 理由: 重要判断（例: なぜ Hive を選んだか）を履歴化し、後から変更理由を追跡できる。
- 実装: `docs/reference/adr/` に MADR 形式で保存。

2. ドキュメント更新を PR の必須条件にする
- ルール: `docker/`, `plugins/`, `provisioning/` の変更がある PR は、`docs/` の対応更新を必須化。
- 効果: 実装と設計の乖離を防ぐ。

3. 図をコード管理する
- ルール: Mermaid でデータフロー図を `docs/` に置く。
- 効果: 差分レビュー可能で設計の同期が容易。

4. planning をリリース判定の基準にする
- ルール: `docs/planning/*` の完了条件を満たした場合のみ「設計完了」とする。
- 効果: 実行可能な設計書として維持できる。

## 5. 参照リンク
- Grafana Plugin Tools: https://grafana.com/developers/plugin-tools
- Build an app plugin: https://grafana.com/developers/plugin-tools/tutorials/build-an-app-plugin
- Set up Docker dev environment: https://grafana.com/developers/plugin-tools/set-up/set-up-docker
- Athena datasource docs: https://grafana.com/docs/plugins/grafana-athena-datasource/latest/
- Trino Hive connector: https://trino.io/docs/current/connector/hive.html
- Trino S3 file system support: https://trino.io/docs/current/object-storage/file-system-s3.html
- Trino metastore docs: https://trino.io/docs/current/object-storage/metastores.html
- Athena supported data formats: https://docs.aws.amazon.com/athena/latest/ug/supported-serdes.html
- Docs as Code: https://www.writethedocs.org/guide/docs-as-code.html
- DocOps: https://www.writethedocs.org/guide/doc-ops.html
- MADR: https://adr.github.io/madr/
