package br.com.brumon.siscoletaseletiva.specification;

import br.com.brumon.siscoletaseletiva.model.entity.MaterialAceito;
import br.com.brumon.siscoletaseletiva.model.entity.PontoColeta;
import br.com.brumon.siscoletaseletiva.model.enums.SituacaoPonto;
import jakarta.persistence.criteria.Root;
import jakarta.persistence.criteria.Subquery;
import jakarta.persistence.criteria.CriteriaBuilder;
import jakarta.persistence.criteria.Expression;
import org.springframework.data.jpa.domain.Specification;

//Cada metodo abaixo é um filtro independente. Quando o parâmetro não foi enviado (ou veio em branco),
//ele devolve null e o Spring simplesmente ignora esse filtro ao combinar as Specifications.
public class PontoColetaSpecification {
    private PontoColetaSpecification() {
    }

    //Busca parcial, sem diferenciar maiúsculas, minúsculas nem acentos.
    public static Specification<PontoColeta> comNome(String nome) {
        return contem("nome", nome);
    }

    public static Specification<PontoColeta> comSituacao(SituacaoPonto situacao) {
        return (root, query, criteriaBuilder) ->
                situacao == null ? null : criteriaBuilder.equal(root.get("situacao"), situacao);
    }

    public static Specification<PontoColeta> comRecolhimento(Boolean recolhimento) {
        return (root, query, criteriaBuilder) ->
                recolhimento == null ? null : criteriaBuilder.equal(root.get("recolhimentoDomiciliar"), recolhimento);
    }

    //Município exato, sem diferenciar maiúsculas, minúsculas nem acentos.
    public static Specification<PontoColeta> comMunicipio(String municipio) {
        return (root, query, criteriaBuilder) ->
                (municipio == null || municipio.isBlank()) ? null
                        : criteriaBuilder.equal(normalizar(criteriaBuilder, root.get("municipio")),
                                normalizar(criteriaBuilder, criteriaBuilder.literal(municipio)));
    }

    //Bairro exato, sem diferenciar maiúsculas, minúsculas nem acentos.
    public static Specification<PontoColeta> comBairro(String bairro) {
        return (root, query, criteriaBuilder) ->
                (bairro == null || bairro.isBlank()) ? null
                        : criteriaBuilder.equal(normalizar(criteriaBuilder, root.get("bairro")),
                                normalizar(criteriaBuilder, criteriaBuilder.literal(bairro)));
    }
    //Pontos que aceitam o material informado (EXISTS na tabela de vínculos).
    public static Specification<PontoColeta> comMaterialAceito(Integer idMaterial) {
        return (root, query, criteriaBuilder) -> {
            if (idMaterial == null) {
                return null;
            }
            // faz uma query da query do return (uma subquery), procurando registros
            // que tenham o id do ponto e o id do mateiral passado no metodo, retornando os que
            // existirem
            Subquery<Integer> vinculo = query.subquery(Integer.class);
            Root<MaterialAceito> aceito = vinculo.from(MaterialAceito.class);
            vinculo.select(aceito.get("id").get("idPonto"))
                    .where(criteriaBuilder.equal(aceito.get("id").get("idPonto"), root.get("id")),
                            criteriaBuilder.equal(aceito.get("id").get("idMaterial"), idMaterial));
            return criteriaBuilder.exists(vinculo);
        };
    }
    //equivale ao antigo "ContainingIgnoreCase", busca parcial sem diferenciar maiúsculas, minúsculas nem acentos.
    //os caracteres % e _ digitados pelo usuário são escapados para valerem como texto comum.
    public static Specification<PontoColeta> contem(String campo, String valor) {
        return (root, query, criteriaBuilder) -> {
            if (valor == null || valor.isBlank()) {
                return null;
            }
            String escapado = valor
                    .replace("\\", "\\\\")
                    .replace("%", "\\%")
                    .replace("_", "\\_");
            return criteriaBuilder.like(normalizar(criteriaBuilder, root.get(campo)),
                    normalizar(criteriaBuilder, criteriaBuilder.literal("%" + escapado + "%")), '\\');
        };
    }

    //Deixa o texto em minúsculas e sem acentos (função f_unaccent, migration V18, a mesma usada nos índices).
    private static Expression<String> normalizar(CriteriaBuilder criteriaBuilder, Expression<String> texto) {
        return criteriaBuilder.function("f_unaccent", String.class, criteriaBuilder.lower(texto));
    }
}
