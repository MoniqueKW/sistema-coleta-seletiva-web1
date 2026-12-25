package br.com.brumon.siscoletaseletiva.dto.response;

public record CadastroOperadorResponseDTO(
        Integer idUsuario,
        Integer idOperador,
        Integer idPonto,
        String nome,
        String email,
        String perfil
) {}
