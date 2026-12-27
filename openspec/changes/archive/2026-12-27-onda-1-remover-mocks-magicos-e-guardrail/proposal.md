# Proposal

## Why

Uma auditoria completa no repositório `fixalog` identificou violações diretas aos Princípios III, IV, V e VIII do `AGENTS.md`: a dependência proibida `mocktail` ainda permanece em `app/pubspec.yaml` e `pubspec.lock`, o teste de `GenerationProgressDialog` utiliza um mock mágico via `noSuchMethod` sobre um `Notifier` interno do Riverpod (`_FakeGenerationNotifier`), o arquivo espelho `generation_recovery_service_test.dart` está inteiramente pulado com `skip:` enquanto `GenerationRecoveryService` já existe em produção (inclusive com `catch (_) {}` silencioso), e não há nenhum teste arquitetural impedindo a reintrodução desses antipadrões.

**Governança PEA — Dispensa Técnica:** Esta mudança trata-se exclusivamente de refatoração interna de qualidade de testes, observabilidade e guardas arquiteturais, sem alterar comportamento de produto ou contratos externos, estando dispensada de PEA conforme o Princípio XI do `AGENTS.md`. Esta é a **Onda 1 (PR 1 de 4)** do plano estruturado de conformidade da suíte de testes.

## What Changes

- Remoção definitiva da dependência `mocktail` de `app/pubspec.yaml` e atualização correspondente em `app/pubspec.lock`.
- Eliminação do mock mágico `_FakeGenerationNotifier` (`noSuchMethod`) em `app/test/features/pdf_generation/ui/generation_progress_dialog_test.dart`, substituindo-o por instância real de `GenerationNotifier` (suportando `estadoInicial` opcional no construtor).
- Implementação completa dos testes comportamentais reais em `app/test/features/pdf_generation/services/generation_recovery_service_test.dart` (removendo todos os `skip:` e `fail('Aguardando implementação')`) e correção do engolimento silencioso `catch (_) {}` em `app/lib/features/pdf_generation/services/generation_recovery_service.dart` para reportar falhas de I/O ao `RegistroLogger` (Sentry).
- Criação da guarda arquitetural executável `app/test/architecture/conformidade_testes_agents_test.dart` fiscalizando automaticamente em todo PR: ausência de `mocktail`/`mockito` em `pubspec.yaml`/`pubspec.lock` e imports de teste, proibição de `extends Mock`/`with Mock`, proibição de `skip:` em `*_test.dart`, e obrigatoriedade de espelhamento 1:1 para `*_fake.dart` -> `*_fake_test.dart` e `app/tool/` -> `app/test/tool/`.

## Capabilities

### New Capabilities
- `qualidade-e-arquitetura-testes`: Define as invariantes executáveis de conformidade da suíte de testes do Fixalog com os Princípios III, IV, V e VIII do `AGENTS.md` (proibição de bibliotecas de mock, proibição de testes pulados, espelhamento 1:1 de Fakes e ferramentas de release).

### Modified Capabilities

## Impact

- `app/pubspec.yaml` e `app/pubspec.lock`: remoção de `mocktail`.
- `app/lib/features/pdf_generation/providers/generation_provider.dart`: adição de parâmetro opcional `estadoInicial` em `GenerationNotifier`.
- `app/lib/features/pdf_generation/services/generation_recovery_service.dart`: remoção de `catch (_) {}` silencioso com reporte explícito via `RegistroLogger` (Sentry).
- `app/test/features/pdf_generation/ui/generation_progress_dialog_test.dart`, `app/test/features/pdf_generation/providers/generation_provider_test.dart`, `app/test/features/pdf_generation/services/generation_recovery_service_test.dart` e novo `app/test/architecture/conformidade_testes_agents_test.dart`.
