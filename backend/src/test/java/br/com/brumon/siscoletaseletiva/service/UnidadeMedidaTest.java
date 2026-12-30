package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.exception.RegraNegocioException;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertThrows;

// RN02
class UnidadeMedidaTest {

    private void validar(String unidade, String quantidade) {
        UnidadeMedida.exigirInteiroEmPecas(unidade, new BigDecimal(quantidade), "Material");
    }

    @Test
    void pecasSoAceitamInteiro() {
        assertDoesNotThrow(() -> validar("un", "2"));
        assertDoesNotThrow(() -> validar("un", "2.0"));
        assertThrows(RegraNegocioException.class, () -> validar("un", "2.5"));
    }

    @Test
    void pesoEVolumeAceitamDecimal() {
        assertDoesNotThrow(() -> validar("kg", "2.5"));
        assertDoesNotThrow(() -> validar("L", "0.75"));
    }
}
