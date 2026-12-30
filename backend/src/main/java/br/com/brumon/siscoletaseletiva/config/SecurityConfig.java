package br.com.brumon.siscoletaseletiva.config;

import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;
import br.com.brumon.siscoletaseletiva.security.JwtAuthenticationFilter;
import br.com.brumon.siscoletaseletiva.security.JwtService;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;

@Configuration
public class SecurityConfig {

    private static final String ADMIN = "ADMIN";
    private static final String MORADOR = "MORADOR";
    private static final String OPERADOR = "OPERADOR";

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http,
                                                   JwtService jwtService,
                                                   UsuarioRepository usuarioRepository) throws Exception {
        return http
                .csrf(AbstractHttpConfigurer::disable)
                .cors(Customizer.withDefaults()) //usa as origens do CorsConfig
                .sessionManagement(session ->
                        session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                //sem login (ou token expirado): 401;
                //Perfil sem permissão: 403;
                .exceptionHandling(erros -> erros
                        .authenticationEntryPoint((request, response, e) -> escreverErro(response,
                                HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Faça login para continuar."))
                        .accessDeniedHandler((request, response, e) -> escreverErro(response,
                                HttpStatus.FORBIDDEN, "FORBIDDEN", "Você não tem permissão para esta ação.")))
                //a primeira regra que combinar vale, então a ordem importa
                .authorizeHttpRequests(auth -> auth
                        //público
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        .requestMatchers("/error", "/v3/api-docs/**", "/swagger-ui/**", "/swagger-ui.html").permitAll()
                        .requestMatchers(HttpMethod.POST, "/auth/login", "/auth/cadastro/morador").permitAll()
                        .requestMatchers("/auth/cadastro/operador").hasRole(ADMIN)

                        //operadores
                        .requestMatchers("/pontos/*/operadores/por-email").hasRole(ADMIN)
                        .requestMatchers(HttpMethod.GET, "/pontos/*/operadores/*").hasAnyRole(ADMIN, OPERADOR)
                        .requestMatchers("/pontos/*/operadores", "/pontos/*/operadores/**").hasRole(ADMIN)

                        //pontos e materiais: consulta pública, alteração só do admin
                        .requestMatchers(HttpMethod.GET, "/pontos", "/pontos/*", "/pontos/*/materiais",
                                "/materiais", "/materiais/*").permitAll()
                        .requestMatchers("/pontos", "/pontos/**", "/materiais", "/materiais/**").hasRole(ADMIN)

                        //moradores
                        .requestMatchers("/moradores", "/moradores/por-email").hasRole(ADMIN)
                        .requestMatchers(HttpMethod.GET, "/moradores/*").hasAnyRole(ADMIN, MORADOR)
                        .requestMatchers(HttpMethod.PUT, "/moradores/*").hasRole(MORADOR)
                        .requestMatchers(HttpMethod.DELETE, "/moradores/*").hasRole(ADMIN)

                        //endereços
                        .requestMatchers("/enderecos", "/enderecos/**").hasRole(MORADOR)

                        //solicitações
                        .requestMatchers(HttpMethod.POST, "/solicitacoes").hasRole(MORADOR)
                        .requestMatchers(HttpMethod.PATCH, "/solicitacoes/*/cancelar").hasAnyRole(MORADOR, OPERADOR)
                        .requestMatchers(HttpMethod.PATCH, "/solicitacoes/*").hasRole(MORADOR)
                        .requestMatchers(HttpMethod.PATCH, "/solicitacoes/**").hasRole(OPERADOR)

                        //indicadores
                        .requestMatchers("/resumo/**").hasRole(ADMIN)

                        .anyRequest().authenticated())
                .addFilterBefore(new JwtAuthenticationFilter(jwtService, usuarioRepository),
                        UsernamePasswordAuthenticationFilter.class)
                .build();
    }

    //mesmo formato do ApiErroResponse; os textos são fixos, então o JSON é montado direto
    private static void escreverErro(HttpServletResponse response, HttpStatus status,
                                     String codigo, String mensagem) throws IOException {
        response.setStatus(status.value());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.getWriter().write("""
                {"status":%d,"code":"%s","mensagem":"%s","fieldErrors":{}}"""
                .formatted(status.value(), codigo, mensagem));
    }
}