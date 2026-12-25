package br.com.brumon.siscoletaseletiva.dto.response;

public record LoginResponseDTO(
        String token,
        String tipo,
        String perfil,
        Integer idUsuario,
        Integer idMorador,
        Integer idOperador,
        Integer idPonto
) {
}