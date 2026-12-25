-- Troca os dados fictícios da V14 por um conjunto com todas as situações de atendimento.
-- Pontos, materiais e vínculos são mantidos.

-- Apaga as solicitações dos moradores de demonstração (inclusive as criadas em testes com eles)
CREATE TEMP TABLE demo_morador ON COMMIT DROP AS
    SELECT id FROM coleta_seletiva.morador
    WHERE email IN ('maria.silva@example.com', 'joao.santos@example.com');

DELETE FROM coleta_seletiva.historico WHERE id_solicitacao IN
    (SELECT id FROM coleta_seletiva.solicitacao WHERE id_morador IN (SELECT id FROM demo_morador));
DELETE FROM coleta_seletiva.itemsolicitacao WHERE id_solicitacao IN
    (SELECT id FROM coleta_seletiva.solicitacao WHERE id_morador IN (SELECT id FROM demo_morador));
DELETE FROM coleta_seletiva.solicitacao WHERE id_morador IN (SELECT id FROM demo_morador);
DELETE FROM coleta_seletiva.usuario WHERE id_morador IN (SELECT id FROM demo_morador);
DELETE FROM coleta_seletiva.endereco WHERE id_morador IN (SELECT id FROM demo_morador);
DELETE FROM coleta_seletiva.morador WHERE id IN (SELECT id FROM demo_morador);

-- Operadores antigos só saem se não aparecerem em histórico de outras solicitações
CREATE TEMP TABLE demo_operador ON COMMIT DROP AS
    SELECT o.id FROM coleta_seletiva.operador o
    WHERE o.email IN ('carlos.oliveira@example.com', 'ana.souza@example.com')
      AND NOT EXISTS (SELECT 1 FROM coleta_seletiva.historico h WHERE h.id_operador = o.id);

DELETE FROM coleta_seletiva.usuario WHERE id_operador IN (SELECT id FROM demo_operador);
DELETE FROM coleta_seletiva.operador WHERE id IN (SELECT id FROM demo_operador);

INSERT INTO coleta_seletiva.morador (nome, email, telefone) VALUES
    ('Beatriz Lima',  'beatriz@example.com', '5579999993333'),
    ('Rafael Costa',  'rafael@example.com',  '5579999994444'),
    ('Juliana Alves', 'juliana@example.com', '5579999995555')
ON CONFLICT (email) DO NOTHING;

INSERT INTO coleta_seletiva.endereco (id_morador, logradouro, numero, bairro, municipio, uf, cep, complemento)
SELECT mo.id, v.logradouro, v.numero, v.bairro, 'Aracaju', 'SE', v.cep, v.complemento
FROM (VALUES
    ('beatriz@example.com', 'Rua Laranjeiras',   '25',  'Jardins',    '49025000', 'Apto 101'),
    ('rafael@example.com',  'Rua das Palmeiras', 'S/N', 'Farolândia', '49032000', NULL::varchar),
    ('juliana@example.com', 'Rua das Acácias',   '80',  'Atalaia',    '49037000', 'Casa 2')
) AS v(email, logradouro, numero, bairro, cep, complemento)
JOIN coleta_seletiva.morador mo ON mo.email = v.email
WHERE NOT EXISTS (SELECT 1 FROM coleta_seletiva.endereco e WHERE e.id_morador = mo.id);

INSERT INTO coleta_seletiva.operador (id_ponto, nome, email)
SELECT p.id, v.nome, v.email
FROM (VALUES
    ('Cooperativa Recicla Aracaju', 'Marcos Pereira', 'marcos@example.com'),
    ('Cooperativa Recicla Aracaju', 'Fernanda Rocha', 'fernanda@example.com'),
    ('Ecoponto Bairro Industrial',  'Paulo Mendes',   'paulo@example.com')
) AS v(ponto, nome, email)
JOIN coleta_seletiva.pontocoleta p ON p.nome = v.ponto
ON CONFLICT (email) DO NOTHING;

-- Uma solicitação em cada situação. Só a cooperativa faz recolhimento domiciliar.
INSERT INTO coleta_seletiva.solicitacao
    (id_ponto, id_morador, protocolo_unico, copia_logradouro, copia_numero, copia_bairro, copia_municipio,
     copia_uf, copia_cep, copia_complemento, situacao, data_criacao, data_agendamento, data_conclusao,
     observacoes, versao)
SELECT p.id, mo.id, v.protocolo, e.logradouro, e.numero, e.bairro, e.municipio, e.uf, e.cep, e.complemento,
       v.situacao, now() - v.criada, now() + v.agendada, now() - v.concluida, v.obs, v.versao
FROM (VALUES
    ('SC-DEMO0101', 'beatriz@example.com', 'SOLICITADA',      interval '1 day',   NULL::interval,      NULL::interval,    'Material separado na garagem.', 0),
    ('SC-DEMO0102', 'rafael@example.com',  'AGENDADA',        interval '3 days',  interval '3 days',   NULL,              'Tocar o interfone.',            1),
    ('SC-DEMO0103', 'juliana@example.com', 'EM_RECOLHIMENTO', interval '4 days',  interval '-1 hour',  NULL,              NULL,                            2),
    ('SC-DEMO0104', 'beatriz@example.com', 'CONCLUIDA',       interval '10 days', interval '-8 days',  interval '8 days', NULL,                            3),
    ('SC-DEMO0105', 'rafael@example.com',  'RECUSADA',        interval '6 days',  NULL,                NULL,              NULL,                            1),
    ('SC-DEMO0106', 'juliana@example.com', 'CANCELADA',       interval '12 days', NULL,                NULL,              NULL,                            1)
) AS v(protocolo, email, situacao, criada, agendada, concluida, obs, versao)
JOIN coleta_seletiva.morador mo ON mo.email = v.email
JOIN coleta_seletiva.endereco e ON e.id = (SELECT min(id) FROM coleta_seletiva.endereco WHERE id_morador = mo.id)
JOIN coleta_seletiva.pontocoleta p ON p.nome = 'Cooperativa Recicla Aracaju';

INSERT INTO coleta_seletiva.itemsolicitacao (id_solicitacao, id_material, copia_unidade, qtd_estimada, qtd_efetiva)
SELECT s.id, m.id, m.unidade, v.estimada, v.efetiva
FROM (VALUES
    ('SC-DEMO0101', 'Papel',    10, NULL::numeric),
    ('SC-DEMO0101', 'Plástico',  5, NULL),
    ('SC-DEMO0102', 'Papel',     8, NULL),
    ('SC-DEMO0103', 'Plástico', 15, NULL),
    ('SC-DEMO0104', 'Papel',    12, 11.5),
    ('SC-DEMO0104', 'Plástico',  6, 6),
    ('SC-DEMO0105', 'Papel',     2, NULL),
    ('SC-DEMO0106', 'Plástico', 20, NULL)
) AS v(protocolo, material, estimada, efetiva)
JOIN coleta_seletiva.solicitacao s ON s.protocolo_unico = v.protocolo
JOIN coleta_seletiva.material m ON m.nome = v.material;

-- sem e-mail de operador, o responsável é o próprio morador
INSERT INTO coleta_seletiva.historico
    (id_solicitacao, situacao_anterior, situacao_nova, data, responsavel, motivo, info_tentativa, id_operador)
SELECT s.id, v.anterior, v.nova, now() - v.ha, COALESCE(op.nome, mo.nome), v.motivo, NULL, op.id
FROM (VALUES
    ('SC-DEMO0101', NULL,              'SOLICITADA',      interval '1 day',   NULL,                   NULL),
    ('SC-DEMO0102', NULL,              'SOLICITADA',      interval '3 days',  NULL,                   NULL),
    ('SC-DEMO0102', 'SOLICITADA',      'AGENDADA',        interval '2 days',  'marcos@example.com',   NULL),
    ('SC-DEMO0103', NULL,              'SOLICITADA',      interval '4 days',  NULL,                   NULL),
    ('SC-DEMO0103', 'SOLICITADA',      'AGENDADA',        interval '3 days',  'fernanda@example.com', NULL),
    ('SC-DEMO0103', 'AGENDADA',        'EM_RECOLHIMENTO', interval '1 hour',  'fernanda@example.com', NULL),
    ('SC-DEMO0104', NULL,              'SOLICITADA',      interval '10 days', NULL,                   NULL),
    ('SC-DEMO0104', 'SOLICITADA',      'AGENDADA',        interval '9 days',  'marcos@example.com',   NULL),
    ('SC-DEMO0104', 'AGENDADA',        'EM_RECOLHIMENTO', interval '8 days 2 hours', 'marcos@example.com', NULL),
    ('SC-DEMO0104', 'EM_RECOLHIMENTO', 'CONCLUIDA',       interval '8 days',  'marcos@example.com',   NULL),
    ('SC-DEMO0105', NULL,              'SOLICITADA',      interval '6 days',  NULL,                   NULL),
    ('SC-DEMO0105', 'SOLICITADA',      'RECUSADA',        interval '5 days',  'fernanda@example.com', 'Quantidade muito pequena para recolhimento.'),
    ('SC-DEMO0106', NULL,              'SOLICITADA',      interval '12 days', NULL,                   NULL),
    ('SC-DEMO0106', 'SOLICITADA',      'CANCELADA',       interval '11 days', NULL,                   'Levei o material até o ponto.')
) AS v(protocolo, anterior, nova, ha, email_operador, motivo)
JOIN coleta_seletiva.solicitacao s ON s.protocolo_unico = v.protocolo
JOIN coleta_seletiva.morador mo ON mo.id = s.id_morador
LEFT JOIN coleta_seletiva.operador op ON op.email = v.email_operador;
