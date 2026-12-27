package br.com.brumon.siscoletaseletiva.service;

import br.com.brumon.siscoletaseletiva.dto.request.CadastroOperadorRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.request.OperadorRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.response.CadastroOperadorResponseDTO;
import br.com.brumon.siscoletaseletiva.dto.response.OperadorResponseDTO;
import br.com.brumon.siscoletaseletiva.model.entity.Operador;
import br.com.brumon.siscoletaseletiva.repository.OperadorRepository;
import br.com.brumon.siscoletaseletiva.dto.request.CadastroMoradorRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.request.LoginRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.request.MoradorRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.response.CadastroMoradorResponseDTO;
import br.com.brumon.siscoletaseletiva.dto.response.LoginResponseDTO;
import br.com.brumon.siscoletaseletiva.dto.response.MoradorResponseDTO;
import br.com.brumon.siscoletaseletiva.exception.RecursoDuplicadoException;
import br.com.brumon.siscoletaseletiva.model.entity.Morador;
import br.com.brumon.siscoletaseletiva.model.entity.Usuario;
import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import br.com.brumon.siscoletaseletiva.repository.MoradorRepository;
import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;
import br.com.brumon.siscoletaseletiva.security.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.Locale;

@Service
public class AutenticacaoService {
    private final UsuarioRepository usuarioRepository;
    private final MoradorRepository moradorRepository;
    private final MoradorService moradorService;
    private final OperadorRepository operadorRepository;
    private final OperadorService operadorService;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AutenticacaoService(
            UsuarioRepository usuarioRepository,
            MoradorRepository moradorRepository,
            MoradorService moradorService,
            OperadorRepository operadorRepository,
            OperadorService operadorService,
            PasswordEncoder passwordEncoder,
            JwtService jwtService
    ) {
        this.usuarioRepository = usuarioRepository;
        this.moradorRepository = moradorRepository;
        this.moradorService = moradorService;
        this.operadorRepository = operadorRepository;
        this.operadorService = operadorService;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional
    public CadastroMoradorResponseDTO cadastrarMorador(
            CadastroMoradorRequestDTO dto
    ) {
        String email = dto.email().trim().toLowerCase(Locale.ROOT);
        if (usuarioRepository.existsByEmailIgnoreCase(email)) {
            throw new RecursoDuplicadoException("Já existe uma conta com este e-mail.");
        }
        MoradorResponseDTO moradorCriado =
                moradorService.salvarMorador(
                        new MoradorRequestDTO(
                                dto.nome(),
                                email,
                                dto.telefone()
                        )
                );
        Morador morador = moradorRepository.findById(moradorCriado.id())
                .orElseThrow(() -> new IllegalStateException(
                        "Morador recém-cadastrado não foi encontrado."
                ));
        Usuario usuario = Usuario.builder()
                .email(email)
                .senha(passwordEncoder.encode(dto.senha()))
                .perfil(PerfilUsuario.MORADOR)
                .ativo(true)
                .morador(morador)
                .build();

        Usuario usuarioSalvo = usuarioRepository.save(usuario);
        return new CadastroMoradorResponseDTO(
                usuarioSalvo.getId(),
                morador.getId(),
                morador.getNome(),
                usuarioSalvo.getEmail(),
                usuarioSalvo.getPerfil().name()
        );
    }

    @Transactional
    public CadastroOperadorResponseDTO cadastrarOperador(
            CadastroOperadorRequestDTO dto
    ) {
        String email = dto.email().trim().toLowerCase(Locale.ROOT);

        if (usuarioRepository.existsByEmailIgnoreCase(email)) {
            throw new RecursoDuplicadoException("Já existe uma conta com este e-mail.");
        }

        OperadorResponseDTO operadorCriado = operadorService.salvarOperador(
                dto.idPonto(),
                new OperadorRequestDTO(dto.nome(), email)
        );

        Operador operador = operadorRepository.findById(operadorCriado.id())
                .orElseThrow(() -> new IllegalStateException(
                        "Operador recém-cadastrado não foi encontrado."
                ));

        Usuario usuario = Usuario.builder()
                .email(email)
                .senha(passwordEncoder.encode(dto.senha()))
                .perfil(PerfilUsuario.OPERADOR)
                .ativo(true)
                .operador(operador)
                .build();

        Usuario usuarioSalvo = usuarioRepository.save(usuario);

        return new CadastroOperadorResponseDTO(
                usuarioSalvo.getId(),
                operador.getId(),
                operador.getPontoColeta().getId(),
                operador.getNome(),
                usuarioSalvo.getEmail(),
                usuarioSalvo.getPerfil().name()
        );
    }

    @Transactional(readOnly = true)
    public LoginResponseDTO login(LoginRequestDTO dto) {
        Usuario usuario = usuarioRepository
                .findByEmailIgnoreCase(dto.email())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED,
                        "E-mail ou senha inválidos."
                ));
        if (!Boolean.TRUE.equals(usuario.getAtivo())
                || !passwordEncoder.matches(dto.senha(), usuario.getSenha())) {
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED,
                    "E-mail ou senha inválidos."
            );
        }
        String token = jwtService.gerarToken(
                usuario.getId(),
                usuario.getEmail(),
                usuario.getPerfil()
        );
        Integer idMorador = usuario.getMorador() != null
                ? usuario.getMorador().getId()
                : null;
        Integer idOperador = usuario.getOperador() != null
                ? usuario.getOperador().getId()
                : null;
        Integer idPonto = usuario.getOperador() != null
                ? usuario.getOperador().getPontoColeta().getId()
                : null;
        return new LoginResponseDTO(
                token,
                "Bearer",
                usuario.getPerfil().name(),
                usuario.getId(),
                idMorador,
                idOperador,
                idPonto
        );
    }
}