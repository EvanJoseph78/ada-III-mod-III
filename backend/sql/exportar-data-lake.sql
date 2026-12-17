BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL TIME ZONE 'UTC';
SET LOCAL DateStyle = 'ISO, YMD';
\copy (SELECT id AS movie_id, titulo AS title, genero AS genre, ano AS release_year FROM filmes ORDER BY id) TO 'movies.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy (SELECT id AS user_id, nome AS name, data_nascimento AS birth_date, pais AS country FROM usuarios ORDER BY id) TO 'users.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
\copy (SELECT id AS rating_id, filme_id AS movie_id, usuario_id AS user_id, nota AS score, avaliada_em AS rated_at FROM avaliacoes ORDER BY id) TO 'ratings.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8')
COMMIT;
