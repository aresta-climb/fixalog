# Proposal

## Why

Atualmente o Robô Caótico e os Smoke Tests Pós-Build (Android KVM e iOS Simulator) do `fixalog` rodam somente durante o corte de release (`release_new_app_version.yml`), o envio ao Sentry na campanha caótica dependia de um atraso fixo de `500ms` sem flush determinístico no `RegistroLogger`, e o repositório ainda não contava com auditoria recorrente de Mutation Testing sobre seus módulos críticos e arquivos alterados.

## Governança PEA

- [x] **Dispensa PEA** — Melhoria interna de CI/CD, robustez do harness de testes e auditoria de qualidade, sem introdução de funcionalidade de produto voltada ao usuário final nem alteração de contratos em `aresta_api`.

## What Changes

- **Flush determinístico do Sentry e modo de campanha contínua no Robô Caótico**: adicionar `aguardarEnviosSentryPendentes()` em `RegistroLogger`, validar `Sentry.isEnabled` em modo Fail-Fast, propagar `GIT_SHA`/`GIT_COMMIT_DATA` e adicionar `MODO_CAMPANHA_CONTINUA_CAOS` para separar crashes reportados ao Sentry (não falham o CI diário) de falhas de infraestrutura/Sentry.
- **Workflow diário do Robô Caótico (15 min)**: executar campanha contínua diária de 900s em `ubuntu-latest` (mantendo 5 min estritos no release).
- **Workflow recorrente de Smoke Pós-Build (Android + iOS)**: executar sob cadência condicional (diária se houver commit novo na `main`, sem re-executar no mesmo SHA mesmo após falha, piso mínimo de 7 dias), reutilizando `build_android.yml` e `build_ios.yml` (`etapa: build_e_smoke`, com `salvar_artefatos_staging: false`).
- **Auditor de Mutation Testing em Dart + workflow condicional**: criar `app/tool/auditor_mutacao.dart` (com teste espelhado `app/test/tool/auditor_mutacao_test.dart`) avaliando os 6 módulos críticos + arquivos modificados desde a última execução concluída (`--base-sha`) com limiar mínimo de 80%.

## Capabilities

### New Capabilities
- `auditoria-mutacao-fixalog`: auditoria de Mutation Testing em Dart sobre módulos críticos e arquivos modificados desde a última execução concluída sob cadência condicional diária com piso semanal.

### Modified Capabilities
- `testes-caoticos-exploratorios`: garantir flush determinístico do Sentry em campanhas exploratórias e suportar modo contínuo diário de 15 minutos separando crashes reportados de falhas de infraestrutura/Sentry.
- `smoke-test-pos-build`: permitir execução recorrente sob cadência condicional (commit novo ou piso de 7 dias) reutilizando `build_e_smoke` sem retenção de staging de 90 dias.

## Impact

- `app/lib/core/services/registro_logger.dart`, `app/test/core/services/registro_logger_test.dart`
- `app/test/caos/motor_robo_caotico.dart`, `app/test/caos/motor_robo_caotico_test.dart`, `app/test/caos/robo_caotico_exploratorio_test.dart`
- `app/tool/auditor_mutacao.dart`, `app/test/tool/auditor_mutacao_test.dart`
- `.github/workflows/build_android.yml`, `.github/workflows/build_ios.yml`, `.github/workflows/robo-caotico-diario.yml`, `.github/workflows/smoke-pos-build-recorrente.yml`, `.github/workflows/auditoria-mutacao-recorrente.yml`
- `app/test/architecture/pipeline_ci_android_test.dart`
