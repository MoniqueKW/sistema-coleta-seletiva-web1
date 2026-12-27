package br.com.brumon.siscoletaseletiva.security;

import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertThrows;

class ControleAcessoTest {

    private final UsuarioLogado morador =
            new UsuarioLogado(1, PerfilUsuario.MORADOR, 10, null, null);
    private final UsuarioLogado operador =
            new UsuarioLogado(2, PerfilUsuario.OPERADOR, null, 20, 5);
    private final UsuarioLogado admin =
            new UsuarioLogado(3, PerfilUsuario.ADMIN, null, null, null);

    @Test
    void moradorAcessaSoOQueEDele() {
        assertDoesNotThrow(() -> ControleAcesso.exigirSolicitacao(morador, 10, 5));
        assertThrows(ResponseStatusException.class,
                () -> ControleAcesso.exigirSolicitacao(morador, 11, 5));
    }

    @Test
    void operadorAcessaSoOProprioPonto() {
        assertDoesNotThrow(() -> ControleAcesso.exigirSolicitacao(operador, 11, 5));
        assertThrows(ResponseStatusException.class,
                () -> ControleAcesso.exigirSolicitacao(operador, 11, 6));
    }

    @Test
    void adminAcessaQualquerSolicitacao() {
        assertDoesNotThrow(() -> ControleAcesso.exigirSolicitacao(admin, 11, 6));
    }
}
