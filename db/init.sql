CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE feature (
  id         bigserial PRIMARY KEY,
  source     text NOT NULL,
  kind       text NOT NULL,
  name       text,
  geom       geometry(Point, 4326) NOT NULL,
  props      jsonb DEFAULT '{}',
  updated_at timestamptz DEFAULT now()
);
CREATE INDEX feature_geom_idx ON feature USING gist (geom);
CREATE INDEX feature_source_idx ON feature (source, kind);

INSERT INTO feature (source, kind, name, geom, props) VALUES
 ('demo','poi','Capitole',              ST_SetSRID(ST_MakePoint(1.4442, 43.6045),4326), '{"note":"test 1"}'),
 ('demo','poi','Basilique Saint-Sernin',ST_SetSRID(ST_MakePoint(1.4416, 43.6082),4326), '{"note":"test 2"}'),
 ('demo','poi','Gare Matabiau',         ST_SetSRID(ST_MakePoint(1.4537, 43.6111),4326), '{"note":"test 3"}'),
 ('demo','poi','Pont Neuf',             ST_SetSRID(ST_MakePoint(1.4378, 43.5956),4326), '{"note":"test 4"}'),
 ('demo','poi','Cité de l''espace',     ST_SetSRID(ST_MakePoint(1.4930, 43.5873),4326), '{"note":"test 5"}');