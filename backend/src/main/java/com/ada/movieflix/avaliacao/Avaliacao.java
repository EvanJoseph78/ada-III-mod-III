package com.ada.movieflix.avaliacao;

import com.ada.movieflix.filme.Filme;
import com.ada.movieflix.usuario.Usuario;
import jakarta.persistence.CheckConstraint;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "avaliacoes")
public class Avaliacao {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "filme_id", nullable = false)
    private Filme filme;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id", nullable = false)
    private Usuario usuario;

    @Column(nullable = false, check = @CheckConstraint(name = "avaliacoes_nota_valida", constraint = "nota between 1 and 5"))
    private int nota;

    @Column(name = "avaliada_em", nullable = false)
    private Instant avaliadaEm;

    protected Avaliacao() {
    }

    public Avaliacao(Filme filme, Usuario usuario, int nota, Instant avaliadaEm) {
        if (nota < 1 || nota > 5) {
            throw new IllegalArgumentException("A nota deve estar entre 1 e 5.");
        }
        this.filme = filme;
        this.usuario = usuario;
        this.nota = nota;
        this.avaliadaEm = avaliadaEm;
    }

    public Long getId() {
        return id;
    }

    public Filme getFilme() {
        return filme;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public int getNota() {
        return nota;
    }

    public Instant getAvaliadaEm() {
        return avaliadaEm;
    }
}
