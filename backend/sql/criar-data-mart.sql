BEGIN;

CREATE SCHEMA IF NOT EXISTS mart;

CREATE OR REPLACE VIEW mart.movie_scores AS
SELECT m.movie_id, m.title, m.genre,
       count(*) AS rating_count,
       avg(r.score) AS average_score
FROM dw.ratings r
JOIN dw.movies m USING (movie_id)
GROUP BY m.movie_id, m.title, m.genre;

CREATE OR REPLACE VIEW mart.top_movies_by_genre AS
SELECT movie_id, title, genre, rating_count, average_score, position
FROM (
    SELECT movie_scores.*,
           row_number() OVER (
               PARTITION BY genre
               ORDER BY average_score DESC, rating_count DESC, movie_id
           ) AS position
    FROM mart.movie_scores
) AS ranked
WHERE position <= 10;

CREATE OR REPLACE VIEW mart.scores_by_age_group AS
WITH ages AS (
    SELECT r.score,
           extract(year FROM age((r.rated_at AT TIME ZONE 'UTC')::date, u.birth_date)) AS age_years
    FROM dw.ratings r
    JOIN dw.users u USING (user_id)
), age_groups AS (
    SELECT score,
           CASE
               WHEN age_years < 0 THEN 'Sem faixa'
               WHEN age_years < 18 THEN '0–17'
               WHEN age_years < 25 THEN '18–24'
               WHEN age_years < 35 THEN '25–34'
               WHEN age_years < 45 THEN '35–44'
               WHEN age_years < 60 THEN '45–59'
               ELSE '60+'
           END AS age_group
    FROM ages
)
SELECT age_group, count(*) AS rating_count, avg(score) AS average_score
FROM age_groups
GROUP BY age_group;

CREATE OR REPLACE VIEW mart.ratings_by_country AS
SELECT u.country, count(*) AS rating_count,
       count(DISTINCT r.movie_id) AS distinct_movies_rated
FROM dw.ratings r
JOIN dw.users u USING (user_id)
GROUP BY u.country;

CREATE OR REPLACE VIEW mart.scores_by_genre AS
SELECT m.genre, count(*) AS rating_count, avg(r.score) AS average_score
FROM dw.ratings r
JOIN dw.movies m USING (movie_id)
GROUP BY m.genre;

COMMIT;
