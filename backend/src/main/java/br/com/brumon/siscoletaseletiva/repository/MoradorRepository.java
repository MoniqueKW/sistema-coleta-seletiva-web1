package br.com.brumon.siscoletaseletiva.repository;

import br.com.brumon.siscoletaseletiva.model.entity.Morador;
import org.springframework.data.domain.Page;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.data.domain.Pageable;
import java.util.Optional;

@Repository
public interface MoradorRepository extends JpaRepository<Morador, Integer> {
    //Busca parcial pelo nome, sem diferenciar maiúsculas, minúsculas nem acentos.
    @Query("select m from Morador m where locate(function('unaccent', lower(:nome)), function('unaccent', lower(m.nome))) > 0")
    Page<Morador> findByNomeContainingIgnoreCase(@Param("nome") String nome, Pageable pageable);
    
    Optional<Morador> findByEmail(String email);
    boolean existsByEmail(String email);
}
