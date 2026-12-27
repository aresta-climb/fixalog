# Tasks

## 1. Remoção de `mocktail` das Dependências

- [x] 1.1 Remover `mocktail: ^1.0.5` de `app/pubspec.yaml`, executar `flutter pub get` em `app/` e verificar que `mocktail` não consta em `app/pubspec.yaml` nem em `app/pubspec.lock`.

## 2. Eliminação do Mock Mágico em `GenerationProgressDialog`

- [x] 2.1 Adicionar parâmetro opcional `estadoInicial` ao construtor de `GenerationNotifier` em `app/lib/features/pdf_generation/providers/generation_provider.dart`, cobrir em `app/test/features/pdf_generation/providers/generation_provider_test.dart` e substituir `_FakeGenerationNotifier` (`noSuchMethod`) em `app/test/features/pdf_generation/ui/generation_progress_dialog_test.dart` por instância real de `GenerationNotifier`, verificando `flutter test test/features/pdf_generation/providers/generation_provider_test.dart test/features/pdf_generation/ui/generation_progress_dialog_test.dart`.

## 3. Cobertura Comportamental e Observabilidade de `GenerationRecoveryService`

- [x] 3.1 Escrever testes comportamentais reais (Red-Green-Refactor, sem `skip:`) em `app/test/features/pdf_generation/services/generation_recovery_service_test.dart` cobrindo `markAsProcessing`, `wasInterrupted`, `getWorkspaceDir`, `garbageCollect` e reporte de erro de I/O, atualizar `app/lib/features/pdf_generation/services/generation_recovery_service.dart` substituindo `catch (_) {}` por reporte explícito via `RegistroLogger` (Sentry) e verificar `flutter test test/features/pdf_generation/services/generation_recovery_service_test.dart`.

## 4. Guarda Arquitetural Executável de Conformidade

- [x] 4.1 Criar `app/test/architecture/conformidade_testes_agents_test.dart` (com cabeçalho SPDX/MPL-2.0) validando ausência de `mocktail`/`mockito` no `pubspec.yaml`/`pubspec.lock` e imports, ausência de `extends Mock`/`with Mock`, ausência de `skip:` em `*_test.dart` e espelhamento 1:1 de `*_fake.dart` e `app/tool/`, verificando `flutter test test/architecture/`.

## 5. Validação Integral da Onda 1

- [x] 5.1 Executar `flutter analyze --fatal-infos --fatal-warnings` e `flutter test` completos em `app/` confirmando zero warnings, zero erros e 100% dos testes passando.

## Workflow follow-up

- Arquivar a mudança `onda-1-remover-mocks-magicos-e-guardrail` sincronizando `openspec/specs/qualidade-e-arquitetura-testes/spec.md`.
- Commitar com DCO (`git commit -s`), enviar a branch `refactor/onda-1-remover-mocks-magicos-e-guardrail` e abrir PR 1 contra `main`.
