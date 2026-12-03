CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE parking (
  id   BIGINT PRIMARY KEY,
  name TEXT,
  geom GEOGRAPHY(Point, 4326) NOT NULL
);

CREATE TABLE spots (
  id       UUID PRIMARY KEY,
  user_id  TEXT NOT NULL,
  note     TEXT CHECK (char_length(note) <= 200),
  geom     GEOGRAPHY(Point, 4326) NOT NULL,
  saved_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX parking_geom_idx ON parking USING GIST (geom);
CREATE INDEX spots_user_idx ON spots (user_id, saved_at DESC);