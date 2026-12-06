# Frontend do MovieFlix

Interface Angular para listar e cadastrar filmes e registrar avaliações.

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
`dist/movieflix/browser/`. Na fase de Docker, o Nginx servirá esses arquivos
e encaminhará as requisições da API.
