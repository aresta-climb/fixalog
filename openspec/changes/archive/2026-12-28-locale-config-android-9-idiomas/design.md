# Design Técnico: `android:localeConfig`, Paridade `aresta_api` e Reação Completa a `didChangeLocales` (`PMA-0055` — PR 6a)

## Arquitetura da Mudança

### 1. Contratos Canônicos (`aresta_api` → `app/lib/core/contratos/`)
- Atualiza o submódulo `aresta_api` para o commit `198c494` (`aresta-climb/aresta_api#66`).
- Sincroniza byte-a-byte `app/lib/core/contratos/idiomas_oficiais.g.dart` e `app/lib/core/contratos/perfil.g.dart` a partir de `aresta_api/openapi/generated/dart/{idiomas_oficiais,perfil}.dart`, garantindo conformidade total com `paridade_contratos_aresta_api_test.dart`.

### 2. Android 13+ Per-App Language (`locales_config.xml` + `AndroidManifest.xml` + Guardas Arquiteturais)
- Cria `app/android/app/src/main/res/xml/locales_config.xml` declarando exatamente as 9 tags BCP 47 oficiais (`pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`).
- Adiciona `android:localeConfig="@xml/locales_config"` no elemento `<application>` em `app/android/app/src/main/AndroidManifest.xml`.
- Cria `app/test/architecture/android_locale_config_test.dart` (cabeçalho SPDX MPL-2.0 obrigatório):
  - Remove comentários XML (`<!-- ... -->`) antes de inspecionar o manifesto (mesmo padrão de `rtl_direcionalidade_test.dart`);
  - Valida `android:localeConfig="@xml/locales_config"` e `android:supportsRtl="true"` dentro da tag `<application ...>`;
  - Valida que `.MainActivity` mantém `locale` e `layoutDirection` em `android:configChanges`;
  - Valida paridade 1:1 (ordem, conjunto exato e ausência de duplicatas) de `res/xml/locales_config.xml` contra `catalogoIdiomasOficiaisAresta.map((e) => e.codigoBcp47)`.
- Deriva `localesIos` em `app/test/architecture/ios_info_plist_l10n_test.dart` de `catalogoIdiomasOficiaisAresta` para eliminar a lista literal duplicada.

### 3. Derivação Canônica em `ResolvedorIdioma`, Rebuilds Determinísticos e `didChangeLocales`
- Em `app/lib/core/l10n/resolvedor_idioma.dart`:
  - Adiciona campo `codigoBcp47` a `OpcaoIdiomaSuportado` e deriva `_metadadosPorCodigo` e `idiomasSuportados` diretamente de `catalogoIdiomasOficiaisAresta` (mapeando apenas `codigoBase` → `AppLocale`, eliminando literais duplicados de `nomeAutonimo`, `ehRtl` e `codigoBcp47`).
  - Simplifica `obterTagBcp47Laudo(String? codigo)` para `obterOpcaoPorCodigo(codigo).codigoBcp47`.
  - Em `ControladorIdiomaAtivo`:
    - Rastreia `List<Locale>? _ultimosLocalesSistema;` (atualizado por `sincronizarComLocalesSistema`);
    - Em `build()`, calcula deterministicamente `_selecionadoManualmente = ResolvedorIdioma.extrairCodigoPrimarioSuportado(salvo) != null;` (sempre resetando para `false` quando `salvo == null`) e usa `_ultimosLocalesSistema ?? localesSistema` ao invocar `ResolvedorIdioma.resolver`, impedindo que invalidações/rebuilds revertam para o locale antigo de cold start;
    - Expõe `void sincronizarComLocalesSistema(List<Locale>? localesSistema)`: sempre registra `_ultimosLocalesSistema = localesSistema;` (em `O(1)`, zero I/O SQLite); se `_selecionadoManualmente == true`, preserva a preferência manual; caso contrário, resolve via `ResolvedorIdioma.resolver(localesSistema: localesSistema)` e atualiza `state` + `ResolvedorIdioma.sincronizarLocaleSlang(novoLocale)`.
- Em `app/lib/main.dart`:
  - `_FixalogAppState` adota `with WidgetsBindingObserver`, registra `WidgetsBinding.instance.addObserver(this)` em `initState()`, remove em `dispose()`, e sobrescreve `didChangeLocales(List<Locale>? locales)` delegando para `ref.read(idiomaAtivoProvider.notifier).sincronizarComLocalesSistema(locales)`.

### 4. Reatividade Integral em `TelaTermosDeUso` e `WizardScreen` / `WizardStateController`
- **`TelaTermosDeUso` (`app/lib/features/onboarding/views/tela_termos_de_uso.dart`)**:
  - Adiciona contador monotônico `int _geracaoCarregamento = 0;` em `_TelaTermosDeUsoState`: `_carregarDocumentos` incrementa a geração e só aplica `setState` quando `mounted && geracao == _geracaoCarregamento`, evitando corridas assíncronas em trocas rápidas de idioma.
  - Adiciona `ref.listen<Locale>(idiomaAtivoProvider, (anterior, proximo) { if (anterior?.languageCode != proximo.languageCode) unawaited(_carregarDocumentos(proximo.languageCode)); })` em `build()`, mantendo o seletor manual (`PopupMenuButton.onSelected`) delegando apenas a `selecionarIdioma(codigo)` sem disparo duplicado.
- **`WizardStateController` (`app/lib/features/wizard/controllers/wizard_state_controller.dart`) e `WizardScreen` (`app/lib/features/wizard/views/wizard_screen.dart`)**:
  - Adiciona `Future<void> relocalizarProtocoloAtivo(String codigoIdioma)` com contador de geração `_geracaoRelocalizacao` (guarda contra corridas assíncronas e troca de sessão):
    1. Sai imediatamente se `state.protocol == null || state.protocolRawYaml.isEmpty`;
    2. Aguarda `ProtocolParser.garantirTraducoesCarregadas(codigoIdioma)` e valida `geracao == _geracaoRelocalizacao`, `state.sessionId == sessaoAlvo` e `state.protocolRawYaml == yamlAlvo`;
    3. Faz re-parse `ProtocolParser.fromYaml(yamlAlvo, codigoIdioma: codigoIdioma)` e indexa recursivamente todos os `Step`s (blocos + sub-steps de `SelecaoRamo`) por `step.id`;
    4. Reconstrói `queue` preservando exatamente a ordem e todos os `step.id`s injetados por `ramoInjectedStepIds`;
    5. Reconstrói `lists` (inclusive sub-listas aninhadas `subLista__parentItemId`) atualizando `tipoLabel`, `tipoIconName` e `tipo` pelo `tipoId` no novo protocolo;
    6. Emite `state.copyWith(protocol: novoProtocolo, queue: novaFila, lists: novasListas)`, preservando 100% intactos `sessionId`, `currentIndex`, `answers`, `refSelections`, `expandedListItems`, `ramoInjectedStepIds`, `possuiAlteracoesPendentes` e `processandoMidiasPorCampo`.
  - Em `_WizardScreenState.build`, registra `ref.listen<Locale>(idiomaAtivoProvider, (anterior, proximo) { ... })` chamando `relocalizarProtocoloAtivo(proximo.languageCode)`.

## Matriz de Integração Transversal

| Dimensão do Repositório | Impacto / Integração | Verificação |
|---|---|---|
| **Árvore raiz (`main.dart`) e `didChangeLocales` com `android:configChanges`** | `_FixalogAppState` observa `didChangeLocales` via `WidgetsBindingObserver` e atualiza `idiomaAtivoProvider` + `LocaleSettings` + `BetterFeedback` + `MaterialApp` + `Directionality` (`RTL` em `ar`) em `O(1)` sem recriar `MainActivity`. | `resolvedor_idioma_test.dart`, `main_test.dart` (via `tester.platformDispatcher.localesTestValue`) |
| **Primeiro acesso (`TelaTermosDeUso`)** | `ref.listen<Locale>(idiomaAtivoProvider, ...)` recarrega `_termosMarkdown` e `_politicaMarkdown` no novo idioma (com guarda de geração contra corrida assíncrona) quando `didChangeLocales` ou `adotarIdiomaRemoto` dispara. | `tela_termos_de_uso_test.dart` |
| **Formulário em campo (`WizardScreen` / `WizardStateController`)** | `relocalizarProtocoloAtivo` relocaliza títulos, instruções, labels, opções e `ListItemRecord`s sem perder respostas, ramos injetados, listas ou mídia em processamento. | `wizard_state_controller_test.dart`, `wizard_screen_test.dart` |
| **Contratos canônicos `aresta_api` e laudos EPUB 3** | `idiomas_oficiais.g.dart` e `perfil.g.dart` sincronizados byte-a-byte; `obterTagBcp47Laudo` deriva diretamente de `catalogoIdiomasOficiaisAresta` preservando 100% da saída sem alterar assinaturas XML-DSig. | `paridade_contratos_aresta_api_test.dart`, `resolvedor_idioma_test.dart`, `epub_document_builder_test.dart` |
| **Guardiões de i18n, RTL, iOS, SPDX e Espelhamento 1:1** | Zero desvios inline por idioma, zero `letterSpacing`, cabeçalho SPDX MPL-2.0, espelhamento 1:1 e `ios_info_plist_l10n_test.dart` derivado de `catalogoIdiomasOficiaisAresta`. Sem processamento sobre coleções grandes na UI (**validação anti-flaky de escala: N/A justificado**). | `android_locale_config_test.dart`, `ios_info_plist_l10n_test.dart`, `l10n_parity_test.dart`, `proibicao_desvio_idioma_inline_test.dart`, `proibicao_letter_spacing_test.dart`, `rtl_direcionalidade_test.dart`, `license_headers_test.dart`, `test_structure_mirror_test.dart` |
| **Harnesses de Caos e Smoke Test Pós-Build** | Mudança preserva integralmente a árvore raiz e o manifesto empacotado no AAB/APK de release (`N/A` para novas etapas no smoke nesta fatia; todas as suítes de caos e smoke continuam passando). | `flutter test --coverage` completo (0 arquivos tocados abaixo de 100%) |
