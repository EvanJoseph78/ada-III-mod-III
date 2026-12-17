\echo 'Top 10 filmes mais bem avaliados por gênero'
SELECT genre, position, title, rating_count, round(average_score, 2) AS average_score
FROM mart.top_movies_by_genre
ORDER BY genre, position;

\echo 'Nota média por faixa etária'
SELECT age_group, rating_count, round(average_score, 2) AS average_score
FROM mart.scores_by_age_group
ORDER BY age_group;

\echo 'Número de avaliações por país'
SELECT country, rating_count, distinct_movies_rated
FROM mart.ratings_by_country
ORDER BY rating_count DESC, country;

\echo 'Top 5 filmes mais populares pela quantidade de avaliações'
SELECT movie_id, title, genre, rating_count, round(average_score, 2) AS average_score
FROM mart.movie_scores
ORDER BY rating_count DESC, average_score DESC, movie_id
LIMIT 5;

\echo 'Gênero com a melhor avaliação média'
SELECT genre, rating_count, round(average_score, 2) AS average_score
FROM mart.scores_by_genre
ORDER BY average_score DESC, rating_count DESC, genre
LIMIT 1;

\echo 'País com mais avaliações'
SELECT country, rating_count, distinct_movies_rated
FROM mart.ratings_by_country
ORDER BY rating_count DESC, country
LIMIT 1;
