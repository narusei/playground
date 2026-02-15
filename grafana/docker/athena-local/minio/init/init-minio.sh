#!/bin/sh
set -eu

echo "Waiting for MinIO to become reachable..."
until mc alias set local http://minio:9000 "$MINIO_ROOT_USER" "$MINIO_ROOT_PASSWORD"; do
  sleep 2
done

mc mb --ignore-existing "local/$MINIO_BUCKET"
mc cp --recursive /seed/csv "local/$MINIO_BUCKET/"
mc cp --recursive /seed/json "local/$MINIO_BUCKET/"
if [ -d /seed/parquet ]; then
  mc cp --recursive /seed/parquet "local/$MINIO_BUCKET/" || true
fi

echo "MinIO bootstrap completed for bucket: $MINIO_BUCKET"
