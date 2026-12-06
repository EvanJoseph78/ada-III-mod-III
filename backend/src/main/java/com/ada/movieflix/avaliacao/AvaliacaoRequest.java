package com.ada.movieflix.avaliacao;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;

record AvaliacaoRequest(
        @NotNull @Positive Long filmeId,
        @NotNull @Positive Long usuarioId,
        @NotNull @Min(1) @Max(5) Integer nota
) {
}
