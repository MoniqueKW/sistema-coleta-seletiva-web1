package br.com.brumon.siscoletaseletiva.config;

import br.com.brumon.siscoletaseletiva.model.entity.Usuario;
import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import br.com.brumon.siscoletaseletiva.repository.MoradorRepository;
import br.com.brumon.siscoletaseletiva.repository.OperadorRepository;
import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;

/**
 * Cria contas de demonstração para moradores e operadores que ainda não têm acesso.
 * Só roda quando DEMO_PASSWORD está definida. Não use com dados reais.
 */
@Component
public class DemoInitializer implements ApplicationRunner {

    private final UsuarioRepository usuarioRepository;
    private final MoradorRepository moradorRepository;
    private final OperadorRepository operadorRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.demo.password:}")
    private String senha;

    public DemoInitializer(UsuarioRepository usuarioRepository,
                           MoradorRepository moradorRepository,
                           OperadorRepository operadorRepository,
                           PasswordEncoder passwordEncoder) {
        this.usuarioRepository = usuarioRepository;
        this.moradorRepository = moradorRepository;
        this.operadorRepository = operadorRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (senha.isBlank()) {
            return;
        }
        if (senha.length() < 8 || senha.length() > 72) {
            throw new IllegalStateException("DEMO_PASSWORD deve ter entre 8 e 72 caracteres.");
        }

        for (var morador : moradorRepository.findAll()) {
            if (!usuarioRepository.existsByMorador_Id(morador.getId())) {
                criarConta(morador.getEmail(), Usuario.builder()
                        .perfil(PerfilUsuario.MORADOR)
                        .morador(morador));
            }
        }

        for (var operador : operadorRepository.findAll()) {
            if (!usuarioRepository.existsByOperador_Id(operador.getId())) {
                criarConta(operador.getEmail(), Usuario.builder()
                        .perfil(PerfilUsuario.OPERADOR)
                        .operador(operador));
            }
        }
    }

    private void criarConta(String email, Usuario.UsuarioBuilder conta) {
        String normalizado = email.trim().toLowerCase(Locale.ROOT);
        // o e-mail de login é único entre todos os perfis
        if (usuarioRepository.existsByEmailIgnoreCase(normalizado)) {
            return;
        }
        usuarioRepository.save(conta
                .email(normalizado)
                .senha(passwordEncoder.encode(senha))
                .ativo(true)
                .build());
    }
}
