package br.com.brumon.siscoletaseletiva.dto.request;

import jakarta.validation.constraints.*;
import jakarta.validation.constraints.NotNull;

public record CadastroOperadorRequestDTO(
        @NotNull
        Integer idPonto,

        @NotBlank
        @Size(max = 150)
        @Pattern(
                // regex que aceita letras maiúsculas/minúsculas, acentos, espaços, hífens e apóstrofos
                regexp = "^[A-Za-zÀ-ÖØ-öø-ÿ\\s'-]+$",
                message = "O nome não deve conter números ou caracteres especiais inválidos"
        )
        String nome,
        @NotBlank
        @Email(
                regexp = "^(?!.*\\.\\.)[A-Za-z0-9](?:[A-Za-z0-9._%+-]*[A-Za-z0-9])?@(?:[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?\\.)+[A-Za-z]{2,}$",
                message = "Formato de e-mail inválido."
        )
        @Size(max = 150)
        String email,

        @NotBlank
        @Size(min = 8, max = 72,
                message = "A senha deve ter entre 8 e 72 caracteres.")
        String senha
) {}
