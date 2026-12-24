# Sincronização em Nuvem de Laudos — Delta PEA-0036

## ADDED Requirements

### Requirement: Suspensão de Sincronização em Nuvem Durante Carência de Exclusão
Enquanto `sessao.estaEmCarenciaExclusao == true`, o `SincronizadorNuvemService` DEVE (MUST) suspender integralmente uploads automáticos (`sincronizarPendentes`, `enviarSubmissao`), publicação manual (`publicarEAguardarLiberacao`) e restauração remota (`restaurarRelatoriosDaConta`), sem chamadas HTTP nem solicitação de token do App Check, preservando os registros no SQLite local.

#### Scenario: Fila automática de upload e restauração são bloqueadas durante a carência
- **WHEN** existem laudos locais pendentes de sincronização ou uma restauração de conta é acionada enquanto `sessao.estaEmCarenciaExclusao` é `true`
- **THEN** o `SincronizadorNuvemService` aborta imediatamente retornando zero envios/restaurações sem efetuar requisições HTTP e preservando os laudos intactos no SQLite local

#### Scenario: Publicação manual de laudo é recusada sem chamadas HTTP durante a carência
- **WHEN** `publicarEAguardarLiberacao` é acionado enquanto a sessão está em carência de exclusão
- **THEN** o sistema não realiza requisições ao servidor de laudos e retorna imediatamente progresso em estado de falha/recusa explicando que a conta está agendada para exclusão
