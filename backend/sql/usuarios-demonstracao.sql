BEGIN;

LOCK TABLE usuarios IN SHARE ROW EXCLUSIVE MODE;

INSERT INTO usuarios (nome, data_nascimento, pais)
SELECT dados.nome, dados.data_nascimento, dados.pais
FROM (VALUES
    ('Naruto Uzumaki', DATE '2006-02-14', 'BR'),
    ('Uchiha Itachi', DATE '1995-09-21', 'BR'),
    ('Namikaze Minato', DATE '1981-04-08', 'PT'),
    ('Senju Hashirama', DATE '1964-11-30', 'AR')
) AS dados (nome, data_nascimento, pais)
WHERE NOT EXISTS (
    SELECT 1
    FROM usuarios
    WHERE usuarios.nome = dados.nome
      AND usuarios.data_nascimento = dados.data_nascimento
      AND usuarios.pais = dados.pais
);

COMMIT;
