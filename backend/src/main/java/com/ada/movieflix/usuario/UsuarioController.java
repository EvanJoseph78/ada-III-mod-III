package com.ada.movieflix.usuario;

import org.springframework.data.domain.Sort;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
class UsuarioController {

    private final UsuarioRepository repository;

    UsuarioController(UsuarioRepository repository) {
        this.repository = repository;
    }

    @GetMapping("/api/usuarios")
    List<UsuarioOpcao> listar() {
        return repository.findAll(Sort.by("nome", "id")).stream()
                .map(usuario -> new UsuarioOpcao(usuario.getId(), usuario.getNome()))
                .toList();
    }

    record UsuarioOpcao(Long id, String nome) {
    }
}
