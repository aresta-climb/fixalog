# Design

## Context

Veja `proposal.md`. O `fixalog` segue a mesma arquitetura Flutter de `aresta_app`, com `RegistroLogger`, `MotorRoboCaotico` e `build_android.yml`/`build_ios.yml` com estágio `build_e_smoke` separado de `publicar`.

## Goals / Non-Goals

**Goals:**
- Garantir flush determinístico no `RegistroLogger` (`aguardarEnviosSentryPendentes()`) mantendo 100% de cobertura em `app/lib/`.
- Habilitar campanha diária contínua de 15 min do Robô Caótico, smoke pós-build condicional e auditoria incremental de Mutation Testing em Dart (6 módulos críticos + diff desde último SHA).

**Non-Goals:**
- Não alterar o bloqueio estrito do `release_new_app_version.yml` (5 min).
- Não introduzir novas dependências no `pubspec.yaml`.

## Decisions

1. **Rastreamento de envios Sentry em `RegistroLogger`**: armazenar futuros em `_enviosSentryPendentes` com remoção em `whenComplete` e expor `aguardarEnviosSentryPendentes()`, testado em `registro_logger_test.dart`.
2. **Reutilização dos sub-workflows de build/smoke**: adicionar input `salvar_artefatos_staging` (padrão `true`) em `build_android.yml` e `build_ios.yml`, chamado com `false` em `smoke-pos-build-recorrente.yml`.
3. **Auditor de Mutation Testing em `app/tool/auditor_mutacao.dart`**: espelha o design de `aresta_app` com os 6 módulos críticos de `fixalog` e resolução incremental sobre `app/lib/`.

## Risks / Trade-offs

- [Restauração de arquivo em disco durante mutação] → Sempre garantida via `try/finally` e restrita ao runner efêmero de CI (ou diretório temporário nos testes unitários).
