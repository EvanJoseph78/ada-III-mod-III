# MovieFlix Analytics

Aplicação para cadastro e avaliação de filmes com análise dos dados gerados.

## Estrutura

- `backend/` contém a aplicação Spring Boot e o modelo de dados.
- `frontend/` é reservado para a interface web de filmes e avaliações.
- O `pom.xml` da raiz agrega o módulo Maven do backend.

### Organização do backend

`MovieFlixApplication` fica em `com.ada.movieflix`. Os modelos JPA ficam
nos pacotes `filme`, `usuario` e `avaliacao`.

Cada funcionalidade receberá suas classes conforme for implementada. Os
controllers Spring MVC tratarão as requisições HTTP e usarão DTOs para os
dados da API. Os serviços coordenarão as operações e os repositórios Spring
Data JPA consultarão e gravarão os dados. A interface web ficará em `frontend/`.

## Executar localmente

Com Java 21 e Maven, execute `mvn verify` para compilar e empacotar a aplicação.

Para iniciar a aplicação, disponibilize um banco PostgreSQL. Configure
`MOVIEFLIX_DB_URL`, `MOVIEFLIX_DB_USER` e `MOVIEFLIX_DB_PASSWORD` conforme o
banco. O endereço padrão é `jdbc:postgresql://localhost:5432/movieflix` e o
usuário padrão é `movieflix`.

Execute `mvn -pl backend spring-boot:run` e consulte `http://localhost:8080/actuator/health`.

## API de filmes

| Método e rota | Resultado |
| --- | --- |
| `POST /api/filmes` | Cadastra um filme e retorna `201 Created` com o filme e o cabeçalho `Location` |
| `GET /api/filmes` | Lista os filmes cadastrados em ordem de ID |
| `GET /api/filmes/{id}` | Consulta um filme pelo ID e retorna `404` se ele não existir |

Envie `Content-Type: application/json` no cadastro. Exemplo de corpo:

```json
{"titulo":"Central do Brasil","genero":"Drama","ano":1998}
```

O cadastro exige título e gênero de até 255 caracteres e um ano inteiro
positivo. Requisições inválidas recebem `400 Bad Request`.

### Usuários fictícios

Depois de iniciar a aplicação e criar as tabelas, execute o script abaixo
no banco de demonstração. É possível reexecutar a carga sem duplicar os usuários.

```sh
psql -h localhost -U movieflix -d movieflix -v ON_ERROR_STOP=1 -f backend/sql/usuarios-demonstracao.sql
```

## Modelo operacional

| Entidade | Campos |
| --- | --- |
| Filme | ID, título, gênero e ano |
| Usuário | ID, nome fictício, data de nascimento e país em código ISO de duas letras |
| Avaliação | ID, filme, usuário, nota inteira de 1 a 5 e instante da avaliação |

Cada avaliação referencia um filme e um usuário. Para agrupar por faixa etária,
calcule a idade do usuário na data UTC da avaliação.
