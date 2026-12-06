package com.ada.movieflix.avaliacao;

import com.ada.movieflix.filme.FilmeRepository;
import com.ada.movieflix.usuario.UsuarioRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.NoSuchElementException;
import java.util.Optional;

@Service
class AvaliacaoService {

    private final AvaliacaoRepository avaliacoes;
    private final FilmeRepository filmes;
    private final UsuarioRepository usuarios;

    AvaliacaoService(AvaliacaoRepository avaliacoes, FilmeRepository filmes, UsuarioRepository usuarios) {
        this.avaliacoes = avaliacoes;
        this.filmes = filmes;
        this.usuarios = usuarios;
    }

    @Transactional
    public AvaliacaoResponse registrar(AvaliacaoRequest request) {
        var filme = filmes.findById(request.filmeId())
                .orElseThrow(() -> new NoSuchElementException("Filme não encontrado."));
        var usuario = usuarios.findById(request.usuarioId())
                .orElseThrow(() -> new NoSuchElementException("Usuário não encontrado."));
        return AvaliacaoResponse.de(avaliacoes.save(new Avaliacao(filme, usuario, request.nota(), Instant.now())));
    }

    @Transactional(readOnly = true)
    public Optional<AvaliacaoResponse> buscar(Long id) {
        return avaliacoes.findById(id).map(AvaliacaoResponse::de);
    }
}
