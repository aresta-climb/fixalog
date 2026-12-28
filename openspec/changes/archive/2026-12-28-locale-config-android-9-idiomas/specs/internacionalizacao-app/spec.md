# Especificação Delta: Internacionalização e Suporte Multilinguagem do Aplicativo (`internacionalizacao-app`)

## ADDED Requirements

### Requirement: Declaração nativa `android:localeConfig` e reação integral em runtime a `didChangeLocales`
O aplicativo Android MUST declarar `android:localeConfig="@xml/locales_config"` em `AndroidManifest.xml` apontando para `res/xml/locales_config.xml` em paridade 1:1 com `catalogoIdiomasOficiaisAresta`, e `_FixalogAppState`, `ControladorIdiomaAtivo`, `TelaTermosDeUso` e `WizardScreen`/`WizardStateController` MUST reagir a `didChangeLocales` sem perder rascunhos nem sobrescrever preferência manual.

#### Scenario: Manifesto Android e `locales_config.xml` espelham 1:1 o catálogo oficial de `aresta_api`
- **WHEN** a suíte arquitetural `app/test/architecture/android_locale_config_test.dart` valida `AndroidManifest.xml` (desconsiderando comentários XML) e `res/xml/locales_config.xml`
- **THEN** confirma `android:localeConfig="@xml/locales_config"` e `android:supportsRtl="true"` na tag `<application>`, presença de `locale` e `layoutDirection` em `android:configChanges` da `.MainActivity` e paridade exata (ordem, conjunto e ausência de duplicatas) entre os `<locale android:name="...">` do XML e `catalogoIdiomasOficiaisAresta.map((e) => e.codigoBcp47)`

#### Scenario: Troca de idioma por aplicativo no Android 13+ atualiza o app em runtime e sobrevive a rebuilds sem sobrescrever preferência manual
- **WHEN** o sistema operacional dispara `didChangeLocales` com `FixalogApp` montado em memória (sem preferência manual salva no SQLite)
- **THEN** `ControladorIdiomaAtivo` atualiza `_ultimosLocalesSistema` e o idioma ativo em `O(1)` (sincronizando `LocaleSettings` e `Directionality` em `ar` sem I/O SQLite), mantém esse locale caso o provider reconstrua (`build()`) e recalcula `_selecionadoManualmente` de forma determinística
- **AND** se o usuário já definiu preferência explícita no aplicativo, o idioma escolhido permanece preservado

#### Scenario: `TelaTermosDeUso` recarrega Termos e Política de Privacidade Markdown quando o idioma muda via `didChangeLocales`
- **WHEN** `TelaTermosDeUso` está montada no primeiro acesso e `idiomaAtivoProvider` muda (por `didChangeLocales`, `adotarIdiomaRemoto` ou seletor de idioma)
- **THEN** `_TelaTermosDeUsoState` recarrega `_termosMarkdown` e `_politicaMarkdown` no novo idioma com guarda contra corridas assíncronas em trocas rápidas

#### Scenario: `WizardScreen` relocaliza o protocolo ativo sem perder respostas, ramos injetados ou itens de lista
- **WHEN** o usuário está preenchendo um protocolo aberto no `WizardScreen` (com respostas, ramos selecionados e itens em `StepListaAcoes`) e `idiomaAtivoProvider` muda via `didChangeLocales`
- **THEN** `WizardStateController.relocalizarProtocoloAtivo` recarrega os textos do protocolo no novo idioma atualizando `protocol`, `queue` (preservando a ordem e os `step.id`s injetados por `ramoInjectedStepIds`) e `lists` (atualizando `tipoLabel`, `tipoIconName` e `tipo` por `tipoId`) mantendo intactos `sessionId`, `currentIndex`, `answers`, `refSelections`, `expandedListItems`, `possuiAlteracoesPendentes` e `processandoMidiasPorCampo`
