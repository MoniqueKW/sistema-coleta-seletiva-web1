package br.com.brumon.siscoletaseletiva.security;

import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;

//Quem fez a requisição. Os campos sem vínculo com o perfil ficam nulos.
public record UsuarioLogado(
        Integer idUsuario,
        PerfilUsuario perfil,
        Integer idMorador,
        Integer idOperador,
        Integer idPonto
) {
}