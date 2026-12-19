-- db/schema.sql
-- Observação: o users.id é o ID do próprio Discord (64 bits).

CREATE TABLE users (
    id          BIGINT PRIMARY KEY,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE subjects (
    id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name  TEXT NOT NULL UNIQUE,
    CONSTRAINT subjects_name_normalized CHECK (name = lower(btrim(name)))
);

CREATE TABLE study_sessions (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id),
    subject_id  BIGINT NOT NULL REFERENCES subjects(id),
    started_at  TIMESTAMPTZ NOT NULL,
    ended_at    TIMESTAMPTZ NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT study_sessions_period_check CHECK (ended_at > started_at),
    CONSTRAINT study_sessions_user_start_key UNIQUE (user_id, started_at)
);