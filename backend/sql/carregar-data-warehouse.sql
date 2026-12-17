BEGIN;

SELECT pg_advisory_xact_lock(hashtext('movieflix.dw.load'));
CREATE SCHEMA IF NOT EXISTS dw;

CREATE TABLE IF NOT EXISTS dw.movies (
    movie_id bigint PRIMARY KEY CHECK (movie_id > 0),
    title text NOT NULL CHECK (btrim(title) <> ''),
    genre text NOT NULL CHECK (btrim(genre) <> ''),
    release_year integer NOT NULL CHECK (release_year > 0)
);

CREATE TABLE IF NOT EXISTS dw.users (
    user_id bigint PRIMARY KEY CHECK (user_id > 0),
    name text NOT NULL CHECK (btrim(name) <> ''),
    birth_date date NOT NULL,
    country text NOT NULL CHECK (country ~ '^[A-Z]{2}$')
);

CREATE TABLE IF NOT EXISTS dw.ratings (
    rating_id bigint PRIMARY KEY CHECK (rating_id > 0),
    movie_id bigint NOT NULL REFERENCES dw.movies (movie_id),
    user_id bigint NOT NULL REFERENCES dw.users (user_id),
    score integer NOT NULL CHECK (score BETWEEN 1 AND 5),
    rated_at timestamptz NOT NULL
);

CREATE TEMP TABLE stage_movies (LIKE dw.movies INCLUDING ALL) ON COMMIT DROP;
CREATE TEMP TABLE stage_users (LIKE dw.users INCLUDING ALL) ON COMMIT DROP;
CREATE TEMP TABLE stage_ratings (LIKE dw.ratings INCLUDING ALL) ON COMMIT DROP;

\copy stage_movies (movie_id, title, genre, release_year) FROM 'movies.csv' WITH (FORMAT csv, HEADER MATCH, ENCODING 'UTF8')
\copy stage_users (user_id, name, birth_date, country) FROM 'users.csv' WITH (FORMAT csv, HEADER MATCH, ENCODING 'UTF8')
\copy stage_ratings (rating_id, movie_id, user_id, score, rated_at) FROM 'ratings.csv' WITH (FORMAT csv, HEADER MATCH, ENCODING 'UTF8')

INSERT INTO dw.movies AS target (movie_id, title, genre, release_year)
SELECT movie_id, title, genre, release_year FROM stage_movies
ON CONFLICT (movie_id) DO UPDATE
SET title = EXCLUDED.title, genre = EXCLUDED.genre, release_year = EXCLUDED.release_year
WHERE (target.title, target.genre, target.release_year)
    IS DISTINCT FROM (EXCLUDED.title, EXCLUDED.genre, EXCLUDED.release_year);

INSERT INTO dw.users AS target (user_id, name, birth_date, country)
SELECT user_id, name, birth_date, country FROM stage_users
ON CONFLICT (user_id) DO UPDATE
SET name = EXCLUDED.name, birth_date = EXCLUDED.birth_date, country = EXCLUDED.country
WHERE (target.name, target.birth_date, target.country)
    IS DISTINCT FROM (EXCLUDED.name, EXCLUDED.birth_date, EXCLUDED.country);

INSERT INTO dw.ratings AS target (rating_id, movie_id, user_id, score, rated_at)
SELECT rating_id, movie_id, user_id, score, rated_at FROM stage_ratings
ON CONFLICT (rating_id) DO UPDATE
SET movie_id = EXCLUDED.movie_id, user_id = EXCLUDED.user_id,
    score = EXCLUDED.score, rated_at = EXCLUDED.rated_at
WHERE (target.movie_id, target.user_id, target.score, target.rated_at)
    IS DISTINCT FROM (EXCLUDED.movie_id, EXCLUDED.user_id, EXCLUDED.score, EXCLUDED.rated_at);

COMMIT;
