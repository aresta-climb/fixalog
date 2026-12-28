## ADDED Requirements

### Requirement: Flush Determinístico do Sentry e Modo de Campanha Contínua Diária
O `RegistroLogger` SHALL rastrear envios assíncronos pendentes ao Sentry via `aguardarEnviosSentryPendentes()`, o motor do Robô Caótico SHALL aguardar esse flush em modo Fail-Fast durante campanhas com report habilitado, e `.github/workflows/robo-caotico-diario.yml` SHALL executar diariamente por 15 minutos (`900s`) em modo contínuo, falhando o CI apenas em erro de infraestrutura, falha no envio ao Sentry ou número insuficiente de sessões.

#### Scenario: Crash encontrado no modo contínuo diário é enviado ao Sentry com flush sem falhar o CI
- **WHEN** a campanha diária de 15 minutos executa com `MODO_CAMPANHA_CONTINUA_CAOS=true` e `REPORTAR_SENTRY_CAOS=true` e encontra um crash inédito
- **THEN** o motor aguarda o flush determinístico em `RegistroLogger.aguardarEnviosSentryPendentes()`, persiste a receita `.json` e encerra sem falhar o job de CI (enquanto o modo de release de 5 minutos continua bloqueando o corte)

#### Scenario: Modo contínuo acionado sem Sentry falha imediatamente em Fail-Fast
- **WHEN** a campanha é executada com `MODO_CAMPANHA_CONTINUA_CAOS=true` e `REPORTAR_SENTRY_CAOS=false`
- **THEN** o teste falha imediatamente (`exit != 0`) para evitar descarte silencioso de crashes
