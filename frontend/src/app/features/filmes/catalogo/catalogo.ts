import { ChangeDetectionStrategy, Component, input, output } from '@angular/core';
import { Filme } from '../filme';

@Component({
  selector: 'app-catalogo',
  templateUrl: './catalogo.html',
  styleUrl: './catalogo.css',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class Catalogo {
  readonly filmes = input.required<readonly Filme[]>();
  readonly carregando = input.required<boolean>();
  readonly erroCarga = input.required<string>();
  readonly recarregar = output<void>();
  readonly avaliar = output<number>();
}
