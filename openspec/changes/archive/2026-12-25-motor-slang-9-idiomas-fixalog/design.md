# Design

## Context

Veja `proposal.md` para a motivação ligada à **PEA-0049** e o recorte desta **Fatia 1** (motor `slang`, 9 idiomas na UI, protocolos YAML, `GenerationNotifier` e laudos EPUB 3 / PDF, eliminação dos ~70 desvios `ehPt`, dos textos literais presos em português/inglês e do hack `en_US` em produção). A Fatia 2 empilhada tratará a remoção global de `letterSpacing > 0`, migração RTL (`*Directional`), refinamento do seletor de idioma na `TelaTermosDeUso`, `InfoPlist.strings` iOS e guardas arquiteturais complementares.

## Goals / Non-Goals

**Goals:**
- Substituir integralmente `flutter gen-l10n` (`.arb` plano) por `slang` + `slang_flutter` (`base_locale: pt-BR`, `namespaces: true`, `lazy: false`, `translate_var: t`, `string_interpolation: braces`, diretório base `i18n/pt-BR/`), com `PluralResolver` explícito para `'pt'` e cache estático das 9 instâncias `Translations` para acesso síncrono $O(1)$ zero-allocation sem `BuildContext` (orçamento `< 4 ms`).
- Consumir a lista canônica `idiomasOficiaisAresta` de `lib/core/contratos/idiomas_oficiais.g.dart` (sincronizada byte a byte com `../aresta_api/openapi/generated/dart/idiomas_oficiais.dart` e validada em `paridade_contratos_aresta_api_test.dart`).
- Garantir que `GenerationNotifier` (`generation_provider.dart`) resolva sempre o idioma efetivo do laudo a partir de `idiomaAtivoProvider` / `ResolvedorIdioma.resolver` (fallback `'en'`, nunca `'pt-BR'`), assegurando embutimento de `NotoSansArabic`/`NotoSansJP`, `dir="rtl"` e tradução correta dos protocolos e laudos mesmo no 1º acesso com `idiomaPreferido == null` no SQLite.
- Remover integralmente os ~70 desvios `ehPt` e todos os textos literais em português/inglês auditados em telas, ViewModels, `GenerationNotifier` (`GenerationState.status`), `EpubDocumentBuilder`, `EpubPackagerService` (`OEBPS/nav.xhtml`), `VisualizadorRelatorioScreen` (`_buildModalProgressoUpload` e SnackBars), `HistoryScreen`, `IdentityFormViewModel`, `IdentitySetupScreen` (`opcaoNaoAssociado` / `opcaoOutroClube`), `SeletorTrechoVideoDialog`, `WizardScreen`, `main.dart` e `BetterFeedback` (delegate localizado para os 9 idiomas incluindo `it`/`nl`).
- Remover o hack `ehLocalePadraoRunnerTeste` (`en_US`) de `ResolvedorIdioma.obterLocaleEfetivo`.
- Adicionar os 10 dicionários YAML de protocolos em `assets/protocols/i18n/{it,nl}/` com normalização BCP 47 uniforme em todos os métodos de `ProtocolParser` e reporte de falhas inesperadas ao Sentry (`RegistroLogger`) tanto em `ProtocolParser` quanto em `TelaTermosDeUso`.
- Manter 100% de cobertura comportamental, espelhamento 1:1 e zero warnings em `flutter analyze --fatal-infos --fatal-warnings`.

**Non-Goals (Fatia 2 ou fora de escopo):**
- Remoção dos 34 `letterSpacing > 0`, migração dos 14 `EdgeInsets`/`Alignment` fixos para `*Directional`, refinamento visual do seletor na `TelaTermosDeUso` e `InfoPlist.strings` iOS (entregues na Fatia 2).
- Alteração de laudos já assinados ou remoção das fontes `NotoSans*` (inclusive `NotoSansJP`, obrigatórias nos pacotes EPUB 3 offline).

## Decisions

1. **Mapeamento `pt-BR` (BCP 47 no `slang`) ↔ `'pt'` (SQLite / `protocols/i18n` / `legal` / `aresta_api`) e `PluralResolver` em `pt`**:
   - `app/slang.yaml` usa `base_locale: pt-BR` (paridade 1:1 com `aresta_app/frontend/slang.yaml`), com arquivos base em `app/lib/core/l10n/i18n/pt-BR/<modulo>.i18n.yaml` e traduções em `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`.
   - `ResolvedorIdioma` deriva o catálogo de 9 idiomas (`idiomasSuportados`) a partir de `idiomasOficiaisAresta` (`lib/core/contratos/idiomas_oficiais.g.dart`), mantendo os códigos curtos (`'pt'`..`'nl'`) na persistência SQLite (`configuracao_app.idioma_preferido`), nas chaves de widget (`Key('opcao_idioma_$codigo')` — preservando `regressao_navegacao_abas_idioma_seed_1.json`), nos caminhos de protocolo (`assets/protocols/i18n/$codigo/`) e nos docs legais (`legal/repo/public/docs/$codigo/`).
   - **Prevenção de erro runtime de plural em `'pt'` no `slang`**: `slang` não possui resolver nativo em `_resolverMap` para `language == 'pt'`. Portanto, `ResolvedorIdioma` define `_resolverPluralPt` (mesma regra de `aresta_app/frontend/lib/idioma/controlador_idioma_app.dart`: `n == 0 ? (zero ?? other ?? '') : (n == 1 ? (one ?? other ?? '') : (other ?? ''))`), registra `LocaleSettings.setPluralResolverSync(language: 'pt', cardinalResolver: _resolverPluralPt)` na inicialização **e** pré-instancia um `static final Map<AppLocale, Translations>` em cache (passando `cardinalResolver: _resolverPluralPt` em `AppLocale.ptBr.buildSync(...)`), evitando tanto o erro `[slang] ERROR: Resolver for <lang = pt> not specified!` quanto re-alocações da árvore `Translations`.
   - Em `EpubDocumentBuilder` e `EpubPackagerService`, `langAttr` usa `'pt-BR'` para `'pt'` e o código canônico para os demais idiomas, preservando `dir="rtl"` exclusivamente para `'ar'`.

2. **Organização modular de `.i18n.yaml` em `app/lib/core/l10n/i18n/<locale>/`**:
   - 9 módulos coesos por domínio: `comum`, `termos`, `identidade`, `navegacao`, `protocolos`, `historico`, `wizard`, `relatorios` e `configuracoes`.
   - Todas as strings resgatadas dos ~70 desvios `ehPt` e dos trechos literais auditados (`EpubDocumentBuilder`, `EpubPackagerService`, `GenerationNotifier`, `VisualizadorRelatorioScreen`, `HistoryScreen`, `IdentityFormViewModel`, `IdentitySetupScreen`, `SeletorTrechoVideoDialog`, `WizardScreen`, `main.dart` e `BetterFeedback`) entram nos módulos correspondentes em todos os 9 idiomas, mantendo como texto `pt-BR` canônico o copywriting real já validado na UI em português.
   - Em `IdentitySetupScreen`, as constantes internas de seleção (`opcaoNaoAssociado` / `opcaoOutroClube` persistidas/comparadas) continuam desacopladas do texto exibido na UI, usando uma função pura de rótulo localizado via `slang`.
   - Para `BetterFeedback`, adicionar um `LocalizationsDelegate<FeedbackLocalizations>` enxuto apoiado no `slang` (`lib/features/feedback/l10n/delegado_localizacao_feedback.dart`, com teste espelhado `delegado_localizacao_feedback_test.dart`), eliminando alertas e textos em inglês quando o idioma ativo for `it` ou `nl`.

3. **Remoção limpa de `ehLocalePadraoRunnerTeste` e ergonomia de testes**:
   - `ResolvedorIdioma.obterLocaleEfetivo(BuildContext context, WidgetRef ref)` passa a retornar diretamente `ref.watch(idiomaAtivoProvider)` (sem inspecionar `Localizations.of` nem `en_US`).
   - `IdentityFormViewModel` deixa de usar default fixo `Locale locale = const Locale('pt')` em assinaturas públicas onde o idioma ativo vem do contexto/provider (usando o locale passado ou `ResolvedorIdioma.localeFallback`).
   - Em `app/test/helpers/ambiente_teste_l10n.dart` (espelhado por `ambiente_teste_l10n_test.dart`), fornecer sobrescrita explícita `localeSistemaProvider.overrideWithValue(const Locale('pt', 'BR'))` para testes de widget que exercitam fluxos em Português sem contaminar `lib/`.

4. **Resolução de idioma em `GenerationNotifier` (`generation_provider.dart`)**:
   - Em vez de ler apenas `_banco.obterConfiguracao()?.idiomaPreferido` com fallback `'pt-BR'`, `GenerationNotifier` recebe/lê o idioma efetivo resolvido (via `ref.read(idiomaAtivoProvider)` ou parâmetro injetado `Locale? localeAtivo` com fallback `ResolvedorIdioma.resolver(idiomaPreferidoSalvo: config?.idiomaPreferido, localeSistema: ...)` → `'en'`, nunca `'pt-BR'`), passando o código canônico para `EpubDocumentBuilder.gerarXhtml`, `EpubPackagerService.carregarFontesNotoSansParaIdioma` e `empacotarEpub`, `ConstrutorArvoreRelatorio` e tradução de `GenerationState.status`.

5. **Normalização BCP 47 uniforme e Fail-Fast com Sentry em `ProtocolParser` e `TelaTermosDeUso`**:
   - `ProtocolParser` extrai um normalizador interno `_normalizarCodigoIdioma(String? codigo)` baseado em `ResolvedorIdioma.extrairCodigoPrimarioSuportado(codigo) ?? 'en'` e aplica-o consistentemente em `garantirTraducoesCarregadas`, `obterTraducoesLocais` e `fromYaml`.
   - Em `ProtocolParser.garantirTraducoesCarregadas`, se ambos `rootBundle.loadString` e o fallback de disco falharem para um dos 5 protocolos canônicos do catálogo (`_idsProtocolosCatalogo`) em um idioma suportado, reportar via `RegistroLogger.instancia.logError(..., error: e, stackTrace: stackTrace)` (sem falsos positivos para IDs sintéticos em testes unitários).
   - Em `TelaTermosDeUso._carregarArquivoLegal` e `_carregarDocumentos`, reportar via `RegistroLogger.instancia.logError(..., error: e, stackTrace: stackTrace)` qualquer falha inesperada ao carregar o arquivo legal esperado do idioma ativo ou falha terminal de carregamento, nunca usando `catch (_) {}`.

## Matriz de Integração Transversal

- **Ciclo de vida de idioma e persistência (`SQLite` + nuvem)**:
  - *Primeiro acesso*: `ControladorIdiomaAtivo.build()` lê `banco.obterConfiguracaoSync(1)?.idiomaPreferido`; se nulo/vazio, resolve `localeSistemaProvider` (BCP 47 → 9 idiomas) com fallback `'en'`.
  - *Troca manual*: `selecionarIdioma(codigo)` normaliza via `ResolvedorIdioma.resolver`, grava código curto (`'pt'`..`'nl'`) no SQLite preservando `acceptedTermsVersion`/`dataHoraAceiteTermos`, dispara `SincronizadorIdiomaPerfil.agendarSincronizacao` (debounce 500 ms) e sincroniza `LocaleSettings` na raiz.
  - *Interoperabilidade de perfil remoto*: `AutenticacaoNuvemService._aplicarInteroperabilidadeIdiomaAposLeituraRemota` chama `adotarIdiomaRemoto(idiomaRemoto)`, aceitando `'it'`, `'it-IT'`, `'nl'`, `'nl-NL'` e os demais 7 idiomas sem sobrescrever preferência manual explícita.
  - *Compatibilidade com `versao_legal.g.dart`*: executar `dart run bin/atualizar_versao_legal.dart` em `ferramentas/atualizador_legal/` após atualizar `app/legal/repo` → adiciona 4 hashes (`it/*`, `nl/*`) em `kHashesLegais` preservando `kVersaoLegal` intacta. Aviso legal holandês validado em `l10n_parity_test.dart` como `'Braziliaans Portugees (pt-BR)'` (sem hífen, idêntico ao PR 1 `arestaclimb.com#33`).
- **Superfícies de UI, protocolos, laudos e `BetterFeedback`**:
  - `FixalogApp` (`app/lib/main.dart`) monta `TranslationProvider` envolvendo `BetterFeedback` (com `DelegadoLocalizacaoFeedback` + `GlobalMaterialLocalizations.delegates`) e `MaterialApp`, mantendo `ZoomPageTransitionsBuilder(allowSnapshotting: false)` no Android, `supportedLocales: ResolvedorIdioma.localesSuportados` (9 locales), `Key('dropdown_idioma_config')`, `Key('opcao_idioma_$codigo')` em `TelaConfiguracoes` e `Key('seletor_idioma_termos')` em `TelaTermosDeUso` (que já passa a exibir automaticamente os 9 idiomas!).
  - `ProtocolParser` carrega os 5 protocolos estruturais (IDs canônicos em inglês inalterados) + 45 dicionários YAML em `assets/protocols/i18n/<locale>/` com fallback em `'en'`.
  - `GenerationNotifier`, `EpubDocumentBuilder`, `EpubPackagerService` (`OEBPS/nav.xhtml`) e `ConstrutorArvoreRelatorio` consomem `ResolvedorIdioma.obterTraducoesPorCodigo(codigoIdioma)` (síncrono, fora de `BuildContext`, seguro em `Isolate.run`), mantendo `EpubPackagerService` com as 3 famílias `NotoSans*` (inclusive `NotoSansJP`).
  - `formatarDataHoraExclusaoLocal` (`intl`) e `TelaContaExclusaoAgendada` validados também para `'it'` e `'nl'`.
- **Verificação ponta a ponta, caos e smoke**:
  - *Jornada E2E*: `app/test/core/l10n/jornada_internacionalizacao_e2e_test.dart` exercitando o fluxo real de produção (`FixalogApp` + `BancoDadosLocal.abrirEmMemoria()`): boot em `it_IT` com `idiomaPreferido == null` → geração real de laudo via `GenerationNotifier` / `EpubDocumentBuilder` / `EpubPackagerService` em `it` e em `ar` (`idiomaPreferido == null`, verificando embutimento de `NotoSansArabic`, `dir="rtl"`, `nav.xhtml` localizado e zero textos presos em português) → troca manual em `TelaConfiguracoes` para `nl` e `ar` → persistência no SQLite → carregamento real de protocolo YAML (`route_opening`) com tag regional (`it-IT`, `nl-NL`) preservando IDs canônicos.
  - *Escala / Complexidade*: `N/A` nesta fatia — lookups `slang` são getters compilados $O(1)$ em mapa estático pré-instanciado sem coleções dinâmicas de UI.
  - *Harnesses de Caos e Smoke*:
    - `test/caos/regressao_caminhos_test.dart` (`regressao_navegacao_abas_idioma_seed_1.json`) e `test/caos/motor_robo_caotico.dart` (atualizado para 9 idiomas).
    - `lib/core/smoke_ci/executor_jornada_smoke.dart` e `integration_test/fluxo_termos_de_uso_test.dart` validados sem depender do hack `en_US` removido.

## Risks / Trade-offs

- **Risco**: Testes de widget legados sem `localeSistemaProvider` passarem a rodar em Inglês no runner `en_US` ao remover `ehLocalePadraoRunnerTeste`. → **Mitigação**: auditar todos os testes em `app/test/` e `app/integration_test/`, aplicando o helper explícito de Português onde o teste verifica copywriting em PT-BR e mantendo testes dedicados de detecção real de `en_US`, `it_IT`, `nl_NL`, `ar_SA` e `ko_KR`.
- **Risco**: Localização de strings que antes estavam hardcoded em português em `EpubDocumentBuilder`/`EpubPackagerService`/`VisualizadorRelatorioScreen`/`HistoryScreen`/`GenerationNotifier` quebrar testes antigos que asseriam strings em português sem locale explícito. → **Mitigação**: preservar exatamente os textos em `pt-BR` nos arquivos `i18n/pt-BR/*.i18n.yaml` e injetar `Locale('pt')` onde o teste antigo pressupõe português.
- **Risco**: `slang` gerar avisos no `flutter analyze --fatal-infos --fatal-warnings` ou ser barrado por `license_headers_test.dart` / `test_structure_mirror_test.dart`. → **Mitigação**: arquivos gerados terminam em `.g.dart` dentro de `lib/core/l10n/generated/` (isentos nos dois testes arquiteturais) e toda validação roda `flutter analyze --fatal-infos --fatal-warnings` + `flutter test`.
