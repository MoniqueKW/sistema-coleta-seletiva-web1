package br.com.brumon.siscoletaseletiva.security;

import br.com.brumon.siscoletaseletiva.model.entity.Usuario;
import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

//Lê o cabeçalho Authorization e identifica o usuário da requisição.
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;
    private final UsuarioRepository usuarioRepository;

    public JwtAuthenticationFilter(JwtService jwtService, UsuarioRepository usuarioRepository) {
        this.jwtService = jwtService;
        this.usuarioRepository = usuarioRepository;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String cabecalho = request.getHeader(HttpHeaders.AUTHORIZATION);
        if (cabecalho != null && cabecalho.startsWith("Bearer ")) {
            autenticar(cabecalho.substring(7));
        }
        //sem autenticação, o SecurityConfig decide se o endereço é público
        filterChain.doFilter(request, response);
    }

    private void autenticar(String token) {
        Integer idUsuario;
        try {
            idUsuario = jwtService.validarToken(token);
        } catch (JwtException | IllegalArgumentException e) {
            return; //token inválido ou expirado
        }

        usuarioRepository.findComVinculosById(idUsuario)
                .filter(usuario -> Boolean.TRUE.equals(usuario.getAtivo()))
                .ifPresent(this::registrar);
    }

    private void registrar(Usuario usuario) {
        var morador = usuario.getMorador();
        var operador = usuario.getOperador();

        UsuarioLogado logado = new UsuarioLogado(
                usuario.getId(),
                usuario.getPerfil(),
                morador == null ? null : morador.getId(),
                operador == null ? null : operador.getId(),
                operador == null ? null : operador.getPontoColeta().getId()
        );

        //o perfil vem do banco, não do token
        var autoridade = new SimpleGrantedAuthority("ROLE_" + usuario.getPerfil().name());
        SecurityContextHolder.getContext().setAuthentication(
                new UsernamePasswordAuthenticationToken(logado, null, List.of(autoridade)));
    }
}