package com.ada.movieflix.filme;

record FilmeResponse(Long id, String titulo, String genero, int ano) {

    static FilmeResponse de(Filme filme) {
        return new FilmeResponse(filme.getId(), filme.getTitulo(), filme.getGenero(), filme.getAno());
    }
}
