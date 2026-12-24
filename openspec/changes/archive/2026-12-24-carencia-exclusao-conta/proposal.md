# Proposal: Portão de Carência de Exclusão de Conta (7 Dias) e Idioma Preferido (`fixalog`)

## Why

A **PEA-0036** instituiu a carência reversível de 7 dias para exclusão definitiva da conta unificada do ecossistema Aresta Climb (`public.perfis.exclusao_agendada_em`), exigindo que **todos os aplicativos clientes** bloqueiem o uso autenticado enquanto a conta estiver agendada para exclusão e sincronizem o idioma preferido (`public.perfis.idioma_preferido`) para o e-mail final de confirmação. Sem o portão bloqueante no Fixalog, um usuário que agendou exclusão no Aresta Climb poderia continuar sincronizando laudos ou operando autenticado no Fixalog, além de o idioma escolhido no Fixalog não ficar sincronizado para a comunicação final.

## What Changes

- **Contratos Canônicos (`aresta_api`):** sincronizar `app/lib/core/contratos/{perfil,identidade_perfil,midia_perfil}.g.dart` com a versão PEA-0036 de `aresta_api` (adicionando `exclusao_agendada_em`, `idioma_preferido`, `rotaCancelarExclusaoMinhaConta`, `rotaEncerrarSessaoAuth` e removendo `rotaExcluirMinhaConta`).
- **Sessão, Reconciliação *Fail-Closed*, Cancelamento, Providers Reativos e Logout (`AutenticacaoNuvemService`):**
  - Estender `CredencialOidcBruta` e `SessaoUsuarioNuvem` com `refreshToken` e `exclusaoAgendadaEm` (UTC), persistidos no `FlutterSecureStorage`, com notificadores reativos (`sessaoListenable`, `contaJaExcluidaListenable`) e proteção anti-corrida por contador de geração (`_geracaoSessao` + `userId`) em reconciliação, cancelamento e sincronização de idioma;
  - Tornar `hasIdentityProvider`, `sessaoOidcConfigProvider` e `identityFormViewModelProvider` reativos a `sessaoListenable`, limpando o estado do formulário de onboarding sempre que a sessão transicionar para `null` (logout manual ou revogação remota);
  - Tornar `GET /rest/v1/perfis` *fail-closed* no login (`trocarIdTokenNoSupabase`) selecionando `exclusao_agendada_em,idioma_preferido` (validando `idioma_preferido` com `normalizarIdiomaPreferido` de `identidade_perfil.g.dart` para aceitar todos os 9 idiomas e subtags BCP-47 do ecossistema) e adicionar `reconciliarSessaoEPerfil` coalescido com renovação via `refresh_token` em `401`, detecção de sessão revogada (`logAviso` sem Sentry) e detecção de conta já purgada (`GET []` **somente** quando já em carência, preservando o onboarding Etapa 1);
  - Validar respostas HTTP 2xx em todas as 4 etapas de `sincronizarPerfilNoSupabase` (eliminando `catch (_) {}` e descartes silenciosos de `>= 300`, lançando `ExcecaoAutenticacaoOidc` com `ExcecaoComStatusHttp` e acionando reconciliação em `403` de carência);
  - Implementar `cancelarExclusaoConta()` (`POST /rest/v1/rpc/cancelar_exclusao_minha_conta`) com classificação de `204`, `PT404`, `PGRST202`/`5xx` (Sentry), `401` (retry único reclassificado), sessão revogada e offline, retomando `AgendadorSincronizacaoBackground.iniciarMonitoramento()` após `204`;
  - Atualizar `encerrarSessao()` para disparar `POST /auth/v1/logout?scope=local` de forma não bloqueante e apagar **exclusivamente** o JSON de sessão na nuvem, preservando intactos os laudos locais no SQLite e as chaves criptográficas ECDSA + certificado X.509;
  - Sincronizar `idioma_preferido` em `public.perfis` a partir da linha fresca do servidor: sem preferência explícita local (`config.idiomaPreferido == null`), só gravar se `linhaFresca.idiomaPreferido == null` (preservando `it`/`nl`/`es` configurados em outros apps e adotando localmente se compatível com os 7 idiomas do Fixalog); com seleção explícita (`selecionarIdioma` ou `config.idiomaPreferido != null`), aplicar debounce e última-escrita-vence, nunca escrevendo em carência e omitindo `idioma_preferido` em edições normais de perfil.
- **Guarda de Sincronização em Nuvem (`SincronizadorNuvemService`):** impedir qualquer upload de laudo, publicação ou restauração remota enquanto `sessao.estaEmCarenciaExclusao == true`.
- **Portão Bloqueante Raiz e Interface Localizada (7 idiomas):**
  - Montar `PortaoContaExclusaoAgendada` na raiz do `_StartupRouter` (após aceite dos Termos de Uso) envolvendo `HomeScreen`/`IdentitySetupScreen` sob `Offstage` + `TickerMode` + `ExcludeFocus` + `ExcludeSemantics` + `AbsorbPointer` dentro de `Stack(fit: StackFit.expand)`, fechando modais raiz com `popUntil(isFirst)` e o overlay do `BetterFeedback` (acima do `MaterialApp`), bloqueando o botão voltar (`PopScope(canPop: false)`) e reconciliando em `AppLifecycleState.resumed` com rate-limit mínimo de 15s;
  - Exibir `TelaContaExclusaoAgendada` em layout rolável com botões de altura flexível (`minHeight: 56`, sem `SizedBox(height: 56)` fixo para compatibilidade com o multiplicador global `1.25x` do `MaterialApp.builder`), data formatada no fuso local com fraseamento **"a partir de"** nos 7 idiomas suportados (`pt`, `en`, `es`, `fr`, `de`, `ar` RTL, `ja`), botão **Cancelar exclusão e voltar ao app** e botão **Sair da conta** (sempre clicável mesmo durante cancelamento lento, preservando laudos locais e chaves ECDSA).
  - Não adicionar botão de iniciar exclusão no Fixalog (conforme PEA-0036 §4, o pedido de exclusão continua concentrado no Aresta Climb e via `contato@arestaclimb.com`).
- **Infraestrutura Determinística de Testes (Robô Caótico e Smoke Test CI):**
  - Injetar `AutenticacaoNuvemServiceFake` em memória em `AmbienteAppCaos.montarApp` para que o Robô Caótico (incluindo troca de idioma) não dispare chamadas HTTP contra `_TestHttpClient`;
  - Configurar `AutenticacaoNuvemService.urlSupabaseAtiva` em `main_smoke_ci.dart` antes de montar `FixalogApp` e estender `ServidorSmokeCi` (`refresh_token`, `exclusao_agendada_em`, `idioma_preferido`, `logout` e `cancelar_exclusao_minha_conta`).

## Capabilities

### New Capabilities

*(Nenhuma nova capability raiz; evolui as capabilities canônicas de autenticação OIDC e sincronização em nuvem.)*

### Modified Capabilities

- `autenticacao-oidc-openpubkey`: leitura *fail-closed* de `exclusao_agendada_em` e `idioma_preferido`, reconciliação com `refresh_token`, cancelamento da carência (`cancelar_exclusao_minha_conta`), `logout?scope=local`, portão bloqueante raiz em 7 idiomas e sincronização de `idioma_preferido`.
- `sincronizacao-nuvem-laudos`: suspensão total de uploads, publicações e restaurações na nuvem enquanto a sessão autenticada estiver em carência de exclusão.

## Impact

- **Contratos e submódulo:** `aresta_api` (atualizado para o commit da PEA-0036) e `app/lib/core/contratos/*.g.dart`.
- **Serviços:** `autenticacao_nuvem_service.dart`, novos módulos auxiliares (`coordenador_carencia_exclusao.dart`, `sincronizador_idioma_perfil.dart`), `sincronizador_nuvem_service.dart`, `resolvedor_idioma.dart`.
- **UI e localização:** `main.dart`, `portao_conta_exclusao_agendada.dart`, `tela_conta_exclusao_agendada.dart`, `conta_exclusao_agendada_view_model.dart`, `formatador_data_exclusao.dart`, `app/lib/core/l10n/arb/app_{pt,en,es,fr,de,ar,ja}.arb` e arquivos gerados `app_localizations*.dart`.
- **Testes:** 100% de cobertura comportamental, espelhamento 1:1 (`test_structure_mirror_test.dart`), `AutenticacaoNuvemServiceFake` + `autenticacao_nuvem_service_fake_test.dart`, zero mocks para código interno/SQLite.
