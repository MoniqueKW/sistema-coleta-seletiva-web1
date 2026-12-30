package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.exception.RegraNegocioException;

import java.math.BigDecimal;
import java.util.Locale;
import java.util.Set;

// RN02: material contado em peças só aceita quantidade inteira.
final class UnidadeMedida {

    // além de "un", cobre nomes que possam ter sido cadastrados antes de a unidade virar lista
    private static final Set<String> PECAS = Set.of("un", "unidade", "unidades", "peça", "peças", "pc", "pç");

    private UnidadeMedida() {
    }

    static void exigirInteiroEmPecas(String unidade, BigDecimal quantidade, String material) {
        if (quantidade != null
                && PECAS.contains(unidade.trim().toLowerCase(Locale.ROOT))
                && quantidade.stripTrailingZeros().scale() > 0) {
            throw new RegraNegocioException(
                    "A quantidade de " + material + " é contada em peças e deve ser um número inteiro.");
        }
    }
}
