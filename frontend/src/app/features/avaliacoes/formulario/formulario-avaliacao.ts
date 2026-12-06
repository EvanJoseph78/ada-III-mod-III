import { HttpErrorResponse } from '@angular/common/http';
import { ChangeDetectionStrategy, Component, ElementRef, inject, input, signal, viewChild } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { finalize } from 'rxjs';
import { Filme } from '../../filmes/filme';
import { AvaliacoesApi, UsuarioOpcao } from '../avaliacoes-api';

@Component({
  selector: 'app-formulario-avaliacao',
  imports: [ReactiveFormsModule],
  templateUrl: './formulario-avaliacao.html',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class FormularioAvaliacao {
  private readonly api = inject(AvaliacoesApi);
  private readonly forms = inject(FormBuilder);
  private readonly campoFilme = viewChild.required<ElementRef<HTMLSelectElement>>('campoFilme');

  readonly filmes = input.required<readonly Filme[]>();
  readonly usuarios = signal<UsuarioOpcao[]>([]);
  readonly carregandoUsuarios = signal(false);
  readonly erroUsuarios = signal('');
  readonly avaliando = signal(false);
  readonly statusAvaliacao = signal('');
  readonly notas = [1, 2, 3, 4, 5];

  readonly avaliacaoForm = this.forms.group({
    filmeId: this.forms.control<number | null>(null, Validators.required),
    usuarioId: this.forms.control<number | null>(null, Validators.required),
    nota: this.forms.control<number | null>(null, [Validators.required, Validators.min(1), Validators.max(5)]),
  });

  constructor() {
    this.carregarUsuarios();
  }

  carregarUsuarios() {
    if (this.carregandoUsuarios()) return;

    this.carregandoUsuarios.set(true);
    this.erroUsuarios.set('');
    this.api.listarUsuarios()
      .pipe(finalize(() => this.carregandoUsuarios.set(false)))
      .subscribe({
        next: (usuarios) => this.usuarios.set(usuarios),
        error: () => this.erroUsuarios.set('Não foi possível carregar os usuários.'),
      });
  }

  selecionarFilme(id: number) {
    this.avaliacaoForm.controls.filmeId.setValue(id);
    this.campoFilme().nativeElement.focus();
  }

  avaliar() {
    const { filmeId, usuarioId, nota } = this.avaliacaoForm.getRawValue();
    if (this.avaliacaoForm.invalid || filmeId === null || usuarioId === null || nota === null || this.avaliando()) return;

    this.avaliando.set(true);
    this.statusAvaliacao.set('');
    this.api.registrar({ filmeId, usuarioId, nota })
      .pipe(finalize(() => this.avaliando.set(false)))
      .subscribe({
        next: (avaliacao) => {
          this.avaliacaoForm.controls.nota.reset();
          this.statusAvaliacao.set(`Avaliação registrada · ${avaliacao.nota}/5.`);
        },
        error: (erro: HttpErrorResponse) => {
          const detalhe = erro.error?.detail;
          this.statusAvaliacao.set(typeof detalhe === 'string'
            ? detalhe
            : 'Falha ao registrar a avaliação. Confira os dados e tente novamente.');
        },
      });
  }
}
