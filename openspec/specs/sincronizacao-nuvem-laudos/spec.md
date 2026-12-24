# Sincronização em Nuvem de Laudos

## Purpose

Gerencia a fila offline-first de upload automático e manual de pacotes periciais `.epub` (materiais e manutenções) para a nuvem com versionamento imutável (`v1`, `v2`...), a restauração de laudos/materiais da conta em novos dispositivos e o compartilhamento do link público `https://fixalog.app/v/<id>`.

## Requirements

### Requirement: Fila de Sincronização Automática em Segundo Plano com Ordem de Dependência de Materiais
O sistema DEVE (MUST) manter uma fila automática de sincronização em segundo plano que envia para a nuvem todos os registros locais com status `GERADO` e `enviadoNuvem == false` logo após a selagem do laudo e assim que houver conectividade com a internet, utilizando protocolo retomável em blocos fixos de `512 KB` identificados pelo par `{id_sessao, sha256}`. Antes de enviar os blocos de um relatório de manutenção, abertura de via ou registro expresso, o sistema DEVE (MUST) verificar todos os materiais referenciados (`ref_mat_*`) e garantir que o pacote `.epub` de cada material referenciado seja enviado (ou atualizado) na nuvem primeiro, consultando previamente o servidor com o `sha256` local para pular blocos ou arquivos já recebidos. Em modo de desenvolvimento (`kModoDesenvolvimento`), caso o dispositivo não possua um token real do Firebase App Check registrado (`null` ou vazio), o sistema DEVE (MUST) realizar um mock gracioso local (`[DEBUG MOCK]`), registrando a conclusão no `RegistroLogger.logInfo` e marcando o registro como `enviadoNuvem = true` no SQLite sem realizar requisições HTTP. Em modo de produção oficial (`!kModoDesenvolvimento`), caso o token do App Check esteja indisponível (`null` ou vazio), o sistema DEVE (MUST) abortar a tentativa de envio sem disparar requisições HTTP, registrando apenas aviso (`logAviso`) e mantendo `enviadoNuvem = false`.

#### Scenario: Upload automático de manutenção precedido pelo upload de seus materiais
- **WHEN** o dispositivo possui conexão com a internet e existe um relatório de manutenção `GERADO` (`enviadoNuvem == false`) que referencia um material também ainda não sincronizado (`enviadoNuvem == false`)
- **THEN** o sistema envia primeiro os blocos do arquivo `.epub` do material para a nuvem, marca o material como `enviadoNuvem = true`, envia em seguida os blocos do arquivo `.epub` da manutenção e, após confirmação do servidor, atualiza o registro da manutenção para `enviadoNuvem = true` no banco SQLite local

#### Scenario: Falha de rede durante tentativa de upload em segundo plano
- **WHEN** o dispositivo está offline ou a requisição de upload cai após transmitir parte dos blocos de `512 KB`
- **THEN** o sistema preserva `enviadoNuvem = false` no banco SQLite local e, na próxima tentativa com conectividade, consulta `GET /api/v1/laudos/:id/status?sha256=<hash>` para enviar apenas os blocos restantes que ainda não chegaram ao servidor

#### Scenario: Mock gracioso de upload em desenvolvimento sem token do App Check registrado
- **WHEN** o envio de uma submissão é acionado em modo de desenvolvimento (`kModoDesenvolvimento`) e o token do App Check retornado está ausente (`null` ou em branco)
- **THEN** o `SincronizadorNuvemService` não realiza chamadas HTTP, registra `📝 [DEBUG MOCK]` via `logInfo`, atualiza `enviadoNuvem = true` no banco SQLite local e emite `EtapaPublicacaoLaudo.concluidoAtivo`

#### Scenario: Suspensão silenciosa do upload em produção sem token válido do App Check
- **WHEN** o envio ou publicação de uma submissão é acionado em produção oficial (`!kModoDesenvolvimento`) e o token do App Check retorna `null` ou vazio
- **THEN** o sistema não realiza chamadas HTTP sem cabeçalho válido, registra apenas um aviso (`logAviso`) sem emitir erro no Sentry, e preserva `enviadoNuvem = false` no SQLite local

### Requirement: Versionamento Imutável ao Re-editar e Re-gerar um Laudo
Sempre que o usuário editar um relatório ou material previamente gerado e sincronizado (`enviadoNuvem == true`) e gerar uma nova assinatura `.epub` cujo hash `sha256` seja diferente do anterior, o sistema DEVE (MUST) redefinir `enviadoNuvem = false` localmente e enviar o novo pacote `.epub` com seu `sha256` para a nuvem mantendo o mesmo `idSessao`, criando uma nova versão sequencial imutável (`v2`, `v3`, ...) no servidor sem apagar as versões anteriores. Caso o `sha256` calculado localmente já esteja registrado no servidor para aquele `idSessao`, o sistema DEVE (MUST) reconhecer que aquela versão exata já foi enviada sem retransmitir o arquivo.

#### Scenario: Re-geração de relatório já sincronizado cria nova versão na nuvem
- **WHEN** o usuário edita um relatório que já estava sincronizado na nuvem (`v1`), conclui a re-geração do `.epub` (produzindo um novo `sha256`) e o dispositivo sincroniza com a nuvem
- **THEN** o servidor armazena o novo pacote como versão `v2` vinculada ao par `{idSessao, sha256}` e atualiza o registro local para `enviadoNuvem = true`

### Requirement: Restauração de Laudos e Materiais da Conta em Novo Dispositivo
Ao autenticar-se em um dispositivo, o sistema DEVE (MUST) consultar a lista de laudos e materiais pertencentes ao `user_id` na nuvem e sincronizar para o banco SQLite local e armazenamento de sessões quaisquer registros existentes na nuvem que ainda não estejam presentes localmente, permitindo que o usuário visualize seu histórico completo, reutilize materiais cadastrados e crie novas versões de seus relatórios. Em modo de desenvolvimento sem token real do App Check registrado, o sistema DEVE (MUST) registrar um mock gracioso local e retornar `0` sem realizar requisições HTTP. Em modo de produção oficial sem token válido do App Check (`null` ou vazio), o sistema DEVE (MUST) registrar apenas um aviso (`logAviso`) e retornar `0` sem disparar chamadas HTTP.

#### Scenario: Login em novo celular restaura histórico de manutenções e catálogo de materiais
- **WHEN** o usuário faz login com sua conta Google ou Apple em um aparelho recém-instalado
- **THEN** o sistema baixa os metadados e pacotes `.epub` da versão mais recente de cada material e manutenção da conta, reconstrói os diretórios de sessão locais e insere os registros correspondentes no banco SQLite com `status = GERADO` e `enviadoNuvem = true`

#### Scenario: Mock gracioso de restauração em desenvolvimento sem token do App Check registrado
- **WHEN** `restaurarRelatoriosDaConta` é acionado em modo de desenvolvimento (`kModoDesenvolvimento`) sem token real do App Check registrado
- **THEN** o sistema registra `📝 [DEBUG MOCK]` via `logInfo` e retorna `0` sem disparar chamadas de rede

#### Scenario: Suspensão silenciosa da restauração em produção sem token válido do App Check
- **WHEN** `restaurarRelatoriosDaConta` é acionado em produção oficial (`!kModoDesenvolvimento`) e o token do App Check está ausente (`null` ou vazio)
- **THEN** o sistema registra apenas aviso (`logAviso`) e retorna `0` sem disparar chamadas HTTP nem reportar erro ao Sentry

### Requirement: Compartilhamento de Link Público e Sincronização Manual no Visualizador de Relatório
Na tela de visualização de relatório finalizado (`VisualizadorRelatorioScreen`), o botão principal de compartilhamento DEVE (MUST) focar no compartilhamento do link público web (`https://fixalog.app/v/<idSessao>`) acompanhado de um resumo descritivo rico do laudo (protocolo, nome da via/setor/material e autor). O sistema JAMAIS DEVE (MUST NOT) liberar ou compartilhar o link enquanto o upload estiver pendente ou enquanto o status no servidor for `em_analise`. Ao tocar em compartilhar, caso o laudo ainda não esteja confirmado como `ativo` na nuvem, o sistema DEVE (MUST) exibir um modal de progresso em duas etapas dotado de barras de progresso contínuas tanto para a Etapa 1 (`1. Enviando blocos do laudo (X/Y)`) quanto para a Etapa 2 (`2. Verificando integridade e mídias no servidor (M/N)`, alimentada por `verificacao_concluida` e `verificacao_total` do D1), além de um botão para fechar o modal mantendo o envio em segundo plano (`Continuar em 2º plano` / `✕`) e um botão explícito para **cancelar a sincronização** (`Cancelar envio`). Ao tocar em `Cancelar envio`, o sistema DEVE (MUST) abortar imediatamente o upload/polling daquele laudo, remover a notificação *sticky* e pausar o reenvio automático em segundo plano daquele laudo até que o usuário solicite compartilhar novamente. O sistema DEVE (MUST) abrir o menu nativo de compartilhamento somente quando o servidor confirmar `status_moderacao == 'ativo'` (e caso o usuário não tenha fechado ou cancelado o modal) ou imediatamente via mock gracioso quando em `kModoDesenvolvimento` sem token real do App Check registrado. Caso ocorra erro HTTP (`>= 400`) ou rejeição/falha de verificação no servidor, o modal DEVE (MUST) exibir a mensagem de erro retornada com botão para fechar. Caso o dispositivo esteja sem conexão com a internet, o sistema DEVE (MUST) informar que é necessário estar conectado à internet para publicar o laudo e gerar o link.

#### Scenario: Compartilhamento do link web de um relatório
- **WHEN** o usuário toca no botão de compartilhar na `VisualizadorRelatorioScreen` com conexão ativa à internet
- **THEN** o modal exibe a barra de progresso da Etapa 1 (envio de blocos) e, após enviar todos os blocos, exibe a barra de progresso contínua da Etapa 2 (`verificacao_concluida / verificacao_total`) até `status_moderacao == 'ativo'`, acionando então o menu de compartilhamento nativo com o resumo descritivo do laudo e a URL canônica `https://fixalog.app/v/<idSessao>`

#### Scenario: Fechamento do modal para continuar publicação em segundo plano
- **WHEN** o usuário toca no botão de fechar / `Continuar em 2º plano` no modal enquanto o envio ou a verificação está em andamento
- **THEN** o modal é fechado imediatamente liberando a leitura do relatório, enquanto o upload e a notificação *sticky* continuam em segundo plano até a conclusão

#### Scenario: Cancelamento do upload pelo botão do modal
- **WHEN** o usuário toca em `Cancelar envio` no modal de publicação enquanto os blocos estão sendo enviados ou verificados
- **THEN** o sistema aborta imediatamente o envio em andamento, fecha o modal e a notificação *sticky*, e não reenvia aquele laudo automaticamente em segundo plano até nova ação explícita do usuário

#### Scenario: Exibição clara de erro quando o servidor retorna falha HTTP ou rejeição
- **WHEN** o envio de bloco ou consulta de status retorna erro HTTP (`>= 400`) ou `status_moderacao == 'bloqueado'`
- **THEN** o modal exibe imediatamente a mensagem de erro correspondente com botão `FECHAR`, sem continuar em loop

#### Scenario: Tentativa de compartilhamento sem conexão com a internet
- **WHEN** o usuário toca no botão de compartilhar na `VisualizadorRelatorioScreen` estando offline
- **THEN** o sistema exibe um aviso claro informando que é necessária conexão com a internet para publicar o laudo na nuvem e gerar o link de compartilhamento, sem liberar um link quebrado

#### Scenario: Mock gracioso de publicação e compartilhamento em desenvolvimento sem App Check
- **WHEN** `publicarEAguardarLiberacao` é acionado em modo de desenvolvimento (`kModoDesenvolvimento`) sem token real do App Check registrado
- **THEN** o sistema conclui o mock local do envio e retorna `EtapaPublicacaoLaudo.concluidoAtivo` sem realizar polling HTTP remoto

### Requirement: Agendador Econômico em Segundo Plano com Detecção de Modo Avião
O sistema DEVE (MUST) executar um agendador periódico e reativo ao ciclo de vida do aplicativo que processa automaticamente as filas locais pendentes de sincronização de laudos (`SincronizadorNuvemService`) e de feedbacks (`ServicoFilaFeedback`). Antes de realizar qualquer tentativa de rede, o agendador DEVE (MUST) verificar a existência de interfaces de rede ativas não-loopback no sistema operacional e abortar instantaneamente caso o dispositivo esteja em Modo Avião ou sem rede ativa, desligando o temporizador periódico sempre que não existirem itens pendentes no banco SQLite. Quando itens permanecerem pendentes após tentativas consecutivas, o agendador DEVE (MUST) limitar as retentativas automáticas seguidas à lista configurada de intervalos de *backoff* (`30s`, `60s`, `120s` por padrão), pausando novos agendamentos automáticos ao esgotar todos os intervalos da sequência e reiniciando o contador de *backoff* quando o aplicativo retornar ao primeiro plano (`aoRetomarAplicativo`) ou quando o monitoramento for explicitamente reiniciado (`iniciarMonitoramento`).

#### Scenario: Dispositivo em Modo Avião aborta ciclo de sincronização sem consumo de rádio
- **WHEN** o agendador de segundo plano é acionado e o dispositivo está em Modo Avião (nenhuma interface de rede não-loopback ativa)
- **THEN** o sistema aborta imediatamente a tentativa sem realizar chamadas HTTP ou solicitar tokens de autenticação, preservando a bateria

#### Scenario: Sincronização automática ao selar laudo ou retomar o aplicativo com conectividade
- **WHEN** o usuário finaliza a selagem de um laudo ou traz o aplicativo para o primeiro plano com conectividade ativa e itens pendentes no SQLite
- **THEN** o agendador dispara automaticamente o envio em segundo plano dos laudos e feedbacks pendentes e encerra o temporizador assim que a fila zera

#### Scenario: Pausa do temporizador automático após esgotar os intervalos de backoff
- **WHEN** existem itens pendentes no SQLite que não puderam ser concluídos após a tentativa inicial e todas as retentativas configuradas na sequência de *backoff* (`30s`, `60s`, `120s`)
- **THEN** o agendador desliga o temporizador periódico para economizar bateria sem entrar em loop contínuo, retomando uma nova sequência de *backoff* apenas quando `aoRetomarAplicativo` ou `iniciarMonitoramento` for acionado

### Requirement: Notificação Nativa Sticky de Progresso de Upload e Reabertura do Relatório ao Concluir
Durante o envio de blocos e a verificação no servidor de um laudo, o sistema DEVE (MUST) exibir uma notificação nativa contínua (*sticky*, `ongoing: true`) no sistema operacional com barra de progresso combinada das duas etapas e uma ação interativa **"Cancelar envio"** (`cancelar_upload`). Se o usuário acionar **"Cancelar envio"** na notificação, o sistema DEVE (MUST) cancelar imediatamente a sincronização em segundo plano daquele laudo e remover a notificação. Assim que o servidor confirmar `status_moderacao == 'ativo'`, o sistema DEVE (MUST) substituir a notificação *sticky* por uma notificação dispensável (`ongoing: false`, `autoCancel: true`) informando que o laudo está pronto para compartilhamento; ao tocar nessa notificação de conclusão, o aplicativo DEVE (MUST) abrir a `VisualizadorRelatorioScreen` do respectivo laudo para que o usuário possa tocar no botão de compartilhar.

#### Scenario: Exibição de notificação sticky durante upload e transição ao concluir
- **WHEN** um laudo inicia o envio de blocos e a verificação de mídias no servidor
- **THEN** o sistema exibe uma notificação *sticky* com barra de progresso atualizada em tempo real e ação `Cancelar envio` e, quando `status_moderacao` atinge `'ativo'`, substitui-a por uma notificação de conclusão

#### Scenario: Cancelamento da sincronização em segundo plano direto pela notificação sticky
- **WHEN** o usuário toca na ação `Cancelar envio` da notificação *sticky* enquanto o upload ocorre em segundo plano
- **THEN** o `SincronizadorNuvemService` aborta imediatamente o envio daquele laudo, dispensa a notificação *sticky* e pausa o reenvio automático daquela sessão

#### Scenario: Toque na notificação de conclusão abre o relatório pronto para compartilhar
- **WHEN** o usuário toca na notificação de conclusão de publicação de um laudo
- **THEN** o aplicativo navega diretamente para a `VisualizadorRelatorioScreen` daquele laudo com o botão `COMPARTILHAR` disponível

### Requirement: Suspensão de Sincronização em Nuvem Durante Carência de Exclusão
Enquanto `sessao.estaEmCarenciaExclusao == true`, o `SincronizadorNuvemService` DEVE (MUST) suspender integralmente uploads automáticos (`sincronizarPendentes`, `enviarSubmissao`), publicação manual (`publicarEAguardarLiberacao`) e restauração remota (`restaurarRelatoriosDaConta`), sem chamadas HTTP nem solicitação de token do App Check, preservando os registros no SQLite local.

#### Scenario: Fila automática de upload e restauração são bloqueadas durante a carência
- **WHEN** existem laudos locais pendentes de sincronização ou uma restauração de conta é acionada enquanto `sessao.estaEmCarenciaExclusao` é `true`
- **THEN** o `SincronizadorNuvemService` aborta imediatamente retornando zero envios/restaurações sem efetuar requisições HTTP e preservando os laudos intactos no SQLite local

#### Scenario: Publicação manual de laudo é recusada sem chamadas HTTP durante a carência
- **WHEN** `publicarEAguardarLiberacao` é acionado enquanto a sessão está em carência de exclusão
- **THEN** o sistema não realiza requisições ao servidor de laudos e retorna imediatamente progresso em estado de falha/recusa explicando que a conta está agendada para exclusão
