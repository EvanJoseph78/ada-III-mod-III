import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { CadastroFilme, Filme } from './filme';

@Injectable({ providedIn: 'root' })
export class FilmesApi {
  private readonly http = inject(HttpClient);
  private readonly url = '/api/filmes';

  listar() {
    return this.http.get<Filme[]>(this.url);
  }

  cadastrar(dados: CadastroFilme) {
    return this.http.post<Filme>(this.url, dados);
  }
}
