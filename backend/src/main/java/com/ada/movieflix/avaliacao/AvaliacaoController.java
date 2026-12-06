package com.ada.movieflix.avaliacao;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.util.NoSuchElementException;

@RestController
@RequestMapping("/api/avaliacoes")
class AvaliacaoController {

    private final AvaliacaoService service;

    AvaliacaoController(AvaliacaoService service) {
        this.service = service;
    }

    @PostMapping
    ResponseEntity<AvaliacaoResponse> registrar(@Valid @RequestBody AvaliacaoRequest request) {
        AvaliacaoResponse avaliacao = service.registrar(request);
        return ResponseEntity.created(URI.create("/api/avaliacoes/" + avaliacao.id())).body(avaliacao);
    }

    @GetMapping("/{id}")
    ResponseEntity<AvaliacaoResponse> buscar(@PathVariable Long id) {
        return ResponseEntity.of(service.buscar(id));
    }

    @ExceptionHandler(NoSuchElementException.class)
    ProblemDetail referenciaInexistente(NoSuchElementException erro) {
        return ProblemDetail.forStatusAndDetail(HttpStatus.NOT_FOUND, erro.getMessage());
    }
}
