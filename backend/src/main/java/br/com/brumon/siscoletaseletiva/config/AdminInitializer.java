package br.com.brumon.siscoletaseletiva.config;

import br.com.brumon.siscoletaseletiva.model.entity.Usuario;
import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import br.com.brumon.siscoletaseletiva.repository.UsuarioRepository;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class AdminInitializer implements ApplicationRunner {
    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    @Value("${app.admin.email}")
    private String email;
    @Value("${app.admin.password}")
    private String senha;

    public AdminInitializer(UsuarioRepository usuarioRepository,
            PasswordEncoder passwordEncoder) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (email.isBlank() && senha.isBlank()) {
            return;
        }
        if (email.isBlank() || senha.isBlank()) {
            throw new IllegalStateException(
                    "Configure ADMIN_EMAIL e ADMIN_PASSWORD."
            );
        }
        if (usuarioRepository.existsByPerfil(PerfilUsuario.ADMIN)) {
            return;
        }
        String emailNormalizado = email.trim().toLowerCase();
        if (usuarioRepository.existsByEmailIgnoreCase(emailNormalizado)) {
            throw new IllegalStateException(
                    "O e-mail configurado para o administrador já está em uso."
            );
        }
        Usuario admin = new Usuario();
        admin.setEmail(emailNormalizado);
        admin.setSenha(passwordEncoder.encode(senha));
        admin.setPerfil(PerfilUsuario.ADMIN);
        admin.setAtivo(true);
        usuarioRepository.save(admin);
    }
}