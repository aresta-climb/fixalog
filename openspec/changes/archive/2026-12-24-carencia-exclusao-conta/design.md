# Design: Portão de Carência de Exclusão de Conta (7 Dias) e Idioma Preferido (`fixalog`)

## Context

O Fixalog compartilha o mesmo projeto Supabase (`auth.users` e `public.perfis`) com o Aresta Climb e o Aresta Editor Desktop, mantendo contratos sincronizados em `app/lib/core/contratos/{perfil,identidade_perfil,midia_perfil}.g.dart` (verificados byte a byte por `paridade_contratos_aresta_api_test.dart`). Na arquitetura atual do Fixalog:
- `AutenticacaoNuvemService` troca o `id_token` OIDC via `POST /auth/v1/token?grant_type=id_token`, lê `public.perfis`, grava `fixalog_sessao_nuvem_json` no `FlutterSecureStorage` e não persiste `refresh_token` nem `exclusao_agendada_em`.
- `_StartupRouter` em `app/lib/main.dart` roteia entre `TelaTermosDeUso`, `HomeScreen` e `IdentitySetupScreen`.
- `SincronizadorNuvemService` envia e restaura laudos `.epub` utilizando o JWT da sessão atual.

## Goals / Non-Goals

**Goals:**
- Garantir que qualquer conta em carência de exclusão (`exclusao_agendada_em != null`) fique retida no portão bloqueante raiz imediatamente após login ou reconciliação, sem perder laudos locais nem chaves ECDSA ao sair da conta.
- Garantir modo *fail-closed* na consulta de `public.perfis` no login, reconciliação segura com renovação de `refresh_token` em `401`, proteção contra corridas assíncronas (`_geracaoSessao`) e observabilidade rigorosa via `RegistroLogger` (Sentry para falhas técnicas, `logAviso` para offline/revogação).
- Bloquear todas as operações de rede em nuvem do `SincronizadorNuvemService` durante a carência.
- Sincronizar `idioma_preferido` em `public.perfis` nos 7 idiomas suportados pelo Fixalog (`pt`, `en`, `es`, `fr`, `de`, `ar`, `ja`) a partir da linha fresca do servidor, sem sobrescrever edições concorrentes e nunca escrevendo em carência.

**Non-Goals:**
- Não adicionar tela ou botão de solicitação de exclusão de conta dentro do Fixalog (conforme PEA-0036 §4).
- Não apagar banco SQLite de laudos/rascunhos locais nem o par de chaves ECDSA / certificado X.509 ao sair da conta ou ao detectar revogação remota.

## Decisions

### 1. Modularização de `AutenticacaoNuvemService`, `CoordenadorCarenciaExclusao` e Providers Reativos
Para manter os arquivos coesos, testáveis isoladamente e livres de monólitos (Princípio II):
- `SessaoUsuarioNuvem` recebe `refreshToken` (`String?`) e `exclusaoAgendadaEm` (`DateTime?` UTC) com getter `estaEmCarenciaExclusao => exclusaoAgendadaEm != null`. Na desserialização (`deMapa`), timestamps inválidos ou sem fuso explícito em `exclusao_agendada_em` falham explicitamente (lançando `FormatException` em vez de silenciar como `null`).
- `AutenticacaoNuvemService` mantém `ValueNotifier<SessaoUsuarioNuvem?> sessaoListenable`, `ValueNotifier<bool> contaJaExcluidaListenable` e um contador monotônico `_geracaoSessao` + verificação de `userId` que invalidam respostas tardias de reconciliação, refresh, cancelamento (`204` e `PT404`) e idioma sempre que `encerrarSessao()`, `cancelarExclusaoConta()`, `entrarComProvedorOidc()` ou `atualizarPerfilConta()` concluírem no meio de uma requisição em voo (evitando corrida Conta A -> Conta B).
- **Reatividade de Providers Riverpod:**
  - `hasIdentityProvider` e `sessaoOidcConfigProvider` registram ouvinte em `autenticacaoService.sessaoListenable` (removido em `ref.onDispose`) invalidando-se automaticamente quando o estado de autenticação mudar — garantindo saída imediata da `HomeScreen` tanto em logout manual quanto em **revogação remota** detectada por `reconciliarSessaoEPerfil`;
  - `IdentityFormViewModel` observa `_autenticacaoService.sessaoListenable` (removido em `dispose()`) e redefine `state = IdentityFormState()` sempre que a sessão transicionar para `null`, garantindo que `IdentitySetupScreen` (mantida sob `Offstage` durante bloqueio no onboarding) retorne à Etapa 1 limpa após **Sair da conta** ou revogação remota.
- Extraímos `CoordenadorCarenciaExclusao` (`app/lib/core/services/coordenador_carencia_exclusao.dart`) responsável pelas chamadas HTTP da PEA-0036:
  - Consulta *fail-closed* de `GET $rotaConsultarPerfis?user_id=eq.<id>&select=autor_id_publico,autor_nome_publico,avatar_url,clube_associacao,exclusao_agendada_em,idioma_preferido` com parsing rigoroso de timestamp ISO-8601 com fuso explícito (`Z` ou `±HH:MM`) e validação de `idioma_preferido` exclusivamente por `normalizarIdiomaPreferido` de `identidade_perfil.g.dart` (`^[a-z]{2}(-[A-Za-z0-9]{2,8})?$`), **nunca** por `ResolvedorIdioma.ehSuportado`, garantindo interoperabilidade total com usuários que utilizam `it`, `nl` ou subtags BCP-47 (`pt-BR`) no Aresta Climb;
  - Distinção estrita de `GET []`: na reconciliação, lista vazia `[]` **somente** ativa `contaJaExcluidaListenable = true` quando `sessaoAtual.estaEmCarenciaExclusao == true`; para contas fora de carência (como usuário recém-autenticado na Etapa 1 do onboarding antes de gravar `public.perfis`), `GET []` preserva a sessão ativa sem marcar exclusão;
  - Renovação de sessão via `POST $rotaTrocarTokenAuth?grant_type=refresh_token` com classificação canônica de códigos de revogação (`refresh_token_not_found`, `refresh_token_already_used`, `invalid_grant`, `session_not_found`, `user_not_found`, `user_banned`);
  - Cancelamento via `POST $rotaCancelarExclusaoMinhaConta` com guarda `geracaoInicial`/`userIdInicial`, retry único após `401` passando pela mesma função de classificação (`204`, `PT404`, `PGRST202`/`5xx` -> Sentry, offline -> `logAviso`, inesperado -> Sentry);
  - Revogação local não bloqueante `POST $rotaEncerrarSessaoAuth?scope=local` ao sair da conta (`401`/`403`/offline -> `logAviso`; `5xx`/inesperado -> Sentry);
  - Leitura fresca + upsert condicional de `idioma_preferido` (sempre registrando erros no `RegistroLogger`, nunca `catch (_) {}`).
- Em `sincronizarPerfilNoSupabase`: validar `statusCode` 2xx em **todas as 4 etapas HTTP** (`_upsertLinhaPerfisPostgrest`, `DELETE` mídia R2, `PUT` avatar R2 e `PUT /auth/v1/user`), lançando `ExcecaoAutenticacaoOidc` (que implementa `ExcecaoComStatusHttp`) em qualquer status `>= 300`, eliminando o `catch (_) {}` legado (Princípios VII e VIII) com logging explícito via `RegistroLogger` (`logAviso` em rede/timeout, `logError` em HTTP/erro inesperado), acionando reconciliação imediata caso receba HTTP `403` por conta em carência (`42501` / `CONTA_EXCLUSAO_AGENDADA`), bloqueando escrita se `sessao.estaEmCarenciaExclusao`, e enviando `idiomaPreferido` apenas na criação inicial do perfil (omitindo em edições posteriores).

### 2. Sincronização de Idioma (`SincronizadorIdiomaPerfil`) e Interoperabilidade 9 vs 7 Idiomas
- Criar `SincronizadorIdiomaPerfil` (`app/lib/core/services/sincronizador_idioma_perfil.dart`) com debounce configurável (padrão `500ms`) e política última-escrita-vence conectado ao `idiomaAtivoProvider` / `ControladorIdiomaAtivo`.
- Política de interoperabilidade entre os 9 idiomas do ecossistema (`aresta_app`) e os 7 idiomas do Fixalog (`pt`, `en`, `es`, `fr`, `de`, `ar`, `ja`):
  - **Preferência explícita local (`selecionarIdioma` ou `config.idiomaPreferido != null`):** aplica última-escrita-vence — lê a linha fresca de `public.perfis`; se `exclusao_agendada_em != null`, aborta a escrita e ativa o portão local; se `idioma_preferido` diferir do local, executa upsert preservando nome, foto e clube vindos do servidor.
  - **Sem preferência explícita local (`config.idiomaPreferido == null`, ex.: fallback `'en'` do SO):** no login, reconciliação ou pós-cancelamento, **somente** escreve o idioma resolvido local se `linhaFresca.idiomaPreferido == null`. Se o servidor já possuir `idioma_preferido` (ex.: `it`, `nl`, `es`, `pt-BR`), nunca sobrescreve o valor remoto; e se o código remoto for suportado diretamente pelo Fixalog (`ResolvedorIdioma.ehSuportado`), aplica-o localmente no `ControladorIdiomaAtivo` sem disparar escrita de volta.

### 3. Guarda no `SincronizadorNuvemService` e Retomada Pós-Cancelamento
- Em `sincronizarPendentes()`, `_executarEnvioSubmissao()`, `publicarEAguardarLiberacao()` e `restaurarRelatoriosDaConta()`: ao obter `sessao`, se `sessao.estaEmCarenciaExclusao` for `true`, abortar imediatamente sem disparar chamadas HTTP nem solicitar token do App Check (em `publicarEAguardarLiberacao`, emitir `EtapaPublicacaoLaudo.rejeitadoOuFalha` com mensagem informativa).
- Ao concluir `cancelarExclusaoConta()` (`204`), disparar `unawaited(agendadorSincronizacaoBackground.iniciarMonitoramento())` para que laudos pendentes na fila local retomem sincronização imediatamente mesmo se o backoff anterior tiver se esgotado enquanto a `HomeScreen` esteve sob `Offstage`.

### 4. Portão Bloqueante Raiz e UI Multilíngue (7 idiomas)
- Adicionar `navigatorKey` no `MaterialApp` do `FixalogApp` (`app/lib/main.dart`) e montar `PortaoContaExclusaoAgendada` envolvendo o conteúdo pós-termos de `_StartupRouter`.
- `PortaoContaExclusaoAgendada` (`app/lib/core/widgets/portao_conta_exclusao_agendada.dart`):
  - Escuta `sessaoListenable` do `AutenticacaoNuvemService` e inicializa o cache da sessão persistida no boot (`carregarSessaoInicial` + reconciliação assíncrona se autenticado);
  - Envolve `child` em `Stack(fit: StackFit.expand)` com `Offstage` + `TickerMode` + `ExcludeFocus` + `ExcludeSemantics` + `AbsorbPointer` para preservar o estado de `HomeScreen`/`IdentitySetupScreen` sem `dispose` durante bloqueio temporário;
  - Na transição para carência, fecha modais raiz com `navigatorKey?.currentState?.popUntil((r) => r.isFirst)` **e** fecha com segurança o overlay do `BetterFeedback` (que envolve o `MaterialApp` externamente em `main.dart:185`), impedindo que a folha de feedback permaneça sobreposta ao portão;
  - Bloqueia o botão voltar nativo com `PopScope(canPop: false)`;
  - Reconcilia automaticamente em `AppLifecycleState.resumed` respeitando intervalo mínimo configurável (padrão 15s) com relógio injetável e logging observável (`logAviso` offline, `logError` em falha técnica).
- `ContaExclusaoAgendadaViewModel` (`app/lib/features/identity/viewmodels/conta_exclusao_agendada_view_model.dart`) + `TelaContaExclusaoAgendada` (`app/lib/features/identity/views/tela_conta_exclusao_agendada.dart`) + `formatador_data_exclusao.dart` (`app/lib/core/utils/formatador_data_exclusao.dart`):
  - Mantém `_cancelando` e `_saindo` independentes para que **Sair da conta** permaneça sempre acionável mesmo durante um cancelamento lento;
  - Ao sair da conta, limpa apenas a sessão na nuvem (preservando laudos SQLite e chaves ECDSA); os providers reativos (`hasIdentityProvider`, `sessaoOidcConfigProvider`, `identityFormViewModelProvider`) atualizam automaticamente a interface para o onboarding limpo (Etapa 1);
  - Utiliza layout rolável (`SingleChildScrollView`) e botões com altura flexível (`ConstrainedBox(constraints: BoxConstraints(minHeight: 56))`, sem `SizedBox(height: 56)` fixo), garantindo ausência de overflow mesmo considerando o `textScaler * 1.25` aplicado globalmente em `MaterialApp.builder` (`1.5x` nos testes = `1.875x` efetivo) em `320x568` para `pt`, `de` e `ar` RTL;
  - Formata a data local usando `intl` (`DateFormat.yMMMMd(locale).add_Hm()`) e chaves ARB localizadas nos 7 idiomas (`pt`, `en`, `es`, `fr`, `de`, `ar` RTL, `ja`) com fraseamento explícito **"a partir de"**;
  - Em `PT404` ou `GET []` (quando `estaEmCarenciaExclusao == true`), exibe mensagem informando que a conta já foi excluída definitivamente, desabilita o botão de cancelar e mantém **Sair da conta** ativo.

### 5. Compatibilidade com Robô Caótico e Smoke Test CI
- **Robô Caótico (`app/test/caos/fabrica_dataset_caos.dart`):** substituir a instanciação de `AutenticacaoNuvemService` real em `AmbienteAppCaos.montarApp` por `AutenticacaoNuvemServiceFake` pré-populado com a sessão de caos (operando 100% em memória), impedindo que a reconciliação de boot de `PortaoContaExclusaoAgendada` ou a seleção de idioma (`regressao_navegacao_abas_idioma_seed_1.json`) disparem requisições HTTP contra `_TestHttpClient` (HTTP 400 -> `logError` -> falha do `MotorRoboCaotico`).
- **Smoke Test CI (`main_smoke_ci.dart` e `ServidorSmokeCi`):**
  - Em `app/lib/core/smoke_ci/main_smoke_ci.dart`, atribuir `AutenticacaoNuvemService.urlSupabaseAtiva = config.uriBase.toString()` **antes** de montar `FixalogApp`, garantindo que qualquer reconciliação de boot aponte para o loopback local;
  - Em `app/tool/release_tools/servidor_smoke_ci.dart` (e `servidor_smoke_ci_test.dart`), emitir `refresh_token` em `POST /auth/v1/token`, suportar `grant_type=refresh_token`, incluir `exclusao_agendada_em` e `idioma_preferido` em `GET /rest/v1/perfis` (persistindo `idioma_preferido` no `POST`), responder `204` em `POST /auth/v1/logout` e implementar `POST /rest/v1/rpc/cancelar_exclusao_minha_conta`.

## Risks / Trade-offs

- **Risco:** Sessão legada salva no `FlutterSecureStorage` antes desta mudança não contém `refresh_token`.
  - **Mitigação:** `refreshToken` é opcional (`String?`); se `GET /rest/v1/perfis` retornar `200`, reconcilia normalmente; se retornar `401` sem `refresh_token`, trata como sessão expirada de forma explícita sem falhar silenciosamente.
- **Risco:** Corrida entre reconciliação/cancelamento em voo e troca de conta (Conta A -> Sair -> Conta B).
  - **Mitigação:** `_geracaoSessao` monotônico e verificação de `userIdInicial` em reconciliação, idioma e `cancelarExclusaoConta` descartam resultados obsoletos antes de gravar no `FlutterSecureStorage`, atualizar `contaJaExcluidaListenable` ou disparar sincronização.
- **Risco:** Bloqueio de testes de widget existentes e do Robô Caótico que montam `FixalogApp` sob `TestWidgetsFlutterBinding` sem servidor HTTP.
  - **Mitigação:** `AmbienteAppCaos.montarApp` passa a usar `AutenticacaoNuvemServiceFake` em memória, `reconciliarSessaoEPerfil` no fake é determinístico sem I/O de rede e `PortaoContaExclusaoAgendada` expõe `reconciliarAutomaticamente` (padrão `true`).
