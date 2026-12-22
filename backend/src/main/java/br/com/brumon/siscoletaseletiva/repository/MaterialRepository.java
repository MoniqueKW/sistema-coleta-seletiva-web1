package br.com.brumon.siscoletaseletiva.repository;

import br.com.brumon.siscoletaseletiva.model.entity.Material;
import br.com.brumon.siscoletaseletiva.model.enums.SituacaoMaterial;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface MaterialRepository extends JpaRepository<Material, Integer> {
    //Busca parcial pelo nome, sem diferenciar maiúsculas, minúsculas nem acentos.
    @Query("select m from Material m where locate(function('unaccent', lower(:nome)), function('unaccent', lower(m.nome))) > 0")
    Page<Material> findByNomeContainingIgnoreCase(@Param("nome") String nome, Pageable pageable);
    
    Page<Material> findBySituacao(SituacaoMaterial situacao, Pageable pageable);
    boolean existsByNomeIgnoreCase(String nome);
}