package br.com.brumon.siscoletaseletiva.model.entity;

import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import jakarta.persistence.*;
import lombok.*;

@Builder
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "usuario", schema = "coleta_seletiva")
public class Usuario {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;
    @Column(name = "email", nullable = false, length = 150, unique = true)
    private String email;
    @Column(name = "senha", nullable = false)
    private String senha;
    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private PerfilUsuario perfil;
    @Column(nullable = false)
    private Boolean ativo = true;
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_morador", unique = true)
    private Morador morador;
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id_operador", unique = true)
    private Operador operador;
}
