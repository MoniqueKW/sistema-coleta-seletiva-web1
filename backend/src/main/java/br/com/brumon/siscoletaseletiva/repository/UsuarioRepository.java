package br.com.brumon.siscoletaseletiva.repository;

import br.com.brumon.siscoletaseletiva.model.entity.Usuario;
import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {
    Optional<Usuario> findByEmailIgnoreCase(String email);
    boolean existsByEmailIgnoreCase(String email);
    boolean existsByPerfil(PerfilUsuario perfil);

    //já traz os vínculos, porque o filtro roda fora de uma transação
    @EntityGraph(attributePaths = {"morador", "operador", "operador.pontoColeta"})
    Optional<Usuario> findComVinculosById(Integer id);

    Optional<Usuario> findByMorador_Id(Integer idMorador);

    Optional<Usuario> findByOperador_Id(Integer idOperador);

    boolean existsByMorador_Id(Integer idMorador);

    boolean existsByOperador_Id(Integer idOperador);

    void deleteByMorador_Id(Integer idMorador);

    void deleteByOperador_Id(Integer idOperador);
}
