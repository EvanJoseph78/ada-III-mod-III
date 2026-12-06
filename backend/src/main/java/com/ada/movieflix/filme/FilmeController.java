package com.ada.movieflix.filme;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/filmes")
class FilmeController {

    private final FilmeService service;

    FilmeController(FilmeService service) {
        this.service = service;
    }

    @PostMapping
    ResponseEntity<FilmeResponse> cadastrar(@Valid @RequestBody FilmeRequest request) {
        FilmeResponse filme = service.cadastrar(request);
        return ResponseEntity.created(URI.create("/api/filmes/" + filme.id())).body(filme);
    }

    @GetMapping
    List<FilmeResponse> listar() {
        return service.listar();
    }

    @GetMapping("/{id}")
    ResponseEntity<FilmeResponse> buscar(@PathVariable Long id) {
        return ResponseEntity.of(service.buscar(id));
    }
}
