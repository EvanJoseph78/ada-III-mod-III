package com.ada.movieflix.filme;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

record FilmeRequest(
        @NotBlank @Size(max = 255) String titulo,
        @NotBlank @Size(max = 255) String genero,
        @NotNull @Positive Integer ano
) {
}
