# Pipeline de Lançamento do Aplicativo

## Purpose

Define a esteira automatizada de CI/CD do GitHub Actions para versionamento semântico, versionamento como código das fichas e roteiros de loja nos 9 idiomas oficiais, compilação multiplataforma (Android e iOS), upload de símbolos de telemetria e publicação automatizada no Google Play Console e App Store Connect (TestFlight e revisão da App Store).

## Requirements

### Requirement: Suporte Híbrido de Assinatura Android e Conformidade iOS
O projeto Android DEVE suportar assinatura de release via variáveis de ambiente e arquivo local (além da flag restrita `allowDebugSignForCiSmoke` quando `arestaSmokeCi=true` para APKs descartáveis de smoke/captura sem keystore de produção), habilitar minificação/otimização R8 em modo completo (`isMinifyEnabled = true`, `isShrinkResources = true`, `android.enableR8.fullMode=true`, `android.r8.optimizedResourceShrinking=true`) com regras ProGuard (`proguard-rules.pro`) preservando metadados de stacktrace e incluir tabela de símbolos nativos (`ndk.debugSymbolLevel = "SYMBOL_TABLE"`) no `.aab` de release; e o projeto iOS DEVE declarar conformidade de criptografia adequada para distribuição automatizada no TestFlight.

#### Scenario: Assinatura de Release e Símbolos Nativos no Gradle
- **WHEN** o build de release Android for executado em ambiente com variáveis de ambiente ou com arquivo `key.properties`
- **THEN** o `build.gradle.kts` DEVE utilizar essas credenciais, aplicar `proguard-rules.pro` com R8 full mode e embutir `debugSymbolLevel = "SYMBOL_TABLE"` para gerar um artefato `.aab` assinado e simbolizado

#### Scenario: Conformidade de Criptografia no iOS
- **WHEN** o pacote iOS for inspecionado para upload no TestFlight
- **THEN** a chave `ITSAppUsesNonExemptEncryption` com valor booleano `false` DEVE estar presente no `Info.plist`

### Requirement: Automação de CI/CD para Google Play e TestFlight
O repositório MUST manter a esteira transacional de quatro estágios (`release_new_app_version.yml`, `build_android.yml`, `build_ios.yml`, `submit_ios_review.yml`, `atualizar_termos_legais.yml`) apoiada por ferramentas em `app/tool/release_tools/` exigindo `release_notes` em JSON estrito nos 9 idiomas oficiais de `catalogoIdiomasOficiaisAresta` (≤ 500 caracteres/idioma), gerando todos os 9 `whatsnew-<locale_google_play>` + fallback `androidpublisher v3` multilíngue no Android e enviando o mapa dos 9 `locale_app_store` + `default` via `Fastfile` no iOS.

#### Scenario: Disparo de Release Unificado
- **WHEN** o workflow `release_new_app_version.yml` é acionado com `bump_type = 'patch'`, `enviar_para_producao = true`, `publicar_nas_lojas = true` e `release_notes` em JSON estrito nos 9 idiomas com até 500 caracteres por idioma, e ambos os smoke tests (Android e iOS) são aprovados
- **THEN** a esteira valida o JSON de notas fail-early, calcula a versão de release removendo `-dev` e incrementando o build, sincroniza os termos legais, aprova as compilações e smoke tests em Android e iOS, cria e envia atomicamente (`git push --atomic`) a tag Git `v<versao>+<build>` e o próximo ciclo `-dev` e aciona a publicação unificada nas lojas e `submit_ios_review`

#### Scenario: Bloqueio de Corte de Versão e Lojas quando Smoke Test Falha
- **WHEN** a compilação ou o smoke test pós-build falha em Android ou em iOS
- **THEN** o job de corte de versão e os jobs de publicação nas lojas NÃO são executados, mantendo a branch `main`, as tags Git e os `versionCode` nas lojas inalterados

#### Scenario: Disparo de Validação Interna sem Publicar nas Lojas
- **WHEN** o workflow `release_new_app_version.yml` é acionado com `publicar_nas_lojas = false`
- **THEN** a esteira executa integralmente a validação, a compilação dos pacotes `.aab` e `.ipa` oficiais, a auditoria binária e os smoke tests em Android Emulator KVM e iOS Simulator publicando os relatórios de evidência nos artefatos do GitHub Actions, mas omite o corte de versão no Git e o upload para Google Play, App Store Connect, Sentry e Crashlytics

#### Scenario: Falha Imediata quando Notas de Lançamento Excedem 500 Caracteres
- **WHEN** o workflow `release_new_app_version.yml` é acionado com `release_notes` fora do formato JSON estrito, com idioma ausente/vazio ou com qualquer um dos 9 idiomas contendo mais de 500 caracteres
- **THEN** o job inicial falha em menos de 10 segundos antes de criar commits, tags ou iniciar compilações móveis

#### Scenario: Compilação e Deploy do Android
- **WHEN** o workflow `build_android.yml` é executado com `enviar_para_producao = true`, `publicar_nas_lojas = true` e `release_notes` JSON nos 9 idiomas
- **THEN** o estágio de compilação gera o `.aab` ofuscado e aprova a auditoria binária e o smoke test no emulador KVM, e o estágio de publicação após o corte da versão envia símbolos ao Sentry e Crashlytics, gera todos os 9 arquivos `whatsnew-<locale_google_play>` (e o array JSON dos 9 idiomas no fallback `androidpublisher v3`) e publica nas faixas `internal,production` da Google Play Store

#### Scenario: Compilação e Deploy do iOS
- **WHEN** o workflow `build_ios.yml` aprova a compilação do `.ipa`, a auditoria binária e o smoke test no iOS Simulator e conclui o envio para o TestFlight (`apple-id 6818883254`) com `enviar_para_producao = true` e `publicar_nas_lojas = true`
- **THEN** o runner macOS envia os `dSYMs` ao Crashlytics e símbolos ao Sentry, publica o `.ipa` via `xcrun altool` e o workflow `submit_ios_review.yml` gera o mapa JSON via `NOTAS_LANCAMENTO_JSON`, aguarda o processamento da build na Apple via `FastlaneCore::BuildWatcher` e executa `deliver` para submeter a versão à revisão da App Store com as notas nos 9 `locale_app_store` e `default`

### Requirement: Fichas de Loja Versionadas como Código nos 9 Idiomas Oficiais
O repositório MUST versionar `lojas/metadados/fichas/<bcp47>.yaml` nos 9 idiomas de `catalogoIdiomasOficiaisAresta` e `lojas/metadados/screenshots/roteiro.yaml` apenas em texto puro (sem binários de imagem sob `lojas/`), validados em todo PR quanto à paridade 1:1, limites de caracteres e URLs localizadas.

#### Scenario: Validação das 9 fichas e roteiro de screenshots em CI
- **WHEN** `validador_lojas_e_release_notes.dart validar-fichas` e `pipeline_ci_android_test.dart` são executados
- **THEN** confirmam paridade 1:1 com `catalogoIdiomasOficiaisAresta`, zero arquivos binários de imagem sob `lojas/`, limites de Google Play (`30`/`80`/`4000`) e App Store (`30`/`30`/`100`/`170`/`4000`), `urls.privacidade` apontando para `https://arestaclimb.com<prefixoWeb>/politica-de-privacidade-fixalog` e paridade das 5 telas no `roteiro.yaml` nos 9 idiomas

### Requirement: Workflow Manual de Sincronização de Fichas e Screenshots das Lojas
O repositório MUST disponibilizar `.github/workflows/sincronizar_fichas_lojas.yml` (`workflow_dispatch`, `dry_run: true` padrão, Actions em SHA-40) que gera metadados e screenshots nas resoluções das lojas publicando `preview-fichas-lojas`, e publica nas lojas apenas quando `dry_run == false`.

#### Scenario: Execução em modo dry_run padrão gera pré-visualização sem publicar
- **WHEN** `.github/workflows/sincronizar_fichas_lojas.yml` é disparado com `dry_run: true`
- **THEN** valida as 9 fichas, compõe metadados e screenshots em `1080×1920` (Google Play) e `1320×2868` (App Store 6.9"), sobe o artifact `preview-fichas-lojas` e NÃO executa escrita no Google Play (`androidpublisher v3`) nem no App Store Connect (`fastlane sincronizar_fichas` com `submit_for_review: false`)
