# Proposal

## Why

A **PEA-0049** aprovada (`aresta_api/peas/PEA-0049-internacionalizacao-fixalog-9-idiomas-slang.md`) unifica o **Fixalog** no mesmo padrão global de **9 idiomas** consolidado no `aresta_app` (`pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`) sobre o motor compilado **`slang`**. Esta **Fatia 1 (PR 2 da PEA-0049)** entrega a fundação completa de tradução, resolução de idiomas, protocolos YAML e geração de laudos nos 9 idiomas, removendo integralmente `flutter gen-l10n` (`.arb`), eliminando os ~70 desvios manuais `ehPt`, textos literais presos em português/inglês (em telas, ViewModels, `GenerationNotifier`, `EpubDocumentBuilder`, `EpubPackagerService` e `SeletorTrechoVideoDialog`) e o hack `en_US` de ambiente de teste do código de produção. *(A Fatia 2 — PR 3 — cobrirá a remoção global de `letterSpacing > 0`, migração RTL `*Directional`, refinamento do seletor nos Termos de Uso, `InfoPlist.strings` iOS e guardas arquiteturais complementares.)*

## What Changes

- Sincronizar o submódulo `aresta_api` para `origin/main` (PEA-0049) e importar `lib/core/contratos/idiomas_oficiais.g.dart` com verificação byte a byte em `paridade_contratos_aresta_api_test.dart`, eliminando duplicação manual do catálogo de 9 idiomas.
- Sincronizar o submódulo `app/legal/repo` com o PR 1 (`arestaclimb.com#33`, contendo `it/` e `nl/` do Fixalog), registrar os novos assets em `app/pubspec.yaml` e executar `ferramentas/atualizador_legal` para atualizar `versao_legal.g.dart` (`kHashesLegais`) sem incrementar `kVersaoLegal`.
- **BREAKING (motor interno de l10n):** Substituir integralmente `flutter gen-l10n` (`app/l10n.yaml`, `app/lib/core/l10n/arb/*.arb`, `app/lib/core/l10n/generated/app_localizations*.dart`) por **`slang` + `slang_flutter`** (`app/slang.yaml` com `base_locale: pt-BR`, `namespaces: true`, `lazy: false`, diretório `i18n/pt-BR/`) em módulos `.i18n.yaml` por domínio nos **9 idiomas**, com `PluralResolver` explícito para `'pt'` + plurais CLDR nativos (6 formas no Árabe) e instâncias `Translations` pré-cacheadas para acesso síncrono $O(1)$ sem `BuildContext`.
- Atualizar `ResolvedorIdioma` e `ControladorIdiomaAtivo` (`app/lib/core/l10n/resolvedor_idioma.dart`) para os 9 idiomas (consumindo `idiomasOficiaisAresta`), com negociação hierárquica BCP 47 compatível com valores persistidos no SQLite (`'pt'`..`'nl'`) e interoperabilidade de perfil remoto (`SincronizadorIdiomaPerfil` / `AutenticacaoNuvemService`), **removendo o hack `ehLocalePadraoRunnerTeste` (`en_US`) do código de produção**.
- Corrigir `GenerationNotifier` (`generation_provider.dart`) para resolver o idioma efetivo do laudo EPUB 3 / PDF a partir de `idiomaAtivoProvider` / `ResolvedorIdioma.resolver` (nunca fazendo fallback para `'pt-BR'` quando `idiomaPreferido == null`, garantindo embutimento de `NotoSansArabic`/`NotoSansJP` e `dir="rtl"` no primeiro acesso) e localizar todas as mensagens `GenerationState.status`.
- Migrar todas as bibliotecas/telas consumidoras para `slang`, eliminando os **~70 desvios `ehPt`** e todos os textos literais presos em português/inglês em `EpubDocumentBuilder`, `EpubPackagerService` (`OEBPS/nav.xhtml`), `VisualizadorRelatorioScreen` (incluindo `_buildModalProgressoUpload`), `HistoryScreen`, `IdentityFormViewModel`, `IdentitySetupScreen` (rótulos localizados para opções de clube), `SeletorTrechoVideoDialog`, `WizardScreen`, `main.dart` e `BetterFeedback` (delegate localizado para `it`/`nl`).
- Integrar `RegistroLogger.instancia.logError` (com `StackTrace`) em `TelaTermosDeUso` (falhas de leitura de documento legal) e `ProtocolParser` (falhas inesperadas ao carregar dicionários oficiais dos 5 protocolos).
- Adicionar os **10 novos dicionários YAML de protocolos** em `app/assets/protocols/i18n/{it,nl}/` (45 dicionários preservando 100% dos IDs canônicos em inglês) e normalizar tags BCP 47 em todos os pontos de entrada de `ProtocolParser` (`garantirTraducoesCarregadas`, `obterTraducoesLocais` e `fromYaml`).
- Expandir `app/test/architecture/l10n_parity_test.dart` para validar os 9 idiomas em `slang` (chaves, placeholders, zero strings vazias, zero chaves órfãs sem uso em `app/lib/`), 45 dicionários de protocolos YAML e 18 documentos legais com aviso de prevalência `pt-BR`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `internacionalizacao-app`: expandir de 7 para 9 idiomas oficiais (`pt`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`), adotar motor compilado `slang` (`base_locale: pt-BR`) sem desvios inline por idioma, textos literais vazando ou hacks de teste em produção, resolver idioma efetivo nos laudos EPUB 3 / PDF mesmo sem preferência salva no SQLite, estender os 5 protocolos YAML para `it` e `nl` (45 dicionários) mantendo IDs canônicos em inglês e fontes Noto Sans embarcadas e reportar falhas de leitura ao Sentry.

## Impact

- `app/pubspec.yaml`, `app/slang.yaml`, `app/lib/core/contratos/idiomas_oficiais.g.dart`, `app/lib/core/constantes/versao_legal.g.dart`.
- `app/lib/core/l10n/` (remoção de `arb/` e `app_localizations*.dart`; novos `i18n/<locale>/*.i18n.yaml` + `generated/strings*.g.dart`; refatoração de `resolvedor_idioma.dart` + delegate de `BetterFeedback`).
- `app/assets/protocols/i18n/{it,nl}/*.yaml` (10 arquivos novos) e `app/lib/core/services/protocol_parser.dart`.
- `app/lib/core/services/{epub_document_builder,epub_packager_service,construtor_arvore_relatorio,autenticacao_nuvem_service}.dart`, `app/lib/features/pdf_generation/{providers/generation_provider,ui/generation_progress_dialog,views/visualizador_relatorio_screen}.dart`, `app/lib/features/media/widgets/seletor_trecho_video_dialog.dart`, `app/lib/features/{home,identity,onboarding,settings,wizard,feedback}/` e `app/lib/main.dart`, além dos testes espelhados em `app/test/` e `app/integration_test/`.
- Depende do merge prévio do PR 1 (`aresta-climb/arestaclimb.com#33`); será aberto como **Draft PR** até a integração do `#33` na `main`.
