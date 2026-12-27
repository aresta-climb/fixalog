# Tasks

## 1. TDD Red — Guardas Arquiteturais de CI (4 Novos Testes)

- [x] 1.1 Criar em `app/test/architecture/` (com cabeçalho SPDX) as 4 novas guardas arquiteturais e confirmar falha inicial (*Red*) contra o código atual:
  - `proibicao_letter_spacing_test.dart` (proíbe `\bletterSpacing\s*:` em `app/lib/` e `letter-spacing\s*:` em `epub_document_builder.dart`);
  - `proibicao_desvio_idioma_inline_test.dart` (varre todo `app/lib/` excluindo `generated/`/`*.pb*.dart`/`*.g.dart`/`firebase_options.dart`, bloqueando `\behPt\b` e `(==|!=)\s*['"](pt|pt-BR|pt_BR|en|en-US|en_US|es|fr|de|it|nl|ja|ar)['"]`, com allowlist documentada apenas para `resolvedor_idioma.dart`, `epub_document_builder.dart`, `epub_packager_service.dart`, `protocol_parser.dart` e `tela_termos_de_uso.dart`);
  - `rtl_direcionalidade_test.dart` (proíbe `EdgeInsets.fromLTRB`, `EdgeInsets.only(left/right)`, `Alignment.*Left/*Right`, `TextAlign.left/right`, `Border(left/right)`, `Positioned(left/right)`, `BorderRadius.only(topLeft|topRight|bottomLeft|bottomRight)` e `BorderRadius.horizontal(left|right)` em `app/lib/`, além de `border-left|right`, `margin-left|right`, `padding-left|right`, `text-align: left|right` e shorthands CSS `margin:`/`padding:` de 4 valores assimétricos em `epub_document_builder.dart`);
  - `ios_info_plist_l10n_test.dart` (valida `CFBundleLocalizations` nos 9 idiomas em `Info.plist`, quotação OpenStep de `"pt-BR"` / `"pt-BR.lproj/InfoPlist.strings"`, unicidade de todos os IDs 24-hex e cadeia completa `PBXFileReference -> PBXVariantGroup -> PBXGroup + PBXBuildFile -> PBXResourcesBuildPhase` + `knownRegions` em `project.pbxproj`, e sintaxe linha a linha `^"([A-Za-z0-9_]+)"\s*=\s*"((?:[^"\\]|\\.)+)";$` das 7 chaves `*UsageDescription` não vazias nos 9 `.lproj/InfoPlist.strings`).

## 2. Tipografia, Direcionalidade RTL (UI + EPUB 3) e Polimento dos Termos de Uso

- [x] 2.1 Remover todas as 33 ocorrências remanescentes de `letterSpacing` nos 8 arquivos de `app/lib/` (`main.dart`, `history_screen.dart`, `home_screen.dart`, `new_protocol_screen.dart`, `identity_setup_screen.dart`, `visualizador_relatorio_screen.dart`, `tela_configuracoes.dart`, `wizard_screen.dart`) e as 2 ocorrências de `letter-spacing` em `app/lib/core/services/epub_document_builder.dart`
- [x] 2.2 Migrar todas as propriedades físicas de layout/alinhamento/borda/posicionamento em `app/lib/` (`construtor_feedback_usuario.dart`, `history_screen.dart`, `new_protocol_screen.dart`, `identity_setup_screen.dart`, `tela_configuracoes.dart`, `wizard_screen.dart`) para `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional` e `BorderDirectional`, migrar `border-left`, `text-align: left` e `margin: 4px 0 8px 20px` no CSS de `epub_document_builder.dart` para propriedades lógicas (`border-inline-start`, `text-align: start`, `margin-block`/`margin-inline-start`/`margin-inline-end`), e emitir `<spine page-progression-direction="rtl">` em `epub_packager_service.dart` para laudos em Árabe (`ar`), atualizando testes em `epub_document_builder_test.dart` e `epub_packager_service_test.dart`
- [x] 2.3 Polir o seletor compacto `Key('seletor_idioma_termos')` em `app/lib/features/onboarding/views/tela_termos_de_uso.dart` (pílula discreta com borda, ícone de idioma, sigla ISO e seta + `Icons.check` no idioma ativo, sem bandeiras) e cobrir o comportamento atualizado em `app/test/features/onboarding/views/tela_termos_de_uso_test.dart`

## 3. Permissões Nativas iOS nos 9 Idiomas

- [x] 3.1 Criar os 9 arquivos `app/ios/Runner/<locale>.lproj/InfoPlist.strings` (`pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`) com as 7 chaves `*UsageDescription` traduzidas com precisão técnica, registrar `CFBundleLocalizations` e alinhar os 7 valores fallback ao Inglês (`developmentRegion = en`) em `app/ios/Runner/Info.plist`, e vincular o `PBXVariantGroup`, `PBXFileReference`, `PBXBuildFile`, `PBXResourcesBuildPhase` e `knownRegions` (com aspas duplas OpenStep obrigatórias em `"pt-BR"` e `"pt-BR.lproj/InfoPlist.strings"`) em `app/ios/Runner.xcodeproj/project.pbxproj`

## 4. Overflow Multilíngue, Documentação e Validação Integral

- [x] 4.1 Criar `app/test/core/l10n/overflow_multilingue_test.dart` (com cabeçalho SPDX) usando o `ThemeData` real de produção do `FixalogApp` (`NotoSans`, `ElevatedButtonThemeData`, `InputDecorationTheme`) e renderizando `TelaTermosDeUso`, `IdentitySetupScreen` (Etapas 1 e 2), `TelaContaExclusaoAgendada`, `HomeScreen` / `NewProtocolScreen`, `HistoryScreen`, `WizardScreen` (`inspecao_visual.yaml`), `VisualizadorRelatorioScreen` e `TelaConfiguracoes` em `360×800` com `TextScaler.linear(1.3)` para `ar` (RTL), `de`, `ja`, `it` e `nl`, corrigindo qualquer eventual overflow encontrado nas telas
- [x] 4.2 Atualizar `AGENTS.md` (referências de `slang`, 9 idiomas e guardas de CI) e executar `flutter analyze --fatal-infos --fatal-warnings`, `flutter test --coverage` (verificando `UNCOVERED_DIFF_LINES=0`) e `flutter test test/caos/regressao_caminhos_test.dart` confirmando 100% verde

## Workflow follow-up

- Concluir Portão 2 com `revisor-fix-2` (`CODIGO_APROVADO`) antes de arquivar a mudança OpenSpec.
- Sincronizar delta specs para `openspec/specs/internacionalizacao-app/spec.md`, validar `openspec validate internacionalizacao-app --type spec --strict` e mover para `openspec/changes/archive/`.
