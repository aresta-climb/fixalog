# Tasks

## 1. Flush Determinístico do Sentry e Robô Caótico Contínuo

- [x] 1.1 Adicionar `aguardarEnviosSentryPendentes()` em `app/lib/core/services/registro_logger.dart` com cobertura completa em `app/test/core/services/registro_logger_test.dart`
- [x] 1.2 Atualizar `MotorRoboCaotico` e `robo_caotico_exploratorio_test.dart` com flush determinístico, Fail-Fast, `GIT_SHA`/`GIT_COMMIT_DATA` e `MODO_CAMPANHA_CONTINUA_CAOS`, validados em `motor_robo_caotico_test.dart`, e criar `.github/workflows/robo-caotico-diario.yml` (15 min)

## 2. Smoke Pós-Build Recorrente Condicional

- [x] 2.1 Adicionar input `salvar_artefatos_staging` (padrão `true`) em `build_android.yml` e `build_ios.yml` e criar `.github/workflows/smoke-pos-build-recorrente.yml`

## 3. Mutation Testing Incremental em Dart

- [x] 3.1 Criar `app/tool/auditor_mutacao.dart` e `app/test/tool/auditor_mutacao_test.dart` em TDD (6 módulos críticos + `--base-sha` / `--arquivos-modificados`) e criar `.github/workflows/auditoria-mutacao-recorrente.yml`

## 4. Verificação Integral de Arquitetura, Lint e Cobertura

- [x] 4.1 Estender `app/test/architecture/pipeline_ci_android_test.dart` e validar `flutter analyze --fatal-infos --fatal-warnings` e suíte de testes sem regressões
