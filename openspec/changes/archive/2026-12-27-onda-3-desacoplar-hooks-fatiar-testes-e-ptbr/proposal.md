# Proposal

## Why

Com os mocks mágicos e Fakes ad-hoc eliminados nas Ondas 1 e 2, ainda permanecem violações aos Princípios I, III, IV e V do `AGENTS.md`: hooks estáticos mutáveis globais em código de produção usados exclusivamente para forçar cobertura (`VisualizadorRelatorioScreen.executorSharePlus`/`executorOpenFilex` e `MediaCompressorService.executorPrintingRaster`), mega-testes de 160–213 linhas empilhando 4 a 6 comportamentos não relacionados no mesmo bloco `test`/`testWidgets`, testes de tela que sobrescrevem diretamente `historyProvider`/`currentIdentityProvider`/`hasIdentityProvider` em vez de exercitar `BancoDadosLocal.abrirEmMemoria()`, e 14 arquivos de teste com descrições de `group`/`test` ainda em inglês.

**Governança PEA — Dispensa Técnica:** Esta mudança trata-se exclusivamente de refatoração interna de qualidade de testes, desacoplamento de hooks de produção e padronização linguística PT-BR, sem alterar comportamento de produto ou contratos externos, estando dispensada de PEA conforme o Princípio XI do `AGENTS.md`. Esta é a **Onda 3 (PR 3 de 4)** do plano estruturado de conformidade da suíte de testes.

## What Changes

- Remoção dos hooks estáticos mutáveis globais `VisualizadorRelatorioScreen.executorSharePlus`, `VisualizadorRelatorioScreen.executorOpenFilex` e `MediaCompressorService.executorPrintingRaster`, substituindo-os por injeção limpa via construtor/parâmetro opcional (eliminando chamadas diretas a `*Padrao` nos testes que serviam apenas para cobertura artificial).
- Fatiamento dos mega-testes em blocos focados de um comportamento por teste (`visualizador_relatorio_screen_test.dart`, `media_compressor_service_test.dart`, `generation_provider_test.dart` e `sincronizador_nuvem_service_fake_test.dart`).
- Substituição de overrides diretos de `historyProvider`, `currentIdentityProvider` e `hasIdentityProvider` por instâncias reais de `BancoDadosLocal.abrirEmMemoria()` com registros persistidos em `home_screen_test.dart`, `new_protocol_screen_test.dart`, `history_screen_test.dart`, `tela_configuracoes_test.dart`, `tela_termos_de_uso_test.dart` e `main_test.dart`.
- Tradução para português brasileiro (PT-BR) de todos os títulos de `group`/`test` ainda em inglês em 14 arquivos de teste.

## Capabilities

### New Capabilities

### Modified Capabilities
- `qualidade-e-arquitetura-testes`: Adiciona requisitos sobre eliminação de hooks estáticos mutáveis de teste em código de produção, testes comportamentais focados com persistência SQLite `:memory:` real e descrições em português brasileiro.

## Impact

- `app/lib/features/pdf_generation/views/visualizador_relatorio_screen.dart` e `app/lib/features/media/services/media_compressor_service.dart`.
- `app/test/features/pdf_generation/views/visualizador_relatorio_screen_test.dart`, `app/test/features/media/services/media_compressor_service_test.dart`, `app/test/features/pdf_generation/providers/generation_provider_test.dart`, `app/test/fakes/sincronizador_nuvem_service_fake_test.dart`.
- `app/test/features/home/views/{home_screen_test,new_protocol_screen_test,history_screen_test}.dart`, `app/test/features/settings/views/tela_configuracoes_test.dart`, `app/test/features/onboarding/views/tela_termos_de_uso_test.dart`, `app/test/main_test.dart`, `app/test/core/l10n/overflow_multilingue_test.dart` e demais arquivos com títulos de `group`/`test` em inglês.
