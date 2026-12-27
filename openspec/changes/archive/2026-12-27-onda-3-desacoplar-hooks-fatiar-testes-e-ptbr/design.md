# Design

## Context

Veja `proposal.md` para a motivação completa. Na Onda 3 atacamos quatro débitos estruturais identificados na auditoria do repositório: (1) hooks estáticos mutáveis em produção, (2) mega-testes multi-comportamento, (3) overrides artificiais de providers de dados Riverpod em telas, e (4) descrições de testes ainda em inglês.

## Goals / Non-Goals

**Goals:**
- Remover `VisualizadorRelatorioScreen.executorSharePlus`, `VisualizadorRelatorioScreen.executorOpenFilex` e `MediaCompressorService.executorPrintingRaster`, substituindo por injeção limpa via construtor/parâmetro opcional sem estado estático global.
- Fatiar os 4 mega-testes (`visualizador_relatorio_screen_test.dart`, `media_compressor_service_test.dart`, `generation_provider_test.dart`, `sincronizador_nuvem_service_fake_test.dart`) em testes individuais focados (1 comportamento por bloco).
- Migrar overrides nominais de `historyProvider`, `currentIdentityProvider` e `hasIdentityProvider` para `BancoDadosLocal.abrirEmMemoria()` real em todos os testes de tela afetados.
- Traduzir para PT-BR todos os títulos de `group`/`test` remanescentes em inglês.

**Non-Goals:**
- Renomeação em massa de nomes de arquivos `.dart` legados em inglês em `app/lib/` (o que causaria churn alto sem ganho funcional).
- Alteração de workflows do GitHub Actions ou testes Python de `verify_signature.py` (escopo da **Onda 4**).

## Decisions

### 1. Remoção de estáticas mutáveis `executor*` em `VisualizadorRelatorioScreen` e `MediaCompressorService`
- `VisualizadorRelatorioScreen` já recebe `compartilharArquivosProxy`, `abrirArquivoProxy` e `webViewBuilder` no construtor. Basta fazer `compartilharPadrao` e `abrirArquivoPadrao` delegarem diretamente para `SharePlus.instance.share` e `OpenFilex.open` (com parâmetro opcional apenas quando injetado, sem campo `static` mutável!) e testar o widget pela sua interface real de callbacks injetados.
- Em `MediaCompressorService.rasterizarPdfPadrao`, trocar o campo `static executorPrintingRaster` por parâmetro opcional `Stream<PdfRaster> Function(Uint8List pdfBytes, {double dpi})? fonteRaster` (default `Printing.raster`), mantendo 100% de cobertura sem nenhum estado estático global mutável!

### 2. SQLite `:memory:` nos testes de tela
- Em `home_screen_test.dart`, `new_protocol_screen_test.dart`, `history_screen_test.dart`, `tela_configuracoes_test.dart`, `tela_termos_de_uso_test.dart`, `main_test.dart` e `overflow_multilingue_test.dart`, substituir overrides nominais de `historyProvider`/`currentIdentityProvider`/`hasIdentityProvider` por `bancoDadosLocalProvider.overrideWithValue(banco)` com registros reais inseridos em `BancoDadosLocal.abrirEmMemoria()` dentro de `tester.runAsync`.
- Nos 2 testes que verificam especificamente renderização de erro assíncrono (`AsyncError` em `main_test.dart` e `history_screen_test.dart`), fechar o banco ou provocar erro real do `Future`/`Stream` mantendo o cenário de erro coberto.

## Risks / Trade-offs

- **Assincronia do SQLite FFI dentro de `testWidgets` (`FakeAsync`)** → Mitigação: sempre abrir/popular/fechar `BancoDadosLocal.abrirEmMemoria()` dentro de `tester.runAsync` e aguardar 1 ciclo curto (`tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)))` + `tester.pumpAndSettle()`) após montar telas que consultam `FutureProvider`/`StreamProvider` sobre SQLite.
