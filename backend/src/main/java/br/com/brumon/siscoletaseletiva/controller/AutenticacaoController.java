package br.com.brumon.siscoletaseletiva.controller;

import br.com.brumon.siscoletaseletiva.dto.request.CadastroMoradorRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.request.LoginRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.response.CadastroMoradorResponseDTO;
import br.com.brumon.siscoletaseletiva.dto.response.LoginResponseDTO;
import br.com.brumon.siscoletaseletiva.service.AutenticacaoService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@Tag(
        name = "Autenticação",
        description = "Operações de cadastro e login dos usuários. Retorna o ID do tipo do Usuário, seja ele Morador," +
                " Operador ou Adminitrador. Caso seja operador, também retornará o ID do ponto vinculado a ele."
)
@RestController
@RequestMapping("/auth")
public class AutenticacaoController {
    private final AutenticacaoService autenticacaoService;
    public AutenticacaoController(
            AutenticacaoService autenticacaoService
    ) {
        this.autenticacaoService = autenticacaoService;
    }

    @Operation(
            summary = "Cadastrar morador com acesso",
            description = "Cadastra um novo morador e cria suas credenciais de acesso."
    )
    @PostMapping("/cadastro/morador")
    public ResponseEntity<CadastroMoradorResponseDTO> cadastrarMorador(
            @Valid @RequestBody CadastroMoradorRequestDTO dto
    ) {
        CadastroMoradorResponseDTO resposta =
                autenticacaoService.cadastrarMorador(dto);

        return ResponseEntity.status(HttpStatus.CREATED).body(resposta);
    }
    @Operation(
            summary = "Realizar login",
            description = "Autentica o usuário e retorna um token JWT."
    )
    @PostMapping("/login")
    public LoginResponseDTO login(@Valid @RequestBody LoginRequestDTO dto) {
        return autenticacaoService.login(dto);
    }
}