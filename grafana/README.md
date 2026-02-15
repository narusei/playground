# Grafana Plugin Dev Environment

This repository is scaffolded from docs under `docs/` and now includes:
- 3 Docker Compose profiles (athena-local / hybrid-aws / postgres-local)
- Grafana datasource + dashboard provisioning
- MinIO bucket bootstrap and seed upload
- A generated app plugin scaffold at `plugins/app/sample-sample-app`

## Structure
- `docker-compose.*.yaml`: runtime profiles in repository root
- `docker/athena-local/grafana/provisioning/`: datasource/dashboard provisioning
- `docker/athena-local/trino/etc/`: Trino config
- `docker/postgres-local/postgres/init/`: PostgreSQL init SQL
- `docker/athena-local/minio/init/`: MinIO bootstrap scripts
- `docker/athena-local/minio/seed/`: seed data
- `plugins/app/<plugin-id>/`: app plugin sources
- `plugins/panel/<plugin-id>/`: panel plugin sources
- `plugins/datasource/<plugin-id>/`: datasource plugin sources


## Quick Start
1. Create runtime env
```bash
cp .env.example .env
```
2. Start plugin watch build (hot reload)
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env --profile dev up -d sample-app-dev
```
3. Start one profile
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env up -d
```
4. Check running services
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env ps
```
5. Open Grafana at `http://localhost:3000`

Profile notes:
- `athena-local`: Grafana `http://localhost:3000`
- `postgres-local`: Grafana `http://localhost:3001`
- `hybrid-aws`: Grafana `http://localhost:3000`

## Local-Only Data (Object Storage)
- MinIO seed data includes IoT-style time-series files:
  - `docker/athena-local/minio/seed/csv/iot_sensor/data.csv`
  - `docker/athena-local/minio/seed/json/iot_sensor/data.json`
- Trino bootstrap creates external table:
  - `hive.default.iot_sensor_csv`
  - `hive.default.iot_sensor_json`
  - `hive.default.iot_sensor_parquet` (generated from CSV by bootstrap)
  - Location: `s3://datalake/csv/iot_sensor`
- Sample dashboard panel queries this table via Trino datasource.

Run bootstrap manually (if needed):
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env run --rm trino-init
```

Verify from Trino:
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env exec -T trino trino --execute "SELECT ts, sensor_id, temperature_c, humidity_pct FROM hive.default.iot_sensor_csv ORDER BY ts, sensor_id"
```

```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env exec -T trino trino --execute "SELECT ts, sensor_id, temperature_c, humidity_pct FROM hive.default.iot_sensor_json ORDER BY ts, sensor_id"
```

```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env exec -T trino trino --execute "SELECT ts, sensor_id, temperature_c, humidity_pct FROM hive.default.iot_sensor_parquet ORDER BY ts, sensor_id"
```

## PostgreSQL Local Profile
Start:
```bash
docker compose -f docker-compose.postgres-local.yaml --env-file .env up -d
```

Check:
```bash
docker compose -f docker-compose.postgres-local.yaml --env-file .env ps
```

Grafana URL:
- `http://localhost:3001`

## Cleanup Commands
Use `down` to stop and remove containers/networks for the selected profile.

athena-local:
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env down
```

hybrid-aws:
```bash
docker compose -f docker-compose.hybrid-aws.yaml --env-file .env down
```

postgres-local:
```bash
docker compose -f docker-compose.postgres-local.yaml --env-file .env down
```

postgres-local (remove volumes too, resets DB data):
```bash
docker compose -f docker-compose.postgres-local.yaml --env-file .env down -v
```

If you previously switched profiles before `name:` was added in compose files, you can clean old orphaned containers:
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env down --remove-orphans
docker compose -f docker-compose.postgres-local.yaml --env-file .env down --remove-orphans
docker compose -f docker-compose.hybrid-aws.yaml --env-file .env down --remove-orphans
```

## Plugin Development
`node`/`npm` are not required on the host if you use Dockerized Node.

Run watch build (hot reload-ready):
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env --profile dev up -d sample-app-dev
```

View watch logs:
```bash
docker compose -f docker-compose.athena-local.yaml --env-file .env --profile dev logs -f sample-app-dev
```

Mount policy:
- Grafana containers mount build output only:
  - `plugins/app/sample-sample-app/dist -> /var/lib/grafana/plugins/sample-sample-app`
- Official/marketplace plugins are installed at runtime via `GF_INSTALL_PLUGINS` and do not require host volume mounts.

Stop plugin watch build:
- `docker compose -f docker-compose.athena-local.yaml --env-file .env --profile dev stop sample-app-dev`

## Design Docs
- `docs/grafana-plugin-dev-environment-design.md`
- `docs/02-services/grafana-dev-environment/logical/overview.md`
- `docs/02-services/grafana-dev-environment/physical/docker-compose-spec.md`
- `docs/02-services/grafana-dev-environment/development/plugin-development-workflow.md`
- `docs/planning/grafana-dev-environment-implementation-plan.md`
