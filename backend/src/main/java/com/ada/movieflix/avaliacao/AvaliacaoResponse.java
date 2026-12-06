package com.ada.movieflix.avaliacao;

import java.time.Instant;

record AvaliacaoResponse(Long id, Long filmeId, Long usuarioId, int nota, Instant avaliadaEm) {

    static AvaliacaoResponse de(Avaliacao avaliacao) {
        return new AvaliacaoResponse(avaliacao.getId(), avaliacao.getFilme().getId(),
                avaliacao.getUsuario().getId(), avaliacao.getNota(), avaliacao.getAvaliadaEm());
    }
}
