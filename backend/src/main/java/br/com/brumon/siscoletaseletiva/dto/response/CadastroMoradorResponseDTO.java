package br.com.brumon.siscoletaseletiva.dto.response;

public record CadastroMoradorResponseDTO(
        Integer idUsuario,
        Integer idMorador,
        String nome,
        String email,
        String perfil
) {}
