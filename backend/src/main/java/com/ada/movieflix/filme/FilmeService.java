package com.ada.movieflix.filme;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
class FilmeService {

    private final FilmeRepository repository;

    FilmeService(FilmeRepository repository) {
        this.repository = repository;
    }

    FilmeResponse cadastrar(FilmeRequest request) {
        Filme filme = new Filme(request.titulo().strip(), request.genero().strip(), request.ano());
        return FilmeResponse.de(repository.save(filme));
    }

    List<FilmeResponse> listar() {
        return repository.findAll(Sort.by("id")).stream()
                .map(FilmeResponse::de)
                .toList();
    }

    Optional<FilmeResponse> buscar(Long id) {
        return repository.findById(id).map(FilmeResponse::de);
    }
}
