package br.com.brumon.siscoletaseletiva.security;

import br.com.brumon.siscoletaseletiva.model.enums.PerfilUsuario;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.time.Instant;
import java.util.Date;

@Service
public class JwtService {

    @Value("${app.jwt.secret}")
    private String secret;

    @Value("${app.jwt.expiration-ms}")
    private long expirationMs;

    private SecretKey getSigningKey() {
        return Keys.hmacShaKeyFor(Decoders.BASE64.decode(secret));
    }

    public String gerarToken(Integer idUsuario, String email, PerfilUsuario perfil) {
        Instant agora = Instant.now();

        return Jwts.builder()
                //O id não muda, já o e-mail pode mudar;
                .subject(String.valueOf(idUsuario))
                .claim("email", email)
                .claim("perfil", perfil.name())
                .issuedAt(Date.from(agora))
                .expiration(Date.from(agora.plusMillis(expirationMs)))
                .signWith(getSigningKey())
                .compact();
    }

    //Confere assinatura e validade devolvedo o id do usuário.
    //Lança JwtException ou IllegalArgumentException se o token não servir.

    public Integer validarToken(String token) {
        String subject = Jwts.parser()
                .verifyWith(getSigningKey())
                .build()
                .parseSignedClaims(token)
                .getPayload()
                .getSubject();
        return Integer.valueOf(subject);
    }
}