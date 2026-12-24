# Autenticação OIDC e OpenPubkey

## Purpose

Provê autenticação obrigatória no onboarding via login social (Google e Apple) integrado ao Supabase Auth do ecossistema Aresta Climb, vinculando matematicamente o par de chaves ECDSA (`secp256r1`) local do dispositivo ao `idToken` OIDC (`nonce` estilo OpenPubkey) e ao Firebase App Check, com backup criptografado nativo do sistema operacional e sincronização de Nome/Clube da conta.

## Requirements

### Requirement: Onboarding Obrigatório com Login Social Google e Apple
O sistema DEVE (MUST) exigir que o usuário se autentique durante o onboarding inicial do aplicativo antes de permitir o acesso às funcionalidades de criação ou visualização de laudos e materiais. O sistema DEVE (MUST) suportar exclusivamente login nativo via **Sign in with Google** (em Android e iOS) e **Sign in with Apple** (exclusivamente em iOS) autenticados contra o projeto Supabase compartilhado com o Aresta Climb (`signInWithIdToken`), sem oferecer login por código/link de e-mail (*Magic Link*), fluxo OAuth Web em navegador para a Apple ou modo anônimo sem conta. A tela de configuração de identidade DEVE (MUST) exibir o cabeçalho da marca `FIXA` / `LOG` e operar em duas etapas distintas: na Etapa 1 (sem sessão OIDC ativa), exibir os botões clássicos em largura total disponíveis para a plataforma atual (**Continuar com o Google** no Android; **Continuar com o Google** e **Continuar com a Apple** no iOS); na Etapa 2 (após autenticar via OIDC), exibir o selo da conta conectada com opção de trocar conta, os campos de Nome Completo e Clube/Associação, um card dedicado de **Segurança de Hardware** explicando a geração da chave privada ECDSA P-256 vinculada ao login (sem texto de aceite de termos e sem permissões misturadas), e uma seção separada de **Permissões do Dispositivo** (Câmera e Localização GPS) solicitando essas permissões nativas ao confirmar o cadastro.

#### Scenario: Primeiro acesso ao aplicativo exige autenticação social
- **WHEN** o usuário abre o aplicativo pela primeira vez em um dispositivo iOS sem sessão autenticada ativa
- **THEN** o sistema exibe a tela de onboarding/identidade com o cabeçalho `FIXA` / `LOG` apresentando exclusivamente a Etapa 1 com os botões em largura total **Continuar com o Google** e **Continuar com a Apple**, ocultando os campos de formulário e bloqueando a navegação para a tela inicial até que a autenticação e o cadastro de Nome Completo sejam concluídos

#### Scenario: Primeiro acesso no Android exibe exclusivamente botão do Google
- **WHEN** o usuário abre o aplicativo pela primeira vez em um dispositivo Android sem sessão autenticada ativa
- **THEN** o sistema exibe na Etapa 1 exclusivamente o botão em largura total **Continuar com o Google**, ocultando o botão **Continuar com a Apple**

#### Scenario: Avanço para a Etapa 2 após autenticação social com explicação da chave e seção separada de permissões
- **WHEN** o usuário conclui o login com Google ou Apple (ou abre a tela já possuindo sessão OIDC ativa)
- **THEN** o sistema avança para a Etapa 2 exibindo o selo da conta autenticada com opção de trocar conta, os campos de Nome Completo e Clube/Associação, o card **Segurança de Hardware** explicando a geração da chave privada ECDSA P-256 (sem texto redundante de termos de uso), e um card separado **Permissões do Dispositivo** listando Acesso à Câmera e Localização (GPS)
- **THEN** ao clicar em "Gerar Chaves e Entrar", o sistema solicita as permissões nativas de Câmera e Localização, gera/vincula o certificado X.509 e navega para a tela inicial

#### Scenario: Retomada offline após onboarding concluído
- **WHEN** o usuário já concluiu o onboarding autenticado anteriormente e abre o aplicativo em ambiente de montanha sem conexão com a internet
- **THEN** o sistema valida a sessão e a identidade criptográfica persistidas localmente e libera o uso integral offline do aplicativo

### Requirement: Geração Local e Backup Nativo Criptografado da Chave Privada ECDSA
O sistema DEVE (MUST) gerar o par de chaves criptográficas ECDSA (`secp256r1` / P-256) exclusivamente no dispositivo do usuário e armazená-lo no cofre seguro do sistema operacional com a sincronização criptografada ponta-a-ponta nativa habilitada (`iCloud Keychain` com `synchronizable: true` no iOS e `Encrypted AutoBackup` no Android). A chave privada JAMAIS deve ser transmitida para servidores externos.

#### Scenario: Preservação automática da chave privada ao trocar de aparelho no mesmo ecossistema
- **WHEN** o usuário restaura seu backup do sistema operacional (iOS para iOS via iCloud Keychain ou Android para Android via Google Encrypted Backup) em um novo aparelho e faz login na mesma conta
- **THEN** o sistema recupera o par de chaves ECDSA existente no armazenamento seguro local sem gerar uma nova chave desnecessariamente

#### Scenario: Geração de nova chave local ao trocar de ecossistema ou sem backup prévio
- **WHEN** o usuário faz login em um dispositivo onde o cofre seguro local não possui par de chaves prévio (ex.: migração de Android para iOS)
- **THEN** o sistema gera um novo par de chaves ECDSA `secp256r1` localmente antes de concluir a vinculação OIDC do dispositivo

### Requirement: Vinculação Criptográfica da Chave Pública no Token OIDC (Estilo OpenPubkey)
Antes de iniciar o fluxo de autenticação OAuth com Google ou Apple, o sistema DEVE (MUST) garantir a existência da chave pública ECDSA local, calcular `rawNonce = sha256(chave_publica_pem)` e fornecer esse `rawNonce` ao provedor OIDC para que o `idToken` JWT emitido e assinado pelas chaves raiz da Google/Apple contenha a reivindicação `nonce = sha256(rawNonce)`. O sistema DEVE (MUST) armazenar o `idToken` bruto (`atestado_oidc_jwt`) para incluí-lo nos laudos assinados e no registro da chave pública na nuvem.

#### Scenario: Emissão de atestado OIDC vinculado à chave pública do dispositivo
- **WHEN** o usuário realiza login com Google ou Apple no aplicativo
- **THEN** o sistema passa o hash derivado da chave pública ECDSA local como `rawNonce` para o provedor social, autentica no Supabase via `signInWithIdToken` e persiste o `idToken` assinado (`atestado_oidc_jwt`) contendo o `nonce` correspondente à chave pública e o identificador/e-mail da conta (`sub`/`email`)

### Requirement: Proteção de Requisições com Firebase App Check
Todas as requisições de registro de chave pública e upload de relatórios para a nuvem DEVEM (MUST) incluir um token válido do Firebase App Check emitido pelo atestador nativo do dispositivo (`Play Integrity` no Android e `App Attest` / `DeviceCheck` no iOS), além do JWT de sessão do Supabase. O provedor de token App Check NUNCA DEVE (MUST NOT) retornar textos fixos ou tokens sintéticos provisórios em código de produção quando a atestação falhar, estiver em *cooldown* ou sem rede, devendo retornar `null` para indicar ausência de token real.

#### Scenario: Envio de requisição autenticada com atestado de integridade do dispositivo
- **WHEN** o aplicativo envia o registro de uma chave pública ou o upload de um arquivo `.epub` para a API do Fixalog
- **THEN** a requisição inclui o cabeçalho `Authorization: Bearer <supabase_jwt>` e o cabeçalho `X-Firebase-AppCheck: <app_check_token>`

#### Scenario: Retorno nulo sem token provisório quando a atestação App Check não está disponível
- **WHEN** o atestador do Firebase App Check retorna `null` por falta de conectividade, *cooldown* ativo ou ambiente de emulador sem atestação
- **THEN** o serviço de autenticação retorna `null` ao consumidor sem substituir por qualquer string sintética de fallback

### Requirement: Sincronização de Nome e Clube/Associação sem Invalidação da Chave Criptográfica
O sistema DEVE (MUST) sincronizar o Nome Completo (`nome_completo_fixalog`) e o Clube/Associação (`clube_associacao_fixalog`) do mantenedor com os metadados da conta autenticada no Supabase/Aresta, pré-preenchendo o campo Nome Completo na Etapa 2 a partir do nome já existente na conta (`nome_completo_fixalog`, `public.perfis.autor_nome_publico` ou nome do provedor OIDC) e oferecendo uma caixa de seleção explícita (marcada por padrão) para indicar se a alteração do nome também deve atualizar o nome de exibição público no Aresta Climb (`autor_nome_publico`). Caso o usuário altere seu nome ou clube/associação posteriormente, o sistema DEVE (MUST) atualizar os metadados da conta e o `Subject` do certificado X.509 para assinaturas futuras, mantendo inalterado o par de chaves ECDSA (`secp256r1`) e a validade matemática de todos os laudos já assinados.

#### Scenario: Preenchimento automático de Nome e Clube a partir da conta existente
- **WHEN** o usuário faz login com uma conta que já possui Nome (`autor_nome_publico` no Aresta Climb ou `nome_completo_fixalog`) e Clube/Associação cadastrados no ecossistema Aresta/Fixalog
- **THEN** o sistema pré-preenche automaticamente os campos de Nome Completo e Clube/Associação na Etapa 2 com os valores sincronizados da conta

#### Scenario: Controle explícito de atualização do nome público no Aresta Climb via checkbox
- **WHEN** o usuário confirma a Etapa 2 com a caixa "Atualizar também meu nome de exibição no Aresta Climb" marcada
- **THEN** o sistema persiste `nome_completo_fixalog` e `clube_associacao_fixalog` nos metadados da conta e também atualiza `autor_nome_publico` na tabela `public.perfis` e nos metadados de usuário do Supabase
- **WHEN** o usuário desmarca a caixa "Atualizar também meu nome de exibição no Aresta Climb" antes de confirmar
- **THEN** o sistema persiste apenas `nome_completo_fixalog` e `clube_associacao_fixalog` para os laudos do Fixalog, preservando inalterado o `autor_nome_publico` do perfil público no Aresta Climb

#### Scenario: Alteração de Clube/Associação preserva o par de chaves ECDSA
- **WHEN** o usuário edita seu Nome ou Clube/Associação nas configurações de identidade
- **THEN** o sistema sincroniza os novos valores na conta e atualiza o certificado X.509 com a mesma chave pública e privada ECDSA existente, sem gerar um novo par de chaves

### Requirement: Proibição de Credenciais Sintéticas de Fallback em Produção
O sistema JAMAIS DEVE (MUST NOT) gerar tokens OIDC sintéticos locais ou sessões de conta fictícias quando o canal nativo de autenticação retornar nulo, estiver indisponível ou devolver token vazio. O canal nativo DEVE (MUST) propagar o código e a descrição diagnóstica das falhas nativas ao código Dart. Quando o sistema operacional informar ausência de credencial/conta cadastrada no aparelho (como dispositivos Android sem conta Google adicionada nas configurações do sistema), o aplicativo DEVE (MUST) interromper a autenticação exibindo mensagem localizada orientando o usuário a adicionar uma conta Google no dispositivo e registrar apenas um aviso contextual (`logAviso`), sem abrir alerta de erro no Sentry ou Crashlytics. Demais falhas não decorrentes de cancelamento ou falta de conectividade DEVEM (MUST) resultar em falha explícita registrada na observabilidade.

#### Scenario: Resposta nula ou sem token do canal nativo falha explicitamente
- **WHEN** o seletor nativo de autenticação retorna resposta nula, `idToken` vazio ou falha de plataforma inesperada sem flag de cancelamento nem indicação de ausência de conta no aparelho
- **THEN** o sistema interrompe a autenticação sem persistir sessão local nem invocar fallback sintético, registra o erro operacional com diagnóstico nativo na observabilidade e exibe mensagem amigável na interface

#### Scenario: Dispositivo Android sem conta Google cadastrada exibe orientação sem reportar bug
- **WHEN** o usuário ou um robô de testes aciona "Continuar com o Google" em um aparelho Android sem nenhuma conta Google configurada no sistema operacional (`NoCredentialException` / ausência de credenciais disponíveis)
- **THEN** o sistema interrompe o estado de carregamento, registra apenas um aviso operacional (`logAviso`) sem enviar erro ao Sentry ou Crashlytics, e exibe mensagem localizada instruindo o usuário a adicionar uma conta Google nas configurações do aparelho

### Requirement: Tratamento Silencioso de Cancelamento Voluntário pelo Usuário
Quando o usuário fechar ou cancelar voluntariamente o modal nativo de autenticação (`cancelado == true`, incluindo o fechamento do `CredentialManager` no Android, o cancelamento do `ASAuthorizationController` da Apple e o botão Cancelar do `ASWebAuthenticationSession` do Google no iOS), o sistema DEVE (MUST) interromper o estado de carregamento sem enviar requisição ao servidor de autenticação, sem exibir alerta de erro na interface e sem registrar falha na observabilidade.

#### Scenario: Usuário cancela o modal do Face ID ou seletor de contas Google
- **WHEN** o usuário toca em cancelar ou fecha o modal nativo de login da Apple ou do Google (tanto no seletor nativo Android quanto na janela OAuth in-app do iOS)
- **THEN** o sistema restaura a tela para o estado interativo inicial sem exibir `SnackBar` de erro e sem enviar exceção ao Sentry ou Crashlytics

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
No login, `GET /rest/v1/perfis` DEVE (MUST) operar em modo *fail-closed* aceitando qualquer `idioma_preferido` BCP-47 canônico. Na reconciliação, DEVE (MUST) coalescer chamadas, renovar JWT via `refresh_token` persistindo imediatamente a rotação, ignorar `GET []` fora de carência, atualizar providers reativos em revogação com `logAviso`, reter o portão bloqueante em revogação durante `cancelarExclusaoConta`, descartar respostas tardias por geração/`userId` e validar HTTP 2xx no sync de perfil.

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
O sistema DEVE (MUST) sincronizar `idioma_preferido` lendo a linha fresca de `public.perfis` para preservar dados remotos e aplicando *debounce* em seleção explícita. Sem preferência explícita local, DEVE (MUST) gravar apenas se o valor remoto for nulo, adotando prefixo BCP-47 suportado sem sobrescrever outros apps. NUNCA DEVE (MUST NOT) gravar em carência e DEVE (MUST) omitir o campo em edições de perfil.

#### Scenario: Alteração explícita de idioma sincroniza `idioma_preferido` preservando dados remotos mais recentes
- **WHEN** o usuário autenticado fora de carência altera o idioma do aplicativo nas configurações
- **THEN** após o *debounce*, o sistema lê a linha fresca de `public.perfis`, verifica que não há carência ativa e envia o upsert atualizando `idioma_preferido` sem sobrescrever nome, foto ou clube modificados em outro aplicativo

#### Scenario: Ausência de preferência explícita local preserva `idioma_preferido` configurado em outro aplicativo
- **WHEN** o usuário autentica ou reconcilia no Fixalog sem preferência explícita salva localmente (`config.idiomaPreferido == null`) e `public.perfis` já possui `idioma_preferido` preenchido (ex.: `it`, `nl`, `es` ou `pt-BR`)
- **THEN** o sistema não sobrescreve `public.perfis.idioma_preferido` com o fallback do sistema operacional e, caso o código primário BCP-47 seja suportado pelo Fixalog, aplica-o localmente sem disparar escrita de volta

#### Scenario: Descoberta de carência na leitura fresca aborta escrita de idioma e ativa o portão
- **WHEN** a sincronização de idioma lê a linha fresca de `public.perfis` e encontra `exclusao_agendada_em` preenchido
- **THEN** o sistema aborta o upsert imediatamente e atualiza a sessão local para ativar o portão bloqueante
