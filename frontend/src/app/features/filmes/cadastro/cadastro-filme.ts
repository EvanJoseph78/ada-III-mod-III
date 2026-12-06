import { ChangeDetectionStrategy, Component, inject, output, signal } from '@angular/core';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { finalize } from 'rxjs';
import { Filme } from '../filme';
import { FilmesApi } from '../filmes-api';

@Component({
  selector: 'app-cadastro-filme',
  imports: [ReactiveFormsModule],
  templateUrl: './cadastro-filme.html',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class CadastroFilme {
  private readonly api = inject(FilmesApi);
  private readonly forms = inject(FormBuilder);

  readonly cadastrado = output<Filme>();
  readonly cadastrando = signal(false);
  readonly statusFilme = signal('');
  readonly filmeForm = this.forms.group({
    titulo: this.forms.nonNullable.control('', [
      Validators.required, Validators.maxLength(255), Validators.pattern(/\S/),
    ]),
    genero: this.forms.nonNullable.control('', [
      Validators.required, Validators.maxLength(255), Validators.pattern(/\S/),
    ]),
    ano: this.forms.control<number | null>(null, [
      Validators.required, Validators.min(1), Validators.max(2147483647), Validators.pattern(/^\d+$/),
    ]),
  });

  cadastrar() {
    const { titulo, genero, ano } = this.filmeForm.getRawValue();
    if (this.filmeForm.invalid || ano === null || this.cadastrando()) return;

    this.cadastrando.set(true);
    this.statusFilme.set('');
    this.api.cadastrar({ titulo, genero, ano })
      .pipe(finalize(() => this.cadastrando.set(false)))
      .subscribe({
        next: (filme) => {
          this.cadastrado.emit(filme);
          this.filmeForm.reset();
          this.statusFilme.set(`“${filme.titulo}” foi cadastrado.`);
        },
        error: () => this.statusFilme.set('Falha ao cadastrar o filme. Confira os dados e tente novamente.'),
      });
  }
}
