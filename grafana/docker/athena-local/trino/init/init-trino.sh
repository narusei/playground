#!/bin/sh
set -eu

echo "Waiting for Trino to become ready..."
until trino --server http://trino:8080 --execute "SELECT 1" >/dev/null 2>&1; do
  sleep 2
done

trino --server http://trino:8080 --execute "CREATE SCHEMA IF NOT EXISTS hive.default"

trino --server http://trino:8080 --execute "DROP TABLE IF EXISTS hive.default.iot_sensor_csv"
trino --server http://trino:8080 --execute "
CREATE TABLE hive.default.iot_sensor_csv (
  ts varchar,
  sensor_id varchar,
  temperature_c varchar,
  humidity_pct varchar
)
WITH (
  external_location = 's3://datalake/csv/iot_sensor',
  format = 'CSV',
  skip_header_line_count = 1
)
"

trino --server http://trino:8080 --execute "DROP TABLE IF EXISTS hive.default.iot_sensor_json"
trino --server http://trino:8080 --execute "
CREATE TABLE hive.default.iot_sensor_json (
  ts varchar,
  sensor_id varchar,
  temperature_c double,
  humidity_pct double
)
WITH (
  external_location = 's3://datalake/json/iot_sensor',
  format = 'JSON'
)
"

trino --server http://trino:8080 --execute "DROP TABLE IF EXISTS hive.default.iot_sensor_parquet"
trino --server http://trino:8080 --execute "
CREATE TABLE hive.default.iot_sensor_parquet (
  ts timestamp(3),
  sensor_id varchar,
  temperature_c double,
  humidity_pct double
)
WITH (
  external_location = 's3://datalake/parquet/iot_sensor',
  format = 'PARQUET'
)
"

trino --server http://trino:8080 --execute "
INSERT INTO hive.default.iot_sensor_parquet
SELECT
  from_iso8601_timestamp(ts) AS ts,
  sensor_id,
  CAST(temperature_c AS double) AS temperature_c,
  CAST(humidity_pct AS double) AS humidity_pct
FROM hive.default.iot_sensor_csv
"

echo "Trino bootstrap completed:"
echo "  - hive.default.iot_sensor_csv"
echo "  - hive.default.iot_sensor_json"
echo "  - hive.default.iot_sensor_parquet"
