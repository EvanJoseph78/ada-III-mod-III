# MovieFlix Analytics

Aplicação para cadastro e avaliação de filmes com análise dos dados gerados.

## Arquitetura

```mermaid
flowchart LR
    Navegador["Navegador"]

    subgraph Compose["Docker Compose"]
        Nginx["Nginx<br/>Arquivos do Angular e proxy reverso"]
        Backend["Spring Boot<br/>API de filmes e avaliações"]

        Nginx -->|"/api/ e /actuator/health"| Backend

        subgraph Banco["PostgreSQL · volume postgres-data"]
            Operacional[("public · Filmes, usuários e avaliações")]
            DW[("dw · Tabelas do Data Warehouse")]
            Mart["mart · Visões analíticas"]
            DW --> Mart
        end

        Backend -->|"JPA / JDBC"| Operacional
    end

    Navegador -->|"HTTP · localhost:8080 por padrão"| Nginx
    Operacional -->|"Exportação via psql"| Lake[("Data Lake · data/lake/*.csv")]
    Lake -->|"Carga transacional"| DW
    Mart --> Resultados["Consultas SQL de negócio"]

    GitHub["GitHub · PR ou push na main"] --> Actions["GitHub Actions<br/>Maven, build Docker e smoke test"]
    Actions -->|"Push na main com testes aprovados"| Hub["Docker Hub · imagem do backend"]
    Hub -.->|"Opção de execução com a imagem publicada"| Backend
```

O backend grava nas tabelas operacionais. Os scripts exportam os CSVs,
carregam o esquema `dw` e consultam as visões do esquema `mart` no
mesmo PostgreSQL. No CI/CD, o smoke test sobe o backend e o PostgreSQL
e verifica `/actuator/health` antes da publicação.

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

## Executar a aplicação com Docker Compose

Para esta opção, use Docker Desktop em execução, Docker Compose v2
com suporte a `--wait` e PowerShell. Execute os comandos na raiz do
repositório:

```powershell
docker compose up -d --build --wait
docker compose cp backend/sql/usuarios-demonstracao.sql db:/tmp/usuarios-demonstracao.sql
docker compose exec -T db psql -U movieflix -d movieflix -v ON_ERROR_STOP=1 -f /tmp/usuarios-demonstracao.sql
```

Abra `http://localhost:8080`. O Nginx serve o Angular e encaminha `/api/`
e `/actuator/health` ao Spring Boot. O Compose aguarda o PostgreSQL ficar
saudável antes de iniciar o backend, e aguarda o backend antes de iniciar
o Nginx. Apenas o Nginx publica uma porta, por padrão no endereço local.

Se a porta 8080 estiver ocupada, defina `$env:MOVIEFLIX_WEB_PORT = '8081'`
antes de subir. O Compose usa uma senha padrão para o banco local.
Para inicializar um volume novo com outra senha, defina
`MOVIEFLIX_DB_PASSWORD` antes de subir.

Execute `docker compose down` para parar a aplicação. O volume
`postgres-data` preserva os dados.

## Executar em desenvolvimento no Windows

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

### Gerar a imagem do backend

Na raiz do repositório, execute:

```powershell
docker build -t movieflix-backend:dev ./backend
```

O Dockerfile compila o projeto com Maven e Java 21. A imagem final executa
o JAR com Java 21 como usuário sem privilégios. Para iniciar o contêiner,
configure as três variáveis de banco descritas acima. Se o PostgreSQL
estiver na mesma rede Docker, use o nome do serviço na URL JDBC.

### Publicar pelo GitHub Actions

Crie o repositório `movieflix-backend` na sua conta do Docker Hub e gere
um token com permissão de escrita. No repositório GitHub, abra
**Settings → Secrets and variables → Actions** e adicione os secrets
`DOCKERHUB_USER` (usuário do Docker Hub) e `DOCKERHUB_TOKEN` (token).

Em pushes para a `main`, após o smoke test, o workflow publica a imagem
`<usuario>/movieflix-backend` com a tag do SHA completo do commit e a tag
`latest`. Pull requests executam o build e o smoke test.

### Executar com a imagem publicada

Em uma sessão nova de PowerShell, use a tag validada abaixo e defina
um nome de projeto único para criar um volume novo para o ensaio.
O Compose baixa o backend publicado e constrói o Nginx com os arquivos
do Angular. Abra `http://localhost:8080` após a inicialização.

```powershell
$env:COMPOSE_PROJECT_NAME = 'movieflix-demo-' + [guid]::NewGuid().ToString('N').Substring(0,8)
$env:MOVIEFLIX_BACKEND_IMAGE = 'docker.io/evanjoseph77/movieflix-backend:9e242d4ab2dc2160c0be8e3ca13afef8a90092d2'
docker compose pull backend
docker compose build nginx
docker compose up -d --no-build --wait
```

A publicação foi conferida com `docker pull` pela tag do commit.
[Execução bem-sucedida no GitHub Actions](https://github.com/EvanJoseph78/ada-III-mod-III/actions/runs/49942509980) · [Tag da imagem no Docker Hub](https://hub.docker.com/r/evanjoseph77/movieflix-backend/tags?name=9e242d4ab2dc2160c0be8e3ca13afef8a90092d2)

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

## Data Lake

[data/lake](data/lake) contém uma amostra fictícia em três arquivos CSV.
`movies.csv` contém os filmes, `users.csv` contém os usuários e
`ratings.csv` relaciona cada avaliação aos IDs do filme e do usuário.
Os arquivos usam UTF-8, cabeçalhos e datas de avaliação em UTC.

Para reproduzir a amostra, suba o backend e o PostgreSQL em um volume de
demonstração. Execute na raiz do projeto:

```powershell
$env:COMPOSE_PROJECT_NAME = 'movieflix-lake-demo'
docker compose up -d --build --wait backend
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\exportar-data-lake.ps1 -PopularDemonstracao
docker compose down
Remove-Item Env:COMPOSE_PROJECT_NAME
```

Em um banco vazio, a carga cria 12 filmes de seis gêneros, quatro usuários
de três países e 36 avaliações. Para exportar os registros existentes sem
inserir a amostra, execute o script sem `-PopularDemonstracao`. Use
`-Destino` para gravar os CSVs em outro diretório. O script substitui os
três arquivos no destino escolhido.

## Data Warehouse

Com o PostgreSQL do Compose em execução, carregue os CSVs em `dw.movies`,
`dw.users` e `dw.ratings`:

```powershell
docker compose up -d --wait db
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\carregar-data-warehouse.ps1
docker compose exec -T db psql -U movieflix -d movieflix -c "SELECT (SELECT count(*) FROM dw.movies) AS filmes, (SELECT count(*) FROM dw.users) AS usuarios, (SELECT count(*) FROM dw.ratings) AS avaliacoes;"
```

O script lê `data/lake` por padrão e aceita `-Origem` para usar outro
diretório. A carga aplica os três CSVs em uma transação. Ela atualiza os IDs
que já existem, insere IDs novos e preserva registros ausentes nos CSVs.
Uma linha inválida, um ID duplicado no mesmo arquivo ou uma referência
inexistente faz a transação inteira falhar.

## Data Mart

Após carregar o Data Warehouse, crie as visões do esquema `mart` e execute
as consultas na raiz do repositório:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\consultar-data-mart.ps1
```

O script mostra o top 10 por gênero, a nota média por faixa etária, as
avaliações por país, o top 5 por popularidade, o gênero com maior média
e o país com mais avaliações.

A popularidade é medida pelo número de avaliações. A média por gênero
considera cada avaliação individualmente. A faixa etária usa a idade na
data UTC da avaliação. O ranking de países usa o país dos avaliadores e
a quantidade de avaliações como indicador de interação.

## Demonstração ponta a ponta

Em um volume de demonstração novo, suba a aplicação via Compose e crie a
carga inicial. Use a mesma sessão de PowerShell usada para subir o Compose.

```powershell
$lake = Join-Path $env:TEMP ('movieflix-demo-' + [guid]::NewGuid().ToString('N'))
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\exportar-data-lake.ps1 -PopularDemonstracao -Destino $lake
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\carregar-data-warehouse.ps1 -Origem $lake
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\consultar-data-mart.ps1
```

Acesse o Nginx e registre uma nota 5 para **Rua dos Girassóis** com
**Naruto Uzumaki**. Atualize as consultas com a nova avaliação:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\exportar-data-lake.ps1 -Destino $lake
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\carregar-data-warehouse.ps1 -Origem $lake
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\consultar-data-mart.ps1
```

Na amostra inicial, o filme passa de três para quatro avaliações e de
média 4,00 para 4,25. O total de avaliações do Brasil passa de 18 para 19.
