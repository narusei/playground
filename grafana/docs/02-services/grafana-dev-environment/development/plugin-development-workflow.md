# Grafana 開発環境 開発運用

## 1. 対象
- 対象: app / datasource / panel plugin 開発

## 2. 開発ワークフロー
1. `plugins/app/<plugin-id>/` または `plugins/datasource/<plugin-id>/` または `plugins/panel/<plugin-id>/` に `@grafana/create-plugin` で雛形作成
2. 依存解決後、`npm run dev` で watch ビルド
3. Docker Compose で Grafana 起動
4. Grafana UI で app plugin の有効化と動作確認

実行例（athena-local）:
- watch ビルド: `docker compose -f docker-compose.athena-local.yaml --env-file .env --profile dev up -d sample-app-dev`
- Grafana 起動: `docker compose -f docker-compose.athena-local.yaml --env-file .env up -d`

## 3. 運用ルール
- app plugin はプラグインごとに独立管理（依存を共有しない）
- 未署名プラグインは開発環境のみ許可
- datasource 定義は provisioning でコード化

## 4. 設計書駆動の実行ルール
- 実装前に `logical` と `physical` の該当ドキュメント更新を必須化
- Docker 構成変更時は `planning` の実装計画を更新
- 重要判断は ADR として `reference/adr/` に記録

## 5. ADR テンプレート
- テンプレートは `docs/reference/adr/0000-use-madr-for-architecture-decisions.md` を起点に利用する
