# Tasks: Portão de Carência de Exclusão de Conta (7 Dias) e Idioma Preferido (`fixalog`)

## 1. Contratos Canônicos e Camada de Autenticação (TDD)
- [x] 1.1 Sincronizar `app/lib/core/contratos/{perfil,identidade_perfil,midia_perfil}.g.dart` a partir do submódulo `aresta_api` atualizado para a PEA-0036 e validar `paridade_contratos_aresta_api_test.dart`.
- [x] 1.2 Implementar `CoordenadorCarenciaExclusao` (`app/lib/core/services/coordenador_carencia_exclusao.dart`) com testes 1:1 comportamentais (`coordenador_carencia_exclusao_test.dart`):
  - Parsing *fail-closed* de `exclusao_agendada_em` (exigindo fuso horário explícito) e `idioma_preferido` validado via `normalizarIdiomaPreferido` de `identidade_perfil.g.dart` (aceitando `it`, `nl`, `pt-BR` e demais códigos BCP-47) em `GET /rest/v1/perfis`;
  - Distinção entre `GET []` em carência (`contaJaExcluida = true`) e `GET []` no onboarding Etapa 1 (preserva sessão sem marcar exclusão);
  - Renovação de `refresh_token` com classificação de sessão revogada (`refresh_token_not_found`, `refresh_token_already_used`, `invalid_grant`, `session_not_found`, `user_not_found`, `user_banned`);
  - Cancelamento via `POST /rest/v1/rpc/cancelar_exclusao_minha_conta` com guarda `geracaoInicial`/`userIdInicial` e retry único em `401` reclassificando o resultado final (`204`, `PT404`, `PGRST202`/`5xx` no Sentry, offline com `logAviso`, erro inesperado no Sentry);
  - Revogação `POST /auth/v1/logout?scope=local` observável;
  - Leitura fresca + upsert condicional de `idioma_preferido` respeitando interoperabilidade 9 vs 7 idiomas (sem sobrescrever `idioma_preferido` remoto quando `config.idiomaPreferido == null`).
- [x] 1.3 Evoluir `AutenticacaoNuvemService` (`autenticacao_nuvem_service.dart`), `AutenticacaoNuvemServiceFake` e respectivos testes (`autenticacao_nuvem_service_test.dart` e `autenticacao_nuvem_service_fake_test.dart`):
  - Adicionar `refreshToken`, `exclusaoAgendadaEm` e `estaEmCarenciaExclusao` em `CredencialOidcBruta` e `SessaoUsuarioNuvem` (persistidos no `FlutterSecureStorage` com validação *fail-closed*);
  - Expor `sessaoListenable`, `contaJaExcluidaListenable`, `_geracaoSessao` anti-corrida, `carregarSessaoInicial()`, `reconciliarSessaoEPerfil({forcarRenovacaoToken})` coalescido, `cancelarExclusaoConta()`, `sincronizarIdiomaPreferido({possuiPreferenciaExplicitaLocal})` e `encerrarSessao()` preservando laudos SQLite e chaves ECDSA;
  - Garantir `trocarIdTokenNoSupabase` *fail-closed* ao consultar `public.perfis`, bloquear `atualizarPerfilConta` em carência e validar `statusCode` 2xx em **todas as 4 chamadas HTTP** de `sincronizarPerfilNoSupabase` (eliminando `catch (_) {}`, lançando `ExcecaoAutenticacaoOidc` com `ExcecaoComStatusHttp`, registrando no `RegistroLogger` e reconciliando em `403` de carência).
- [x] 1.4 Tornar `hasIdentityProvider`, `sessaoOidcConfigProvider` e `IdentityFormViewModel` reativos a `sessaoListenable` (limpando estado do formulário ao transicionar para `null` em logout manual ou revogação remota) e cobrir em `identity_form_view_model_test.dart` / `tela_configuracoes_test.dart`.
- [x] 1.5 Implementar `SincronizadorIdiomaPerfil` (`app/lib/core/services/sincronizador_idioma_perfil.dart`) com debounce/última-escrita-vence e interoperabilidade 9 vs 7 idiomas, testes 1:1 (`sincronizador_idioma_perfil_test.dart`) e integração com `ControladorIdiomaAtivo`.

## 2. Guarda na Sincronização em Nuvem de Laudos (TDD)
- [x] 2.1 Adicionar guarda `sessao.estaEmCarenciaExclusao` em `SincronizadorNuvemService` (`sincronizarPendentes`, `enviarSubmissao`, `publicarEAguardarLiberacao`, `restaurarRelatoriosDaConta`), retomar `AgendadorSincronizacaoBackground.iniciarMonitoramento()` após `cancelarExclusaoConta()` (`204`) e cobrir todos os caminhos em testes comportamentais.

## 3. Portão Bloqueante Raiz, UI e Internacionalização (7 Idiomas) (TDD)
- [x] 3.1 Adicionar chaves ARB localizadas (incluindo fraseamento **"a partir de"**) nos 7 arquivos `app/lib/core/l10n/arb/app_{pt,en,es,fr,de,ar,ja}.arb` e regenerar com `flutter gen-l10n`.
- [x] 3.2 Criar utilitário `formatador_data_exclusao.dart`, `ContaExclusaoAgendadaViewModel`, `TelaContaExclusaoAgendada` (rolável com botões de altura flexível `minHeight: 56` seguros sob `textScaler * 1.25` do `MaterialApp.builder`) e `PortaoContaExclusaoAgendada` (com `Stack(fit: StackFit.expand)`, `Offstage`, `PopScope(canPop: false)`, fechamento de modais raiz via `popUntil` e do overlay do `BetterFeedback`, rate-limit de 15s no `resumed` e botão **Sair da conta** sempre clicável), com testes 1:1 comportamentais (incluindo overflow 320x568 com fonte 1.5x / 1.875x efetivo em `pt`, `de` e `ar` RTL).
- [x] 3.3 Integrar `navigatorKey` e `PortaoContaExclusaoAgendada` no `FixalogApp` / `_StartupRouter` em `app/lib/main.dart` (preservando laudos locais e chaves ECDSA ao sair) e atualizar `app/test/main_test.dart` e `README.md` pertinentes.

## 4. Compatibilidade de Infraestrutura de Testes (Robô Caótico e Smoke Test CI)
- [x] 4.1 Atualizar `AmbienteAppCaos.montarApp` (`app/test/caos/fabrica_dataset_caos.dart`) para injetar `AutenticacaoNuvemServiceFake` determinístico em memória (garantindo sucesso nas receitas do Robô Caótico incluindo troca de idioma).
- [x] 4.2 Configurar `AutenticacaoNuvemService.urlSupabaseAtiva = config.uriBase.toString()` antes de montar `FixalogApp` em `app/lib/core/smoke_ci/main_smoke_ci.dart` e atualizar `app/tool/release_tools/servidor_smoke_ci.dart` (+ testes) com suporte a `refresh_token`, `exclusao_agendada_em`, `idioma_preferido`, `POST /auth/v1/logout` e `POST /rest/v1/rpc/cancelar_exclusao_minha_conta`.

## 5. Verificação Integral
- [x] 5.1 Executar `flutter analyze --fatal-infos --fatal-warnings`, `flutter test --coverage` (verificando 100% de cobertura comportamental nos arquivos novos/tocados, Robô Caótico, Smoke CI, `test_structure_mirror_test.dart` e `paridade_contratos_aresta_api_test.dart`).
