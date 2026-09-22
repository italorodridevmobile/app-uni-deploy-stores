# app_colabora_unimedjp-develop

App mobile (Flutter) para colaboradores e cooperados PJ da Unimed JP, parte do ecossistema Colabora.

**Este repo faz parte de um ecossistema de 5 projetos.** Se a pasta pai `colabora/` estiver disponível, leia `../CLAUDE.md` para o mapa geral e `../.claude/skills/` — em especial `flutter-getx-module` (convenções deste repo) e `onesignal-notification-flow`.

## Stack
Flutter/Dart SDK ^3.8.1. GetX (`get`) para state management/DI/rotas. `GetConnect` (via `ApiProvider`) para chamadas ao backend — Dio é usado só para baixar bytes binários. `onesignal_flutter`, `flutter_secure_storage`, `local_auth`, `google_mlkit_*` (OCR/scanner/facial), `fl_chart`, `syncfusion_flutter_*`.

## Arquitetura (`lib/app/`)
`data/` (environments, keys, models, provider, repository, urls, utils) + `modules/<dominio>/<feature>/` com `bindings/`, `controller/`, `view/`. Nomenclatura por sufixo: `*.service.dart`, `*.repository.dart`, `*.controller.dart`, `*.model.dart`.

## Comunicação com o backend
`ApiProvider` (`lib/app/data/provider/api.provider.dart`, `GetConnect`) centraliza `sendGet/sendPost/sendPut/sendPatch/sendDelete`. Headers via `TokenValidator.getHeaders()`. Retry automático (até 5x) em resposta sem status ou 403; timeout 40s; códigos internos 1500-1503 (conexão/timeout/sessão expirada/erro genérico). **Sem refresh token** — em 403 persistente, limpa sessão e redireciona ao login.

## ⚠ Ambiente hardcoded
`baseUrl` é `const EnvironmentProd.URL_DNS` fixo no código — não há flavor de build dev/prod; trocar de ambiente é editar esse `const` manualmente.

## Notificações
`onesignal_flutter` SDK + chamada REST direta em `onesignal.repository.dart` para registrar assinatura após login. **Credenciais OneSignal hardcoded** em `environment.dart`/`environment.prod.dart` — problema conhecido, não copiar esse padrão.

## Autenticação
`LoginRepository`/`AuthenticationService`. Login normal + login de cooperado com senha temporária (`authenticateCoop`, `mustChangeCoopPassword`). Token em `SharedPreferences` (`TOKEN_KEY`), sessão em `USER_KEY`. Biometria via `local_auth` + `flutter_secure_storage`.

## Convenções
`flutter_lints` padrão, sem regras customizadas extras. Extensões utilitárias em `modules/utils/extensions`.
