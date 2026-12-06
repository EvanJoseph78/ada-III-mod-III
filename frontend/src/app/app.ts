import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { Component, inject, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { finalize, forkJoin } from 'rxjs';

interface Filme {
  id: number;
  titulo: string;
  genero: string;
  ano: number;
}

interface Usuario {
  id: number;
  nome: string;
}

interface Avaliacao {
  nota: number;
}

@Component({
  selector: 'app-root',
  imports: [ReactiveFormsModule],
  templateUrl: './app.html',
})
export class App {
  private readonly http = inject(HttpClient);
  private readonly forms = inject(FormBuilder);

  readonly filmes = signal<Filme[]>([]);
  readonly usuarios = signal<Usuario[]>([]);
  readonly carregando = signal(false);
  readonly erroCarga = signal('');
  readonly cadastrando = signal(false);
  readonly avaliando = signal(false);
  readonly statusFilme = signal('');
  readonly statusAvaliacao = signal('');
  readonly notas = [1, 2, 3, 4, 5];

  readonly filmeForm = this.forms.group({
    titulo: ['', [Validators.required, Validators.maxLength(255), Validators.pattern(/\S/)]],
    genero: ['', [Validators.required, Validators.maxLength(255), Validators.pattern(/\S/)]],
    ano: this.forms.control<number | null>(null, [Validators.required, Validators.min(1), Validators.max(2147483647), Validators.pattern(/^\d+$/)]),
  });

  readonly avaliacaoForm = this.forms.group({
    filmeId: this.forms.control<number | null>(null, Validators.required),
    usuarioId: this.forms.control<number | null>(null, Validators.required),
    nota: this.forms.control<number | null>(null, [Validators.required, Validators.min(1), Validators.max(5)]),
  });

  constructor() {
    this.carregar();
  }

  carregar() {
    this.carregando.set(true);
    this.erroCarga.set('');
    forkJoin({
      filmes: this.http.get<Filme[]>('/api/filmes'),
      usuarios: this.http.get<Usuario[]>('/api/usuarios'),
    }).pipe(finalize(() => this.carregando.set(false))).subscribe({
      next: ({ filmes, usuarios }) => {
        this.filmes.set(filmes);
        this.usuarios.set(usuarios);
      },
      error: () => this.erroCarga.set('Não foi possível carregar o catálogo e os usuários. Confira se o backend está rodando.'),
    });
  }

  cadastrar() {
    if (this.filmeForm.invalid || this.cadastrando()) return;

    this.cadastrando.set(true);
    this.statusFilme.set('');
    this.http.post<Filme>('/api/filmes', this.filmeForm.getRawValue())
      .pipe(finalize(() => this.cadastrando.set(false)))
      .subscribe({
        next: (filme) => {
          this.filmes.update((lista) => [...lista, filme]);
          this.filmeForm.reset();
          this.statusFilme.set(`“${filme.titulo}” foi cadastrado.`);
        },
        error: () => this.statusFilme.set('Falha ao cadastrar o filme. Confira os dados e tente novamente.'),
      });
  }

  selecionarFilme(id: number, campo: HTMLSelectElement) {
    this.avaliacaoForm.controls.filmeId.setValue(id);
    campo.focus();
  }

  avaliar() {
    if (this.avaliacaoForm.invalid || this.avaliando()) return;

    this.avaliando.set(true);
    this.statusAvaliacao.set('');
    this.http.post<Avaliacao>('/api/avaliacoes', this.avaliacaoForm.getRawValue())
      .pipe(finalize(() => this.avaliando.set(false)))
      .subscribe({
        next: (avaliacao) => {
          this.avaliacaoForm.controls.nota.reset();
          this.statusAvaliacao.set(`Avaliação registrada · ${avaliacao.nota}/5.`);
        },
        error: (erro: HttpErrorResponse) => {
          this.statusAvaliacao.set(erro.error?.detail ?? 'Falha ao registrar a avaliação. Confira os dados e tente novamente.');
        },
      });
  }
}
