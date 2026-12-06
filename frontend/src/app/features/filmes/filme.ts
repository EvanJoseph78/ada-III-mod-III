export interface CadastroFilme {
  titulo: string;
  genero: string;
  ano: number;
}

export interface Filme extends CadastroFilme {
  id: number;
}
