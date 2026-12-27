# Tasks

## 1. Remoção de Hooks Estáticos Mutáveis de Teste em Produção

- [x] 1.1 Remover `executorSharePlus` e `executorOpenFilex` estáticos mutáveis de `app/lib/features/pdf_generation/views/visualizador_relatorio_screen.dart` (convertendo em delegação limpa via parâmetro opcional/injeção no construtor) e remover `executorPrintingRaster` estático mutável de `app/lib/features/media/services/media_compressor_service.dart` (substituindo por parâmetro opcional `fonteRaster` em `rasterizarPdfPadrao`), validando com `flutter test test/features/pdf_generation/views/visualizador_relatorio_screen_test.dart test/features/media/services/media_compressor_service_test.dart`.

## 2. Fatiamento de Mega-Testes (1 Teste por Comportamento)

- [x] 2.1 Fatiar os blocos multi-comportamento em `app/test/features/pdf_generation/views/visualizador_relatorio_screen_test.dart`, `app/test/features/media/services/media_compressor_service_test.dart`, `app/test/features/pdf_generation/providers/generation_provider_test.dart` e `app/test/fakes/sincronizador_nuvem_service_fake_test.dart` em casos focados (1 comportamento por `test`/`testWidgets`), verificando todos os 4 arquivos com `flutter test`.

## 3. Persistência Real SQLite `:memory:` nos Testes de Tela

- [x] 3.1 Substituir overrides nominais de `historyProvider`, `currentIdentityProvider` e `hasIdentityProvider` por `BancoDadosLocal.abrirEmMemoria()` com dados reais em `home_screen_test.dart`, `new_protocol_screen_test.dart`, `history_screen_test.dart`, `tela_configuracoes_test.dart`, `tela_termos_de_uso_test.dart`, `main_test.dart` e `overflow_multilingue_test.dart`, verificando todos esses testes.

## 4. Padronização Linguística PT-BR e Validação Integral

- [x] 4.1 Traduzir para PT-BR todos os títulos de `group`/`test` ainda em inglês nos arquivos de teste afetados e validar `flutter analyze --fatal-infos --fatal-warnings` e `flutter test` completos em `app/`.

## Workflow follow-up

- Arquivar a mudança `onda-3-desacoplar-hooks-fatiar-testes-e-ptbr` sincronizando `openspec/specs/qualidade-e-arquitetura-testes/spec.md`.
- Commitar com DCO (`git commit -s`), enviar a branch `refactor/onda-3-desacoplar-hooks-fatiar-testes-e-ptbr` e abrir PR 3 empilhada sobre a branch da Onda 2.
