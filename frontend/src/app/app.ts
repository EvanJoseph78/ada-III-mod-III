import { ChangeDetectionStrategy, Component, inject, signal } from '@angular/core';
import { finalize } from 'rxjs';
import { FormularioAvaliacao } from './features/avaliacoes/formulario/formulario-avaliacao';
import { CadastroFilme } from './features/filmes/cadastro/cadastro-filme';
import { Catalogo } from './features/filmes/catalogo/catalogo';
import { Filme } from './features/filmes/filme';
import { FilmesApi } from './features/filmes/filmes-api';

@Component({
  selector: 'app-root',
  imports: [Catalogo, CadastroFilme, FormularioAvaliacao],
  templateUrl: './app.html',
  styleUrl: './app.css',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class App {
  private readonly api = inject(FilmesApi);

  readonly filmes = signal<Filme[]>([]);
  readonly carregando = signal(false);
  readonly erroCarga = signal('');

  constructor() {
    this.carregarFilmes();
  }

  carregarFilmes() {
    if (this.carregando()) return;

    this.carregando.set(true);
    this.erroCarga.set('');
    this.api.listar()
      .pipe(finalize(() => this.carregando.set(false)))
      .subscribe({
        next: (filmes) => {
          // Inclui cadastros que terminaram enquanto a listagem estava em trânsito.
          this.filmes.update((atuais) => {
            const porId = new Map([...atuais, ...filmes].map((filme) => [filme.id, filme]));
            return [...porId.values()].sort((a, b) => a.id - b.id);
          });
        },
        error: () => this.erroCarga.set('Não foi possível carregar o catálogo. Confira se o backend está rodando.'),
      });
  }

  adicionarFilme(filme: Filme) {
    this.filmes.update((lista) => lista.some((item) => item.id === filme.id) ? lista : [...lista, filme]);
    if (this.erroCarga()) this.carregarFilmes();
  }
}
