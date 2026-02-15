CREATE TABLE IF NOT EXISTS sample_metrics (
  id SERIAL PRIMARY KEY,
  metric_name TEXT NOT NULL,
  metric_value NUMERIC NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO sample_metrics (metric_name, metric_value)
VALUES
  ('cpu_usage', 42.1),
  ('memory_usage', 68.4),
  ('disk_usage', 55.0);
