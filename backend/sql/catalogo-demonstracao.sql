BEGIN;

LOCK TABLE filmes, avaliacoes IN SHARE ROW EXCLUSIVE MODE;

CREATE TEMP TABLE catalogo_demonstracao ON COMMIT DROP AS
SELECT * FROM (VALUES
    (1, 'Circuito de Papel', 'Ficção científica', 2021),
    (2, 'A Lua de Vidro', 'Ficção científica', 2022),
    (3, 'Vento de Setembro', 'Drama', 2019),
    (4, 'Pátio das Marés', 'Drama', 2023),
    (5, 'Rua dos Girassóis', 'Comédia', 2020),
    (6, 'Um Café para Dois', 'Comédia', 2024),
    (7, 'A Última Estação', 'Suspense', 2018),
    (8, 'Mapa do Silêncio', 'Suspense', 2025),
    (9, 'Vale das Nuvens', 'Animação', 2022),
    (10, 'Os Barcos de Lata', 'Animação', 2024),
    (11, 'Travessia do Norte', 'Aventura', 2021),
    (12, 'Horizonte de Sal', 'Aventura', 2025)
) AS dados(ordem, titulo, genero, ano);

INSERT INTO filmes (titulo, genero, ano)
SELECT dados.titulo, dados.genero, dados.ano
FROM catalogo_demonstracao dados
WHERE NOT EXISTS (
    SELECT 1 FROM filmes f
    WHERE (f.titulo, f.genero, f.ano) = (dados.titulo, dados.genero, dados.ano)
)
ORDER BY dados.ordem;

WITH filmes_demo AS (
    SELECT min(f.id) AS id, dados.ordem
    FROM catalogo_demonstracao dados
    JOIN filmes f USING (titulo, genero, ano)
    GROUP BY dados.ordem
), usuarios_demo AS (
    SELECT min(u.id) AS id, dados.ordem
    FROM (VALUES
        (1, 'Naruto Uzumaki', DATE '2006-02-14', 'BR'),
        (2, 'Uchiha Itachi', DATE '1995-09-21', 'BR'),
        (3, 'Namikaze Minato', DATE '1981-04-08', 'PT'),
        (4, 'Senju Hashirama', DATE '1964-11-30', 'AR')
    ) AS dados(ordem, nome, data_nascimento, pais)
    JOIN usuarios u USING (nome, data_nascimento, pais)
    GROUP BY dados.ordem
), notas AS (
    SELECT filmes_demo.id AS filme_id, usuarios_demo.id AS usuario_id,
           1 + (filmes_demo.ordem + usuarios_demo.ordem * 2) % 5 AS nota,
           TIMESTAMPTZ '2026-12-17 12:00:00+00'
               + filmes_demo.ordem * INTERVAL '1 minute'
               + usuarios_demo.ordem * INTERVAL '1 second' AS avaliada_em
    FROM filmes_demo CROSS JOIN usuarios_demo
    WHERE (filmes_demo.ordem + usuarios_demo.ordem) % 4 <> 0
)
INSERT INTO avaliacoes (filme_id, usuario_id, nota, avaliada_em)
SELECT notas.filme_id, notas.usuario_id, notas.nota, notas.avaliada_em
FROM notas
WHERE NOT EXISTS (
    SELECT 1 FROM avaliacoes a
    WHERE (a.filme_id, a.usuario_id, a.avaliada_em) =
          (notas.filme_id, notas.usuario_id, notas.avaliada_em)
)
ORDER BY notas.filme_id, notas.usuario_id;

COMMIT;
