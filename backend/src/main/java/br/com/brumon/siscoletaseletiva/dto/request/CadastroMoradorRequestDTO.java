package br.com.brumon.siscoletaseletiva.dto.request;

import jakarta.validation.constraints.*;

public record CadastroMoradorRequestDTO(
        @NotBlank
        @Size(max = 150)
        @Pattern(
                regexp = "^[A-Za-zÀ-ÖØ-öø-ÿ\\s'-]+$",
                message = "Nome inválido."
        )
        String nome,
        @NotBlank
        @Email
        @Size(max = 150)
        String email,
        @Size(max = 20)
        @Pattern(
                regexp = "^$|^(?:\\+?55\\s?)?\\(?[1-9]{2}\\)?\\s?(?:9\\s?)?[0-9]{4}-?[0-9]{4}$",
                message = "Formato de telefone inválido."
        )
        String telefone,
        @NotBlank
        @Size(min = 8, max = 72,
                message = "A senha deve ter entre 8 e 72 caracteres.")
        String senha
) {}
