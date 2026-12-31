# ♻️ Sistema de Coleta Seletiva

![Java](https://img.shields.io/badge/Java-21-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-4.1.1-6DB33F?style=for-the-badge&logo=springboot&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Flyway](https://img.shields.io/badge/Flyway-CC0200?style=for-the-badge&logo=flyway&logoColor=white)
![OpenAPI](https://img.shields.io/badge/OpenAPI-Swagger_UI-85EA2D?style=for-the-badge&logo=swagger&logoColor=black)
![Maven](https://img.shields.io/badge/Maven-C71A36?style=for-the-badge&logo=apachemaven&logoColor=white)

Sistema web (API REST em Spring Boot e interface em Flutter) que conecta **moradores**, **pontos de coleta** e **operadores** para organizar o recolhimento de materiais recicláveis: cadastros, consulta de pontos e materiais aceitos, solicitação de recolhimento com vários itens, agendamento, execução, cancelamento, histórico e resumo gerencial.

🎓 Trabalho da disciplina **Programação Web I** (Sistemas de Informação, Instituto Federal de Sergipe).


## 👥 Autores

Projeto desenvolvido por alunos do *Instituto Federal de Sergipe (IFS)*:

* **Monique Andrade** - [@MoniqueKW](https://github.com/MoniqueKW)
* **Bruno Victor** - [@BrunoRVictor](https://github.com/BrunoRVictor)

## 🛠️ Tecnologias

- ☕ Java 21
- 🍃 Spring Boot 4.1.1
- 🐘 PostgreSQL
- 🪽 Flyway (migrações do banco)
- 📘 Swagger/OpenAPI
- 📦 Maven
- 🔐 Spring Security e JWT
- 💙 Flutter e Dart (interface web), com Dio para as requisições

## 📋 Requisitos

- ☕ JDK 21
- 🐘 PostgreSQL
- 📦 Maven (o projeto inclui o Maven Wrapper, dispensando instalação prévia)
- 💙 Flutter com Dart 3.14.3 ou superior
- 🌐 Google Chrome

## 🚀 Como executar

São dois programas, cada um em seu terminal: primeiro o backend (`backend/`), depois o frontend (`frontend/`).

### 1️⃣ 🗄️ Criar o banco de dados

O banco precisa existir. O **schema, as tabelas e os dados de demonstração são criados pelo Flyway** na primeira execução.

```sql
CREATE DATABASE coleta_seletiva;
```

(Pelo terminal: `psql -U postgres -c "CREATE DATABASE coleta_seletiva;"`.)

### 2️⃣ 🔐 Configurar as variáveis de ambiente

Senhas e chaves **não ficam no repositório**; são lidas do ambiente:

| Variável      | Obrigatória | Padrão     | Descrição |
|---------------|-------------|------------|-----------|
| `SENHA`       | sim         | —          | Senha do usuário do PostgreSQL |
| `USUARIO`     | não         | `postgres` | Usuário do PostgreSQL |
| `JWT_SECRET`  | sim         | —          | Chave que assina os tokens: Base64 com pelo menos 32 bytes |
| `ADMIN_EMAIL` | não*        | —          | E-mail do administrador |
| `ADMIN_SENHA` | não*        | —          | Senha do administrador |
| `DEMO_SENHA`  | não         | —          | Senha das contas de demonstração (8 a 72 caracteres) |

\* Informe as duas juntas. Sem elas não há conta de administrador. O administrador é criado somente se ainda não existir: mudar a variável depois não troca a senha.

**Como gerar a `JWT_SECRET`** (cada pessoa gera a sua):

🪟 Windows (PowerShell):
```powershell
$b = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
[Convert]::ToBase64String($b)
```

🐧 Linux / macOS:
```bash
openssl rand -base64 32
```

**Definindo as variáveis no terminal**, na pasta `backend/`:

🪟 Windows (PowerShell):
```powershell
$env:SENHA="senha_do_banco"
$env:JWT_SECRET="chave_gerada"
$env:ADMIN_EMAIL="admin@example.com"
$env:ADMIN_SENHA="escolha_uma_senha"
$env:DEMO_SENHA="escolha_outra_senha"
```

🐧 Linux / macOS: use `export SENHA=senha_do_banco` para cada uma.

**No IntelliJ:** em **Run > Edit Configurations > Environment variables**, separadas por ponto e vírgula. Os testes usam uma configuração própria e também precisam de `SENHA` e `JWT_SECRET`.

> O banco é acessado em `jdbc:postgresql://localhost:5432/coleta_seletiva`. Para usar outro endereço, altere `spring.datasource.url` em `src/main/resources/application.properties`.

### 3️⃣ ▶️ Subir a aplicação

Com o terminal **dentro da pasta `backend/`** (onde ficam o `pom.xml` e o `mvnw.cmd`), execute:

🐧 Linux / macOS:
```bash
./mvnw spring-boot:run
```

🪟 Windows:
```powershell
.\mvnw.cmd spring-boot:run
```
Ou, se preferir, apenas acione o run na IDE.

🌐 A API sobe em **http://localhost:8080**.

### 4️⃣ 💙 Subir o frontend

Com o backend ligado, em outro terminal:

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

O app espera a API em `http://localhost:8080`. Mais detalhes em [`frontend/README.md`](frontend/README.md).

### 5️⃣ 📖 Acessar a documentação

| O quê                         | Endereço                                   |
|-------------------------------|--------------------------------------------|
| 🧭 Swagger UI (testar)     | http://localhost:8080/swagger-ui/index.html |
| 📄 Especificação OpenAPI (JSON)  | http://localhost:8080/v3/api-docs          |

Uma cópia da especificação fica versionada em [`docs/api/api-docs.json`](docs/api/api-docs.json).

Para testar rotas protegidas: faça `POST /auth/login`, copie o `token` e cole em **Authorize**.

---

## 👤 Acesso e perfis

| Quem | Pode |
|------|------|
| Sem login | Consultar pontos e materiais; criar conta de morador |
| Morador | Gerenciar os próprios dados e endereços; solicitar, editar, acompanhar e cancelar as próprias solicitações |
| Operador | Atender e cancelar solicitações do seu ponto |
| Administrador | Gerenciar materiais, pontos, vínculos e operadores; consultar moradores, solicitações e resumo |

O login devolve um token JWT válido por 1 hora. As senhas são guardadas somente como hash BCrypt.

---

## 🎲 Dados de demonstração

As migrações carregam dados **fictícios**. A `V21` substitui os moradores e operadores de demonstração iniciais e cria solicitações nos protocolos `SC-DEMO0101` a `SC-DEMO0106`.

Com `DEMO_SENHA` definida, estas contas podem entrar usando essa senha:

| Perfil | E-mails |
|--------|---------|
| Morador | `beatriz@example.com`, `rafael@example.com`, `juliana@example.com` |
| Operador (Cooperativa Recicla Aracaju) | `marcos@example.com`, `fernanda@example.com` |
| Operador (Ecoponto Bairro Industrial) | `paulo@example.com` |

O administrador entra com `ADMIN_EMAIL` e `ADMIN_SENHA`.

---

## 🔌 Principais endpoints

| Recurso                 | Rota base                          |
|-------------------------|------------------------------------|
| 🔐 Autenticação            | `/auth`                            |
| 👤 Moradores               | `/moradores`                       |
| 🏠 Endereços               | `/enderecos`                       |
| 🧴 Materiais               | `/materiais`                       |
| ♻️ Pontos de coleta        | `/pontos`                          |
| 🔗 Materiais aceitos       | `/pontos/{idPonto}/materiais`      |
| 🧑‍🔧 Operadores              | `/pontos/{idPonto}/operadores`     |
| 📝 Solicitações            | `/solicitacoes`                    |
| 🕒 Histórico               | `/historicos`                      |
| 📊 Resumo gerencial        | `/resumo`                          |

Todos os detalhes (parâmetros, exemplos e respostas) estão no Swagger UI.

### 🚦 Padrão de respostas

| Situação                              | Código |
|---------------------------------------|--------|
| ✅ Criação                               | `201`  |
| ⚠️ Entrada inválida (validação)          | `400`  |
| 🔑 Sem login ou token expirado           | `401`  |
| 🙅 Sem permissão                         | `403`  |
| 🔎 Registro não encontrado               | `404`  |
| ⛔ Conflito de regra de negócio ou de versão | `409` |

Os erros seguem um formato único, com `status`, `code`, `mensagem` e `fieldErrors` (erros por campo), sem expor stack trace. As listagens são paginadas, com **no máximo 100 registros por página**.

---

## 📏 Regras de negócio implementadas

- 🧩 **Compatibilidade (RN01):** a solicitação exige ponto ativo, recolhimento domiciliar habilitado e materiais ativos e aceitos pelo ponto; respeita o limite por solicitação e não aceita o mesmo material duas vezes.
- ⚖️ **Quantidades e unidades (RN02):** a unidade pertence ao material; quantidade estimada positiva e efetiva não negativa.
- 🗃️ **Integridade e histórico (RN03):** não há exclusão de cadastros com solicitações ou histórico vinculados; cada mudança de situação grava situação anterior, nova, data, responsável e motivo.
- 📸 **Preservação dos dados (RN04):** a solicitação guarda cópia do endereço e da unidade dos itens; itens e endereço só podem ser corrigidos antes do agendamento, com nova validação.
- 🚧 **Alterações no ponto (RN05):** inativar um ponto ou remover um vínculo de material é bloqueado enquanto houver solicitações abertas afetadas.
- 🔄 **Atomicidade e concorrência (RN06):** criação com itens e mudanças de situação com histórico ocorrem em uma única transação; atualização com versão desatualizada é rejeitada com `409`.

🔀 Transições de situação permitidas: `SOLICITADA` → `AGENDADA`, `RECUSADA` ou `CANCELADA`; `AGENDADA` → `EM_RECOLHIMENTO` ou `CANCELADA` (reagendamento mantém `AGENDADA`); `EM_RECOLHIMENTO` → `CONCLUIDA` ou `AGENDADA` (tentativa sem sucesso). `CONCLUIDA`, `RECUSADA` e `CANCELADA` são finais.

---

## 🧪 Testes

Na pasta `backend/`, com o PostgreSQL ligado e `SENHA` e `JWT_SECRET` definidas:

```bash
./mvnw test
```

No Windows: `.\mvnw.cmd test`. Há testes das regras de negócio e do controle de acesso, e um teste de integração que confere a criação com itens e histórico e o *rollback* em caso de falha.

---

## 🏗️ Estrutura do repositório

```
backend/                      Código da API (Spring Boot)
  src/main/java/.../          controller, service, repository, specification, model, dto, exception, config, security
  src/main/resources/
    application.properties
    db/migration/             Migrações Flyway (V1 a V21): estrutura, ajustes, dados de demonstração e índices
frontend/                     Interface web (Flutter)
docs/
  api/                        Especificação OpenAPI (JSON)
  dbCarga/                    Scripts de carga de teste (ver abaixo)
  dbDadosDemonstrativos/      Script de dados demonstrativos (já incluso no versionamento do Flyway)
  dbSchema/                   Script SQL do banco
  diagramaER/                 Diagrama entidade-relacionamento (PNG e PDF)
  evidencias/                 Roteiro de testes e medição de desempenho
  relatorio/                  Relatório atual do projeto (PDF)
```

## 🗃️ Banco de dados

O modelo está no diagrama em [`docs/diagramaER/`](docs/diagramaER/) e o script completo em [`docs/dbSchema/scriptColetaSeletiva.sql`](docs/dbSchema/scriptColetaSeletiva.sql). O Flyway aplica as migrações automaticamente, e o Hibernate apenas **valida** o schema (`ddl-auto=validate`). A migração `V15` cria os índices coerentes com os filtros da API (solicitações por morador, ponto, situação e período; materiais aceitos; histórico; pontos por município e bairro, entre outros), assim como requisitado no PDF do projeto.

## ⚡ Carga de teste (desempenho)

Em `docs/dbCarga/` há dois scripts, **fora do Flyway**, para medir o desempenho com volume:

- 📥 `carga_1000_solicitacoes.sql`: cria 1.000 solicitações de teste (com itens e histórico).
- 🧹 `limpar_carga.sql`: remove somente o que a carga criou, preservando os dados de demonstração.

```bash
psql -U postgres -d coleta_seletiva -f docs/dbCarga/carga_1000_solicitacoes.sql
psql -U postgres -d coleta_seletiva -f docs/dbCarga/limpar_carga.sql
```

## 🔒 Segurança e credenciais

Nenhuma senha, chave ou token é versionado: tudo vem de variáveis de ambiente. Todos os dados do repositório são fictícios. O backend valida o token, o perfil e o dono do registro (ou o ponto do operador) nas operações restritas. O CORS aceita somente origens locais (`localhost` e `127.0.0.1`).
