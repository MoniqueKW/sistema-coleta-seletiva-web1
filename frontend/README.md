# Coleta Seletiva: interface web

Interface em Flutter do [Sistema de Coleta Seletiva](../README.md), integrada à API em Spring Boot.

## Requisitos

- Flutter com Dart 3.14.3 ou superior
- Google Chrome
- Backend rodando em `http://localhost:8080` (veja o README principal)

## Como executar

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

No terminal, `R` reinicia o app e `q` encerra.

Se a API estiver em outro endereço, altere a URL em `lib/core/network/api_client.dart`.

## Acesso

- **Sem login:** botão "Consultar pontos e materiais".
- **Morador:** pode criar a conta na própria tela de login.
- **Operador:** cadastrado pelo administrador em *Gerenciar pontos > Gerenciar operadores*.
- **Administrador:** definido pelas variáveis `ADMIN_EMAIL` e `ADMIN_SENHA` do backend.

A sessão fica só em memória: recarregar a página pede o login novamente.

## Organização do código

```text
lib/
├── core/        rede (Dio), sessão, tema, componentes e utilitários
├── features/    uma pasta por funcionalidade (pages, services, models, widgets)
└── main.dart    início do app e tratamento de sessão expirada
```

| Pasta em `features/` | Telas |
|----------------------|-------|
| `auth` | Login e criação de conta |
| `home` | Início, conforme o perfil |
| `pontos` | Consulta, administração e materiais aceitos |
| `materiais` | Materiais recicláveis |
| `moradores` | Moradores e endereços |
| `operadores` | Responsáveis de cada ponto |
| `solicitacoes` | Solicitar, listar, detalhar e atender |
| `resumo` | Resumo gerencial |
