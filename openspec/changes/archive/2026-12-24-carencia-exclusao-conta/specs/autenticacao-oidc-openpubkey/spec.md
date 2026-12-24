# Autenticação OIDC e OpenPubkey — Delta PEA-0036

## ADDED Requirements

### Requirement: Portão Bloqueante de Carência de Exclusão de Conta (7 Dias) no Fixalog
Quando `exclusao_agendada_em` não for nulo em `public.perfis`, o sistema DEVE (MUST) reter o acesso em portão bloqueante raiz sob `Offstage`, fechar modais raiz (`popUntil`) e overlay do `BetterFeedback`, bloquear o botão voltar (`PopScope(canPop: false)`), exibir a data local com fraseamento "a partir de" em layout rolável flexível nos 7 idiomas e permitir cancelar ou sair preservando laudos e chaves ECDSA.

#### Scenario: Login ou reconciliação com conta em carência retém o app no portão bloqueante
- **WHEN** o usuário faz login via Google ou Apple (ou o aplicativo reconcilia a sessão no boot ou ao retornar ao primeiro plano) e `public.perfis` retorna `exclusao_agendada_em` preenchido
- **THEN** o sistema persiste `exclusao_agendada_em` UTC na sessão segura, fecha modais raiz abertos e eventual overlay de feedback, bloqueia o botão voltar do sistema e exibe a tela dedicada de conta agendada para exclusão com a data formatada "a partir de" no idioma ativo

#### Scenario: Cancelamento da exclusão dentro da carência restaura acesso ao Fixalog
- **WHEN** o usuário toca em "Cancelar exclusão e voltar ao app" na tela bloqueante e `POST /rest/v1/rpc/cancelar_exclusao_minha_conta` retorna HTTP `204`
- **THEN** o sistema remove `exclusao_agendada_em` da sessão persistida, libera o acesso à interface principal sem recriar chaves ECDSA, retoma o monitoramento da fila de sincronização de laudos pendentes e sincroniza `idioma_preferido` respeitando a interoperabilidade com o servidor

#### Scenario: Conta já purgada definitivamente (PT404 ou GET vazio em carência) bloqueia cancelamento mantendo saída ativa
- **WHEN** `cancelar_exclusao_minha_conta` retorna HTTP `404` com `code == "PT404"` ou a reconciliação recebe `GET /rest/v1/perfis` vazio (`[]`) enquanto `estaEmCarenciaExclusao == true`
- **THEN** o sistema não registra erro no Sentry, mantém o portão ativo informando que a conta já foi excluída definitivamente, desabilita o botão de cancelar exclusão e mantém o botão "Sair da conta" habilitado

#### Scenario: Sair da conta na tela bloqueante preserva laudos locais, chaves ECDSA e limpa onboarding
- **WHEN** o usuário toca em "Sair da conta" na tela bloqueante (inclusive durante cancelamento lento ou a partir do onboarding Etapa 2)
- **THEN** o sistema invalida respostas assíncronas anteriores via contador de geração, remove exclusivamente a sessão de nuvem, dispara `POST /auth/v1/logout?scope=local` de forma não bloqueante, redefine o formulário de onboarding para a Etapa 1 via providers reativos e preserva intactos os laudos locais no SQLite e as chaves ECDSA/certificado X.509

### Requirement: Reconciliação Fail-Closed, Renovação via Refresh Token e Proteção Anti-Corrida
No login, `GET /rest/v1/perfis` DEVE (MUST) operar em modo *fail-closed* aceitando qualquer `idioma_preferido` BCP-47 canônico. Na reconciliação, DEVE (MUST) coalescer chamadas, renovar JWT via `refresh_token`, ignorar `GET []` fora de carência, atualizar providers reativos em revogação com `logAviso`, descartar respostas tardias por geração/`userId` e validar HTTP 2xx no sync de perfil.

#### Scenario: Falha HTTP ou timestamp malformado em GET public.perfis aborta o login sem fallback silencioso
- **WHEN** o login OIDC conclui a troca do `id_token` no GoTrue, mas `GET /rest/v1/perfis` retorna erro HTTP `5xx` ou `exclusao_agendada_em` sem fuso horário explícito
- **THEN** o sistema registra o erro técnico na observabilidade e aborta o login sem persistir sessão local nem assumir ausência de carência

#### Scenario: Login aceita idioma preferido do ecossistema fora dos 7 idiomas do Fixalog
- **WHEN** `GET /rest/v1/perfis` retorna `idioma_preferido` válido no contrato canônico (`it`, `nl` ou `pt-BR`) que não integra a lista de 7 idiomas da interface do Fixalog
- **THEN** o parser *fail-closed* valida o código com `normalizarIdiomaPreferido` e conclui o login/reconciliação normalmente sem rejeitar a conta

#### Scenario: Sessão revogada remotamente encerra a sessão local e retorna ao onboarding sem erro no Sentry
- **WHEN** a reconciliação tenta renovar o JWT via `refresh_token` e o GoTrue responde com erro de revogação definitiva (`refresh_token_not_found`, `refresh_token_already_used`, `invalid_grant`, `session_not_found`, `user_not_found` ou `user_banned`)
- **THEN** o sistema registra apenas `logAviso` (sem acionar Sentry), remove exclusivamente a sessão na nuvem, atualiza imediatamente `hasIdentityProvider`, `sessaoOidcConfigProvider` e `IdentityFormViewModel` retirando o usuário da `HomeScreen` e preserva intactos os laudos locais e chaves ECDSA

#### Scenario: Logout ou troca de conta concorrente invalida resposta tardia de reconciliação ou cancelamento
- **WHEN** o usuário sai da Conta A ou autentica na Conta B enquanto uma reconciliação ou cancelamento lento da Conta A ainda está em andamento
- **THEN** quando a resposta tardia (`200`, `204` ou `PT404`) chega, o contador de geração e a verificação de `userId` descartam a mutação obsoleta impedindo que a Conta B seja desbloqueada ou marcada como excluída

#### Scenario: Erro HTTP não-2xx em sincronizarPerfilNoSupabase falha explicitamente e reconcilia em 403 de carência
- **WHEN** qualquer etapa HTTP de `sincronizarPerfilNoSupabase` retorna status `>= 300` (como `500` ou `403` `CONTA_EXCLUSAO_AGENDADA`)
- **THEN** o serviço lança `ExcecaoAutenticacaoOidc` com `ExcecaoComStatusHttp`, registra a falha no `RegistroLogger` (Sentry para HTTP/inesperado) e dispara reconciliação imediata em caso de `403` por carência

### Requirement: Sincronização de Idioma Preferido em `public.perfis`
O sistema DEVE (MUST) sincronizar `idioma_preferido` lendo antes a linha fresca de `public.perfis` para preservar nome, avatar e clube remotos, aplicando *debounce* com última-escrita-vence em seleção explícita. Sem preferência explícita local, DEVE (MUST) gravar apenas se `idioma_preferido` remoto for nulo (preservando `it`/`nl`/`es` de outros apps). NUNCA DEVE (MUST NOT) gravar em carência e DEVE (MUST) omitir o campo em edições de perfil.

#### Scenario: Alteração explícita de idioma sincroniza `idioma_preferido` preservando dados remotos mais recentes
- **WHEN** o usuário autenticado fora de carência altera o idioma do aplicativo nas configurações
- **THEN** após o *debounce*, o sistema lê a linha fresca de `public.perfis`, verifica que não há carência ativa e envia o upsert atualizando `idioma_preferido` sem sobrescrever nome, foto ou clube modificados em outro aplicativo

#### Scenario: Ausência de preferência explícita local preserva `idioma_preferido` configurado em outro aplicativo
- **WHEN** o usuário autentica ou reconcilia no Fixalog sem preferência explícita salva localmente (`config.idiomaPreferido == null`) e `public.perfis` já possui `idioma_preferido` preenchido (ex.: `it`, `nl` ou `es`)
- **THEN** o sistema não sobrescreve `public.perfis.idioma_preferido` com o fallback do sistema operacional e, caso o código remoto seja suportado pelo Fixalog, aplica-o localmente sem disparar escrita de volta

#### Scenario: Descoberta de carência na leitura fresca aborta escrita de idioma e ativa o portão
- **WHEN** a sincronização de idioma lê a linha fresca de `public.perfis` e encontra `exclusao_agendada_em` preenchido
- **THEN** o sistema aborta o upsert imediatamente e atualiza a sessão local para ativar o portão bloqueante
