import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';

export interface UsuarioOpcao {
  id: number;
  nome: string;
}

interface NovaAvaliacao {
  filmeId: number;
  usuarioId: number;
  nota: number;
}

interface AvaliacaoRegistrada extends NovaAvaliacao {
  id: number;
  avaliadaEm: string;
}

@Injectable({ providedIn: 'root' })
export class AvaliacoesApi {
  private readonly http = inject(HttpClient);

  listarUsuarios() {
    return this.http.get<UsuarioOpcao[]>('/api/usuarios');
  }

  registrar(avaliacao: NovaAvaliacao) {
    return this.http.post<AvaliacaoRegistrada>('/api/avaliacoes', avaliacao);
  }
}
