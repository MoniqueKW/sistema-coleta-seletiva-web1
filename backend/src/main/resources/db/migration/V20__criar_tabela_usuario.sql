CREATE TABLE coleta_seletiva.usuario (
    id SERIAL PRIMARY KEY,
    email VARCHAR(150) NOT NULL,
    senha VARCHAR(255) NOT NULL,
    perfil VARCHAR(20) NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    id_morador INTEGER UNIQUE,
    id_operador INTEGER UNIQUE,

    CONSTRAINT uk_usuario_email UNIQUE (email),
    CONSTRAINT ck_usuario_perfil
        CHECK (perfil IN ('ADMIN', 'MORADOR', 'OPERADOR')),
    CONSTRAINT ck_usuario_vinculo
        CHECK (
            (perfil = 'ADMIN'
                AND id_morador IS NULL
                AND id_operador IS NULL)
            OR
            (perfil = 'MORADOR'
                AND id_morador IS NOT NULL
                AND id_operador IS NULL)
            OR
            (perfil = 'OPERADOR'
                AND id_operador IS NOT NULL
                AND id_morador IS NULL)
        ),

    CONSTRAINT fk_usuario_morador
        FOREIGN KEY (id_morador)
        REFERENCES coleta_seletiva.morador(id),

    CONSTRAINT fk_usuario_operador
        FOREIGN KEY (id_operador)
        REFERENCES coleta_seletiva.operador(id)
);