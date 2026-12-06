package com.ada.movieflix.filme;

import org.springframework.data.jpa.repository.JpaRepository;

interface FilmeRepository extends JpaRepository<Filme, Long> {
}
