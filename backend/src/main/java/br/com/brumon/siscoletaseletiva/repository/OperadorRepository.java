package br.com.brumon.siscoletaseletiva.repository;

import br.com.brumon.siscoletaseletiva.model.entity.Operador;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface OperadorRepository extends JpaRepository<Operador, Integer> {
    //Busca parcial pelo nome, sem diferenciar maiúsculas, minúsculas nem acentos.
    @Query("select o from Operador o where locate(function('unaccent', lower(:nome)), function('unaccent', lower(o.nome))) > 0")
    Page<Operador> findByNomeContainingIgnoreCase(@Param("nome") String nome, Pageable pageable);

    Optional<Operador> findByEmail(String email);

    //Busca parcial pelo nome, sem diferenciar maiúsculas, minúsculas nem acentos.
    @Query("select o from Operador o where o.pontoColeta.id = :idPonto and locate(function('unaccent', lower(:nome)), function('unaccent', lower(o.nome))) > 0")
    Page<Operador> findByPontoColeta_IdAndNomeContainingIgnoreCase(@Param("idPonto") Integer idPonto, @Param("nome") String nome, Pageable pageable);
    
    Page<Operador> findByPontoColeta_Id(Integer idPonto, Pageable pageable);
    boolean existsByEmail(String email);
}
