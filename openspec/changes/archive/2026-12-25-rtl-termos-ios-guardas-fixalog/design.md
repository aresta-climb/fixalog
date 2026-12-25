# Design Técnico — Fatia 2: RTL, Tipografia, Termos, Permissões iOS e Guardas de CI (PEA-0049)

## Contexto e Referência de Governança

- **PEA Aprovada:** `PEA-0049` (*Internacionalização Global do Fixalog em 9 Idiomas com Motor Unificado `slang`*, `aresta_api` PR `#49`) e seu Anexo Técnico (`§3.2`, `§3.3`, `§3.5`, `§4`).
- **Base Empilhada:** deriva diretamente do commit da Fatia 1 (`feat/pea-0049-fixalog-motor-slang-9-idiomas`, Draft PR `#30`, 100% CI verde) que já migrou todo o código de produção para `slang` nos 9 idiomas.
- **Princípios `AGENTS.md`:** Princípio I (PT-BR, proibição de `letterSpacing`, APIs `*Directional` e proibição de desvios inline), Princípio III–V (TDD Red-Green-Refactor, 100% de cobertura, anti-mocking, Fakes determinísticos), Princípio IX (preservação das fontes `NotoSans*` nos laudos EPUB 3 / PDF offline), Princípio X (preservação de `ZoomPageTransitionsBuilder(allowSnapshotting: false)` e ausência de `BackdropFilter`).

## Decisões Arquiteturais

### Decisão 1: Proibição Integral de `letterSpacing` em `app/lib/` e `letter-spacing` no CSS EPUB
- Em Flutter (Skia/Impeller) e em renderizadores WebView/EPUB, qualquer `letterSpacing` diferente de zero (positivo ou negativo) interfere na modelagem de glifos cursivos do Árabe (*Arabic shaping*), desconectando letras ou sobrepondo diacríticos.
- Removeremos **todas as 33 ocorrências remanescentes** de `letterSpacing:` nos 8 arquivos de `app/lib/` (`main.dart`, `history_screen.dart`, `home_screen.dart`, `new_protocol_screen.dart`, `identity_setup_screen.dart`, `visualizador_relatorio_screen.dart`, `tela_configuracoes.dart`, `wizard_screen.dart`) e **as 2 ocorrências** de `letter-spacing: 0.04em` em `app/lib/core/services/epub_document_builder.dart`.
- A guarda `app/test/architecture/proibicao_letter_spacing_test.dart` espelha o padrão do `aresta_app`, rejeitando qualquer `\bletterSpacing\s*:` em `app/lib/` (exceto `generated/`) e também `letter-spacing\s*:` em `epub_document_builder.dart`.

### Decisão 2: Direcionalidade RTL Completa (UI Flutter + CSS Lógico + `spine` RTL no EPUB 3)
- Migrar todas as ocorrências auditadas em `app/lib/`:
  - `EdgeInsets.fromLTRB(l, t, r, b)` → `EdgeInsetsDirectional.fromSTEB(l, t, r, b)` (`construtor_feedback_usuario.dart:74`, `wizard_screen.dart:897,1259,1320,2319`);
  - `EdgeInsets.only(left: ..., right: ...)` → `EdgeInsetsDirectional.only(start: ..., end: ...)` (`identity_setup_screen.dart:132`, `wizard_screen.dart:1522`);
  - `Alignment.topLeft`/`bottomRight`/`centerLeft`/`centerRight` → `AlignmentDirectional.topStart`/`bottomEnd`/`centerStart`/`centerEnd` (`history_screen.dart:144-145`, `new_protocol_screen.dart:48-49,348`, `identity_setup_screen.dart:281-282`, `tela_configuracoes.dart:97-98`, `wizard_screen.dart:204-205,450,482`);
  - `Border(left: ...)` → `BorderDirectional(start: ...)` (`wizard_screen.dart:1524`);
  - `Positioned(left/right: ...)` → `PositionedDirectional(start/end: ...)` (`history_screen.dart:152,166`, `new_protocol_screen.dart:56,70,315`, `tela_configuracoes.dart:103`, `wizard_screen.dart:210`).
- Em `EpubDocumentBuilder.gerarCss` (`app/lib/core/services/epub_document_builder.dart`):
  - Substituir `border-left:` (linhas 157, 269, 435) por `border-inline-start:`;
  - Substituir `text-align: left;` (linha 355) por `text-align: start;`;
  - Substituir `margin: 4px 0 8px 20px;` em `.conteudo-markdown ul, .conteudo-markdown ol` (linha 497) por propriedades lógicas (`margin-block: 4px 8px; margin-inline-start: 20px; margin-inline-end: 0;`).
- Em `EpubPackagerService.empacotarEpub` (`app/lib/core/services/epub_packager_service.dart`):
  - Emitir `<spine page-progression-direction="rtl">` em `OEBPS/content.opf` quando o laudo for gerado em idioma RTL (`ehRtl == true`), mantendo `<spine>` nos idiomas LTR.
- A guarda `app/test/architecture/rtl_direcionalidade_test.dart` bloqueia permanentemente:
  - Em todo `app/lib/` (exceto `generated/`): `EdgeInsets.fromLTRB`, `EdgeInsets.only` com `left`/`right`, `Alignment.*Left`/`*Right`, `TextAlign.left`/`right`, `Border(` com `left`/`right`, `Positioned(` com `left`/`right`, `BorderRadius.only(topLeft|topRight|bottomLeft|bottomRight)` e `BorderRadius.horizontal(left|right)`;
  - Em `epub_document_builder.dart`: `border-left|right`, `margin-left|right`, `padding-left|right`, `text-align: left|right` e shorthands CSS `margin:`/`padding:` de 4 valores assimétricos (`right != left`).

### Decisão 3: Proibição de Desvios Inline por Idioma em Todo `app/lib/` (`proibicao_desvio_idioma_inline_test.dart`)
- Varre **todo `app/lib/`** (excluindo apenas `generated/`, `*.pb*.dart`, `*.g.dart` e `firebase_options.dart`) bloqueando `\behPt\b` e qualquer comparação literal `(==|!=)\s*['"](pt|pt-BR|pt_BR|en|en-US|en_US|es|fr|de|it|nl|ja|ar)['"]` independentemente do nome da variável.
- Mantém allowlist explícita, restrita e documentada apenas para os 5 arquivos de infraestrutura legítima que precisam operar com códigos de idioma em fronteiras técnicas:
  1. `lib/core/l10n/resolvedor_idioma.dart` (catálogo canônico e mapeamento `pt` → `pt-BR`);
  2. `lib/core/services/epub_document_builder.dart` (seleção de família de fontes `NotoSansArabic`/`NotoSansJP` e `dir="rtl"` no XHTML);
  3. `lib/core/services/epub_packager_service.dart` (empacotamento seletivo de fontes `.ttf` e `page-progression-direction="rtl"`);
  4. `lib/core/services/protocol_parser.dart` (fallback em `'en'` e seleção de dicionário YAML);
  5. `lib/features/onboarding/views/tela_termos_de_uso.dart` (convenção de diretórios `arestaclimb.com`: raiz para `pt-BR`, subpasta `<codigo>/` para os demais 8 idiomas, fallback `'en'`).

### Decisão 4: Acabamento do Seletor Compacto na `TelaTermosDeUso`
- Preservar `Key('seletor_idioma_termos')` e o fluxo de seleção via `PopupMenuButton<String>` em `app/lib/features/onboarding/views/tela_termos_de_uso.dart`.
- Estilizar o acionador no `AppBar` como uma pílula compacta com fundo `0xFF1A1C1E`, borda sutil `Colors.white.withValues(alpha: 0.14)`, ícone `Icons.language`, sigla ISO em caixa alta e `Icons.keyboard_arrow_down_rounded` (alinhado visualmente ao card de `TelaConfiguracoes`), e exibir `Icons.check` no item ativo dentro do menu suspenso (sem bandeiras, sempre sigla ISO + nome autônimo).

### Decisão 5: Localização Nativa iOS (`InfoPlist.strings` nos 9 Idiomas) e Quotação OpenStep Estrita
- Criar os 9 diretórios `app/ios/Runner/<locale>.lproj/InfoPlist.strings` para `pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja` e `ar` (conforme Anexo Técnico PEA-0049 §3.5), cada um contendo traduções idiomáticas e precisas das 7 chaves:
  `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`, `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription` e `NSFaceIDUsageDescription`.
- Em `app/ios/Runner/Info.plist`:
  - Adicionar `<key>CFBundleLocalizations</key>` com os 9 locales (`pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`);
  - Alinhar os 7 valores fallback `*UsageDescription` do `Info.plist` raiz ao Inglês (coerente com `developmentRegion = en` no Xcode), evitando português residual em leitores estáticos da App Store.
- Em `app/ios/Runner.xcodeproj/project.pbxproj`:
  - Usar **aspas duplas OpenStep obrigatórias** para qualquer token contendo hífen (`name = "pt-BR"; path = "pt-BR.lproj/InfoPlist.strings";` em `PBXFileReference` e `"pt-BR",` em `knownRegions`), evitando erro `project file cannot be parsed` no Xcode (`build_ios.yml`);
  - Registrar `PBXBuildFile`, 9 `PBXFileReference`, `PBXVariantGroup` (`InfoPlist.strings`), entrada no `PBXGroup` (`Runner`), entrada no `PBXResourcesBuildPhase` (`Runner`) e `knownRegions` com os 9 locales + `Base`, todos com IDs hexadecimais únicos de 24 caracteres (`F14900...`).
- `app/test/architecture/ios_info_plist_l10n_test.dart` valida estritamente:
  1. `CFBundleLocalizations` nos 9 locales em `Info.plist`;
  2. Quotação OpenStep de `"pt-BR"` e `"pt-BR.lproj/InfoPlist.strings"`, unicidade de todos os IDs hexadecimais de 24 caracteres e integridade da cadeia completa `PBXFileReference -> PBXVariantGroup -> PBXGroup + PBXBuildFile -> PBXResourcesBuildPhase` e `knownRegions` em `project.pbxproj`;
  3. Validação linha a linha de todas as linhas úteis (não vazias e não comentários) dos 9 `InfoPlist.strings` com `^"([A-Za-z0-9_]+)"\s*=\s*"((?:[^"\\]|\\.)+)";$` e presença das 7 chaves obrigatórias sem duplicatas.

## Matriz de Integração Transversal

| Dimensão | Pontos Auditados no Repositório | Ação / Garantia |
|---|---|---|
| **Laudos EPUB 3 & PDF offline** | `EpubDocumentBuilder.gerarCss`, `EpubPackagerService`, `app/assets/fonts/NotoSans*.ttf` | CSS migrado para `border-inline-start`, `margin-block`/`margin-inline-start`/`margin-inline-end` e `text-align: start` sem `letter-spacing`; `content.opf` emite `<spine page-progression-direction="rtl">` para `ar`; fontes `NotoSans`, `NotoSansArabic` e `NotoSansJP` 100% preservadas; laudos antigos em disco não são alterados. |
| **Estabilidade Gráfica Android** | `app/lib/main.dart` (`ZoomPageTransitionsBuilder(allowSnapshotting: false)`), `IndexedStack` em `HomeScreen` | Nenhuma alteração na política de transições nem introdução de `BackdropFilter`. |
| **Testes de Widgets, Chaves e Overflow Real** | `Key('seletor_idioma_termos')`, `Key('dropdown_idioma_config')`, `Key('opcao_idioma_*')`, tema escuro de `FixalogApp` | Todas as chaves preservadas; `overflow_multilingue_test.dart` utiliza o mesmo `ThemeData` real de produção (`NotoSans`, `ElevatedButtonThemeData` com `minimumSize(double.infinity, 56)`, `InputDecorationTheme`) em `360×800` + `TextScaler.linear(1.3)` cobrindo `TelaTermosDeUso`, `IdentitySetupScreen` (Etapas 1 e 2), `TelaContaExclusaoAgendada`, `HomeScreen`/`NewProtocolScreen`, `HistoryScreen`, `WizardScreen`, `VisualizadorRelatorioScreen` e `TelaConfiguracoes` em `ar` (RTL), `de`, `ja`, `it` e `nl`. |
| **Pipeline iOS (Xcode / CI)** | `app/ios/Runner/Info.plist`, `app/ios/Runner.xcodeproj/project.pbxproj`, `*.lproj/InfoPlist.strings`, `.github/workflows/build_ios.yml` | `ios_info_plist_l10n_test.dart` valida OpenStep quoting (`"pt-BR"`), unicidade de IDs 24-hex, cadeia PBX completa, `CFBundleLocalizations` e sintaxe linha a linha dos 9 `InfoPlist.strings`. |
| **Harnesses de Caos e Smoke Pós-Build** | `app/test/caos/regressao_caminhos_test.dart`, `app/lib/core/smoke_ci/executor_jornada_smoke.dart` | Regressão de caos executada integralmente após ajustes de layout/RTL; `executor_jornada_smoke.dart` não exige alteração estrutural (`N/A` — jornada headless de SQLite/OIDC/EPUB), mas permanece 100% verde com `isolamento_smoke_ci_test.dart` e `executor_jornada_smoke_test.dart`. |
| **Escala / Complexidade anti-flaky** | Guardas arquiteturais de varredura estática em `app/lib/` e `app/ios/` | Determinísticos (zero `DateTime`, zero rede, zero sleeps) rodando em < 200 ms. |
