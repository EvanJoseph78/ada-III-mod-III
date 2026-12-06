# MovieFlix Analytics

Aplicação para cadastro e avaliação de filmes com análise dos dados gerados.

## Estrutura

- `backend/` contém a aplicação Spring Boot e o modelo de dados.
- `frontend/` contém a [interface Angular](frontend/README.md) de filmes e avaliações.
- O `pom.xml` da raiz agrega o módulo Maven do backend.

### Organização do backend

`MovieFlixApplication` fica em `com.ada.movieflix`. Os modelos JPA ficam
nos pacotes `filme`, `usuario` e `avaliacao`.

Cada funcionalidade receberá suas classes conforme for implementada. Os
controllers Spring MVC tratarão as requisições HTTP e usarão DTOs para os
dados da API. Os serviços coordenarão as operações e os repositórios Spring
Data JPA consultarão e gravarão os dados. A interface web ficará em `frontend/`.

## Executar a aplicação completa

No Windows, deixe o Docker Desktop em execução. Com Java 21, Maven e
Node.js 22.12 ou superior na série 22, execute na raiz:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\dev.ps1
```

O script prepara o backend e o Angular, inicia PostgreSQL no Docker e
carrega os usuários fictícios. Abra `http://localhost:4200`.
O backend responde na porta 8080. O Docker escolhe uma porta local livre
para o banco, e o script mostra a porta no terminal. Pressione **Ctrl+C**
para encerrar. O volume preserva os filmes e as avaliações entre execuções.

## Executar somente o backend

Com Java 21 e Maven, execute `mvn verify` para compilar e empacotar a aplicação.

Para iniciar a aplicação, disponibilize um banco PostgreSQL. Configure
`MOVIEFLIX_DB_URL`, `MOVIEFLIX_DB_USER` e `MOVIEFLIX_DB_PASSWORD` conforme o
banco. O endereço padrão é `jdbc:postgresql://localhost:5432/movieflix` e o
usuário padrão é `movieflix`.

Execute `mvn -pl backend spring-boot:run` e consulte `http://localhost:8080/actuator/health`.

## API de filmes e avaliações

| Método e rota | Resultado |
| --- | --- |
| `POST /api/filmes` | Cadastra um filme e retorna `201 Created` com o filme e o cabeçalho `Location` |
| `GET /api/filmes` | Lista os filmes cadastrados em ordem de ID |
| `GET /api/filmes/{id}` | Consulta um filme pelo ID e retorna `404` se ele não existir |
| `GET /api/usuarios` | Lista IDs e nomes dos usuários para o formulário de avaliação |
| `POST /api/avaliacoes` | Registra uma avaliação e retorna `201 Created` e o cabeçalho `Location` |
| `GET /api/avaliacoes/{id}` | Consulta uma avaliação pelo ID |

Envie `Content-Type: application/json` no cadastro. Exemplo de corpo:

```json
{"titulo":"Central do Brasil","genero":"Drama","ano":1998}
```

O cadastro exige título e gênero de até 255 caracteres e um ano inteiro
positivo. Requisições inválidas recebem `400 Bad Request`.

Para avaliar, envie `filmeId`, `usuarioId` e `nota` ao endpoint de
avaliações. Use os IDs retornados pelas listas. A nota deve ser um inteiro
de 1 a 5. A API retorna `400` para dados inválidos e `404` quando o filme ou
o usuário não existe. Use [movieflix.http](docs/movieflix.http) para testar as rotas.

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
