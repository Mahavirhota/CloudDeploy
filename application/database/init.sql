-- CloudDeploy PostgreSQL initialization script
CREATE TABLE IF NOT EXISTS items (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(120) NOT NULL,
    description TEXT,
    status      VARCHAR(32) NOT NULL DEFAULT 'active'
                CHECK (status IN ('active', 'inactive', 'archived')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_items_name ON items (name);
CREATE INDEX IF NOT EXISTS idx_items_status ON items (status);

INSERT INTO items (name, description, status)
SELECT v.name, v.description, v.status
FROM (VALUES
    ('api-gateway', 'FastAPI backend behind Nginx reverse proxy', 'active'),
    ('postgres-db', 'Primary PostgreSQL relational datastore', 'active'),
    ('monitoring-stack', 'Prometheus metrics and Grafana dashboards', 'active')
) AS v(name, description, status)
WHERE NOT EXISTS (SELECT 1 FROM items);
