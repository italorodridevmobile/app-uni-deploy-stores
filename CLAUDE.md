# app_colabora_unimedjp-develop

App mobile (Flutter) para colaboradores e cooperados PJ da Unimed JP, parte do ecossistema Colabora.

**Este repo faz parte de um ecossistema de 5 projetos.** Se a pasta pai `colabora/` estiver disponível, leia `../CLAUDE.md` para o mapa geral e `../.claude/skills/` — em especial `flutter-getx-module` (convenções deste repo) e `onesignal-notification-flow`.

## Stack
Flutter/Dart SDK ^3.8.1. GetX (`get`) para state management/DI/rotas. `GetConnect` (via `ApiProvider`) para chamadas ao backend — Dio é usado só para baixar bytes binários. `onesignal_flutter`, `flutter_secure_storage`, `local_auth`, `google_mlkit_face_detection` (facial), `fl_chart`, `syncfusion_flutter_*`.

## Arquitetura (`lib/app/`)
`data/` (environments, keys, models, provider, repository, urls, utils) + `modules/<dominio>/<feature>/` com `bindings/`, `controller/`, `view/`. Nomenclatura por sufixo: `*.service.dart`, `*.repository.dart`, `*.controller.dart`, `*.model.dart`.

## Comunicação com o backend
`ApiProvider` (`lib/app/data/provider/api.provider.dart`, `GetConnect`) centraliza `sendGet/sendPost/sendPut/sendPatch/sendDelete`. Headers via `TokenValidator.getHeaders()`. Retry até 3x com backoff+jitter. GET repete qualquer falha temporária; escritas (POST/PUT/PATCH/DELETE) só repetem quando o servidor **certamente não executou** (403, 429, 503, DNS/conexão recusada) — timeout, 502/504 e conexão caída no meio **não** repetem escrita (risco de duplicar). Toda escrita leva `Idempotency-Key` estável entre tentativas; quando o backend deduplicar por ela, ligar `_backendDedupesWrites`. Testes em `test/api_provider_retry_test.dart`. Chamadas a terceiros usam `sendGetExternal`, que **nunca** envia o JWT. Timeout 40s, passado no **construtor** (`onInit` do GetConnect não roda sem `Get.put`); códigos internos 1500-1503 (conexão/timeout/sessão expirada/erro genérico). **Sem refresh token** — em 403 persistente, limpa sessão e redireciona ao login.

## ⚠ Ambiente hardcoded
`baseUrl` é `const EnvironmentProd.URL_DNS` fixo no código — não há flavor de build dev/prod; trocar de ambiente é editar esse `const` manualmente.

## Notificações
Só o SDK `onesignal_flutter`: `OneSignal.login(externalId)` em `ConfigService.initOneSignal` e `User.addEmail/addSms` em `onesignal.repository.dart`. O app guarda **apenas o App ID** (público). **Nunca** colocar a REST API Key do OneSignal no app — qualquer string do binário é extraível; envio server-side fica no backend/`api-onesignal`.

## Segurança (regras do app)
- Links/URLs vindos de conteúdo dinâmico (feed, notícias, stories, cards da home, WebView) passam por `SafeUrl` (`modules/utils/extensions/safe_url.dart`): WebView só carrega HTTPS; links externos só `https/http/tel/mailto/sms/whatsapp`.
- Em release, `print`/`debugPrint` são silenciados em `main.dart` e o log do OneSignal fica em `none`. Ainda assim, não logar corpo de resposta, tokens ou dados pessoais.
- Backup do Android desligado (`allowBackup=false` + `data_extraction_rules.xml`).

## Autenticação
`LoginRepository`/`AuthenticationService`. Login normal + login de cooperado com senha temporária (`authenticateCoop`, `mustChangeCoopPassword`). Token (JWT) em `flutter_secure_storage` via `SecureStorageService.saveSessionToken` (migra automaticamente o antigo `TOKEN_KEY` do `SharedPreferences`); sessão (dados não sensíveis) em `USER_KEY`. Biometria centralizada em `BiometricService` (`lib/app/services/biometric.service.dart`): no iOS usa `local_auth` (Face ID/Touch ID); no **Android usa o canal nativo `br.com.unimedjp.colabora/biometric` em `MainActivity.kt`, restrito a `BIOMETRIC_STRONG`** (o `local_auth` aceita biometria fraca, como rosto Classe 2) — não voltar a chamar `local_auth.authenticate` no Android. A opção só aparece com biometria forte cadastrada e o rótulo vem de `BiometricService.label`. Credenciais em `flutter_secure_storage`: hoje guarda usuário/senha (apagados ao desativar a biometria ou em 401); o plano é trocar por um device token revogável emitido pelo backend.

**Etapa de segurança do login:** o login abre direto no formulário. Depois de 3 senhas erradas (401) seguidas — contagem em `LOGIN_FAILED_ATTEMPTS_KEY`, sobrevive a fechar o app, zera no login certo; erro de rede não conta — cada nova tentativa exige antes o quebra-cabeça (`SliderCaptcha`). Após 3 erros (o ↻ não zera a contagem) o componente trava e `LoginController.onCaptchaMaxFailures` chama `BiometricService.verifyDeviceOwner()` (canal `verifyOwner`): biometria OU PIN/padrão/senha do aparelho — só prova presença, não faz login nem lê a senha salva. Aprovada → libera o formulário; recusada, ou aparelho sem biometria e sem bloqueio de tela (`deviceSecure`) → novo desafio. O "Entrar com Face ID" continua em `authenticate()` (só biometria forte). Login que falha volta à etapa de segurança.

## Build de release e tamanho
Release Android tem R8 ligado (`isMinifyEnabled`/`isShrinkResources` em `android/app/build.gradle.kts`, regras extras em `android/app/proguard-rules.pro`; se o R8 reclamar de "Missing classes", copiar `build/app/outputs/mapping/release/missing_rules.txt` para lá). O Dart é ofuscado à parte: **todo release** sai com `--obfuscate --split-debug-info=build/debug-info/<versão>` (comandos no `README.md`); guardar os `.symbols` e o `mapping.txt` de cada versão publicada. Ofuscação renomeia classes/métodos, mas **não esconde strings** — URLs e IDs continuam legíveis no binário. Não usar `runtimeType.toString()` ou nome de classe como chave/lógica (quebra com `--obfuscate`). Assets: imagem nova entra já redimensionada para o tamanho exibido (até ~3x) e em JPG/WebP quando não tem transparência; apagar asset que deixar de ser usado.

## Convenções
`flutter_lints` padrão, sem regras customizadas extras. Extensões utilitárias em `modules/utils/extensions`.
