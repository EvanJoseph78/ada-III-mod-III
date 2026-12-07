# Frontend do MovieFlix

Interface Angular para listar e cadastrar filmes e registrar avaliações.

## Organização do código

- `src/app/features/filmes/` contém o catálogo, o formulário de cadastro, os tipos de filme e o cliente da API.
- `src/app/features/avaliacoes/` contém o formulário de avaliação e o cliente que carrega os usuários e envia as notas.
- `src/app/app.ts` reúne as funcionalidades e compartilha a lista de filmes entre os componentes.

## Desenvolvimento local

O projeto usa Angular 21. Use Node.js 22.12 ou superior na série 22.

Com PostgreSQL e o backend em execução na porta 8080, carregue os usuários
fictícios conforme o [README do projeto](../README.md#usuários-fictícios).
No PowerShell, execute a partir desta pasta:

```powershell
npm.cmd ci
npm.cmd start
```

Abra `http://localhost:4200`. O servidor de desenvolvimento encaminha as
requisições de `/api/` ao Spring Boot. Para outro endereço do backend,
ajuste `proxy.conf.json` e reinicie o servidor Angular.

Execute `npm.cmd run build` para gerar os arquivos estáticos em
`dist/movieflix/browser/`. No Docker Compose da raiz, a imagem do Nginx
gera e serve esses arquivos e encaminha as requisições da API.
