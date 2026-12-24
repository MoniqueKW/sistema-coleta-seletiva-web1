package br.com.brumon.siscoletaseletiva.service;
import br.com.brumon.siscoletaseletiva.dto.request.LoginRequestDTO;
import br.com.brumon.siscoletaseletiva.dto.response.LoginResponseDTO;
import br.com.brumon.siscoletaseletiva.model.entity.Usuario;
import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;
import br.com.brumon.siscoletaseletiva.security.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AutenticacaoService {
    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    public AutenticacaoService(
            UsuarioRepository usuarioRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService
    ) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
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