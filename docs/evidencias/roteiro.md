# Evidências de teste

Data: ____  Quem executou: ____  Commit: ____ (`git log --oneline -1`)

## Preparação

- Back e front rodando, com as contas de demonstração.
- Capturas em `docs/evidencias/imagens/`, com o número do cenário no nome (`c1-pesquisa.png`).
- O Swagger é usado quando a tela não permite tentar a ação errada. Faça login em `POST /auth/login`, copie o token e cole em **Authorize**.

## 1. Cenários de aceite (seção 13)

| # | Passos | Esperado | Obtido (OK/falhou) | Captura |
|---|---|---|---|---|
| 1 | Admin: cadastrar um ponto com recolhimento domiciliar, vincular Papel e Plástico e cadastrar um operador nele. Morador: filtrar por município e material. | O ponto aparece | | |
| 2 | Morador: solicitar Papel e Plástico nesse ponto. Abrir o detalhe. | Protocolo, 2 itens e histórico inicial | | |
| 3 | Swagger, como morador: `POST /solicitacoes` nesse ponto com o `idMaterial` do Vidro. Conferir a lista antes e depois. | 409 e nenhuma solicitação nova | | |
| 4 | Operador do ponto: agendar com data passada. Se a tela não deixar, usar o Swagger (`PATCH /solicitacoes/{id}/agendar`). | Mensagem clara e situação continua SOLICITADA | | |
| 5 | Operador: agendar, iniciar e concluir a solicitação do cenário 2. | Quantidades efetivas e todas as mudanças no histórico | | |
| 6 | Nova solicitação: agendar e cancelar. Depois, no Swagger como operador, tentar `.../concluir` e `.../agendar`. | 409 nas duas tentativas | | |
| 7 | Nova solicitação: agendar, iniciar e reagendar informando a falha. | Volta para AGENDADA e a tentativa fica no histórico | | |
| 8 | Reiniciar o back, entrar como admin e abrir Solicitações e Resumo gerencial. | Dados mantidos; totais por material sem misturar unidades | | |

Concorrência (RN06): abrir a mesma solicitação SOLICITADA em duas abas, salvar na primeira e depois na segunda. Esperado: conflito na segunda. Obtido: ____

## 2. Responsividade (RNF02)

No Chrome: F12, ícone de celular (Ctrl+Shift+M), modo "Responsive". Testar com largura **360** e **1366**.
Critério: sem rolagem horizontal, campos obrigatórios identificados, erros perto dos campos e cancelamento com confirmação.

| Tela | 360 px | 1366 px |
|---|---|---|
| Login e criar conta | | |
| Consulta de pontos e materiais | | |
| Meus endereços | | |
| Administração de pontos e materiais | | |
| Materiais aceitos (vínculo) | | |
| Nova solicitação com vários itens | | |
| Lista e detalhe com histórico | | |
| Painel do operador | | |
| Resumo gerencial | | |

## 3. Desempenho (RNF04)

Meta: 95% das consultas em até 2 s, com 1.000 solicitações.

1. Carregar os dados, na raiz do projeto: `psql -U postgres -d coleta_seletiva -f docs/dbCarga/carga_1000_solicitacoes.sql`
2. Com o back ligado: `powershell -ExecutionPolicy Bypass -File docs\evidencias\medir_desempenho.ps1`
3. O resultado fica em `docs/evidencias/resultado_desempenho.md`.
4. Desfazer a carga: `psql -U postgres -d coleta_seletiva -f docs/dbCarga/limpar_carga.sql`
