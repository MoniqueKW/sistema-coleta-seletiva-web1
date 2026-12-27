package br.com.brumon.siscoletaseletiva.security;

import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.util.Objects;

//Confere se o dado pedido pertence a quem está logado (o perfil é conferido no SecurityConfig).
public final class ControleAcesso {

    private ControleAcesso() {
    }

    //Morador só acessa o que é dele. Os outros perfis passam.
    public static void exigirMorador(UsuarioLogado usuario, Integer idMorador) {
        if (usuario.perfil() == PerfilUsuario.MORADOR) {
            exigir(Objects.equals(usuario.idMorador(), idMorador));
        }
    }

    //Morador: solicitação dele. Operador: solicitação do ponto dele. Admin: qualquer uma.
    public static void exigirSolicitacao(UsuarioLogado usuario, Integer idMorador, Integer idPonto) {
        exigirMorador(usuario, idMorador);
        if (usuario.perfil() == PerfilUsuario.OPERADOR) {
            exigir(Objects.equals(usuario.idPonto(), idPonto));
        }
    }

    public static void exigir(boolean permitido) {
        if (!permitido) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN,
                    "Você não tem permissão para acessar este registro.");
        }
    }
}
