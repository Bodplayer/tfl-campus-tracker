CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    email         TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE buildings (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE rooms (
    id          SERIAL PRIMARY KEY,
    building_id INT NOT NULL REFERENCES buildings(id),
    name        TEXT NOT NULL,
    capacity    INT CHECK (capacity > 0),
    UNIQUE (building_id, name)
);

CREATE TABLE room_checkins (
    id         BIGSERIAL PRIMARY KEY,
    room_id    INT NOT NULL REFERENCES rooms(id),
    user_id    INT REFERENCES users(id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    expires_at TIMESTAMPTZ NOT NULL DEFAULT now() + interval '2 hours',
    ended_at   TIMESTAMPTZ
);

CREATE UNIQUE INDEX one_active_checkin_per_room
    ON room_checkins (room_id) WHERE ended_at IS NULL;

CREATE VIEW room_status AS
SELECT r.id, r.name, b.name AS building, r.capacity,
       c.id IS NOT NULL AS occupied,
       c.expires_at
FROM rooms r
JOIN buildings b ON b.id = r.building_id
LEFT JOIN room_checkins c
       ON c.room_id = r.id
      AND c.ended_at IS NULL
      AND c.expires_at > now();

CREATE TABLE line_status_current (
    line_id    TEXT PRIMARY KEY,
    name       TEXT NOT NULL,
    severity   INT NOT NULL,
    status     TEXT NOT NULL,
    reason     TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE line_status_history (
    id         BIGSERIAL PRIMARY KEY,
    line_id    TEXT NOT NULL,
    severity   INT NOT NULL,
    status     TEXT NOT NULL,
    reason     TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ON line_status_history (line_id, changed_at DESC);

CREATE TABLE saved_stops (
    user_id INT NOT NULL REFERENCES users(id),
    stop_id TEXT NOT NULL,
    label   TEXT,
    PRIMARY KEY (user_id, stop_id)
);