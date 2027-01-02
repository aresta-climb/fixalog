# Tarefas: `android:localeConfig`, Paridade `aresta_api` e Reação Completa a `didChangeLocales` (`PMA-0055` — PR 6a)

## 1. Sincronização de Contratos `aresta_api`
- [x] 1.1 Sincronizar byte-a-byte `app/lib/core/contratos/idiomas_oficiais.g.dart` e `app/lib/core/contratos/perfil.g.dart` com `aresta_api/openapi/generated/dart/{idiomas_oficiais,perfil}.dart` e confirmar `paridade_contratos_aresta_api_test.dart`.

## 2. Android 13+ `android:localeConfig` e Paridade Arquitetural (TDD)
- [x] 2.1 Criar teste arquitetural `app/test/architecture/android_locale_config_test.dart` (Red) removendo comentários XML, validando `android:localeConfig="@xml/locales_config"` e `android:supportsRtl="true"` na tag `<application>`, `locale` e `layoutDirection` em `android:configChanges` da `.MainActivity`, e paridade 1:1 de `res/xml/locales_config.xml` com `catalogoIdiomasOficiaisAresta`; derivar `localesIos` de `catalogoIdiomasOficiaisAresta` em `ios_info_plist_l10n_test.dart`.
- [x] 2.2 Criar `app/android/app/src/main/res/xml/locales_config.xml` e adicionar `android:localeConfig="@xml/locales_config"` em `app/android/app/src/main/AndroidManifest.xml` (Green).

## 3. `ResolvedorIdioma`, `ControladorIdiomaAtivo` e `didChangeLocales` em `FixalogApp` (TDD)
- [x] 3.1 Adicionar testes (Red) em `app/test/core/l10n/resolvedor_idioma_test.dart` (paridade 1:1 com `catalogoIdiomasOficiaisAresta`, `sincronizarComLocalesSistema` com e sem preferência explícita, sobrevivência a rebuild/invalidação via `_ultimosLocalesSistema` e reset determinístico de `_selecionadoManualmente`) e em `app/test/main_test.dart` (via `tester.platformDispatcher.localesTestValue` verificando `MaterialApp`, `BetterFeedback` e `Directionality.rtl` em `ar`).
- [x] 3.2 Derivar `ResolvedorIdioma` de `catalogoIdiomasOficiaisAresta`, implementar `_ultimosLocalesSistema` + reset determinístico de `_selecionadoManualmente` + `sincronizarComLocalesSistema` em `ControladorIdiomaAtivo` e registrar `WidgetsBindingObserver.didChangeLocales` em `_FixalogAppState` (`app/lib/main.dart`) (Green).

## 4. Reatividade Integral em `TelaTermosDeUso` e `WizardScreen` / `WizardStateController` (TDD)
- [x] 4.1 Adicionar testes (Red) em `app/test/features/onboarding/views/tela_termos_de_uso_test.dart` (recarregamento de Markdown ao mudar `idiomaAtivoProvider` sem usar o botão manual, com guarda de corrida assíncrona), `app/test/features/wizard/controllers/wizard_state_controller_test.dart` (`relocalizarProtocoloAtivo` preservando `sessionId`, `currentIndex`, `answers`, `refSelections`, `ramoInjectedStepIds`, `lists`, `expandedListItems`, `possuiAlteracoesPendentes` e `processandoMidiasPorCampo`) e `app/test/features/wizard/views/wizard_screen_test.dart` (troca de `idiomaAtivoProvider` com formulário aberto relocalizando a UI sem perder respostas).
- [x] 4.2 Implementar `ref.listen<Locale>(idiomaAtivoProvider, ...)` + guarda de geração em `_TelaTermosDeUsoState` (`tela_termos_de_uso.dart`), `WizardStateController.relocalizarProtocoloAtivo` (`wizard_state_controller.dart`) e `ref.listen<Locale>(idiomaAtivoProvider, ...)` em `_WizardScreenState` (`wizard_screen.dart`) (Green).

## 5. Verificação Completa (Gate Exato de CI e 100% nos Arquivos Tocados)
- [x] 5.1 Executar `flutter analyze --fatal-infos --fatal-warnings`, `flutter test --coverage`, `dart run tool/release_tools/verificar_cobertura_lcov.dart coverage/lcov.info --minimo 97.0` (confirmando **100% de cobertura** e zero linhas descobertas em todos os arquivos tocados) e `npx openspec validate locale-config-android-9-idiomas --strict`.
