# Princípios de Engenharia Fixalog (`fixalog`)

Para garantir que o nosso código, seja ele escrito por humanos ou por agentes autônomos de IA (como Google Antigravity e OPSX), se mantenha coeso, testável, sustentável e simples, adotamos doze princípios basilares e inegociáveis.

Estes princípios devem guiar toda e qualquer nova implementação, revisão ou refatoração no repositório.

## I. Tudo em Português (Código e Documentação) com Internacionalização Padronizada
Todo o código-fonte e documentação interna do repositório devem **OBRIGATORIAMENTE** ser em português brasileiro (PT-BR). Isso inclui, mas não se limita a: documentação, especificações (OpenSpec), comentários de código, docstrings (`///`), nomes de bibliotecas, classes, widgets, funções, métodos, variáveis e chaves de localização no código Dart.
*Exceções:*
- **Identificadores Técnicos Canônicos (Wire Format)**: Os identificadores estruturais de protocolos (`id` de protocolo, blocos, steps, conteúdos e `valor` de opções em `app/assets/protocols/*.yaml`) e chaves persistidas nos artefatos periciais (`registro.binarypb` e pacotes `.epub`) DEVEM ser em **inglês** para garantir interoperabilidade internacional dos laudos assinados.
- **Arquivos de Localização e Conteúdo Multilíngue**: Os dicionários de tradução de interface (`app/lib/core/l10n/i18n/<locale>/*.i18n.yaml` compilados via `slang`), dicionários de tradução de protocolos (`app/assets/protocols/i18n/<locale>/*.yaml`), permissões nativas iOS (`app/ios/Runner/<locale>.lproj/InfoPlist.strings`) e documentos jurídicos traduzidos (`legal/repo/public/docs/<locale>/*.md`) contêm textos nos 9 idiomas oficiais de `aresta_api` (`pt`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`).
- **Integridade de RTL e Internacionalização no Flutter**: É proibido usar `letterSpacing` em estilos de texto da UI ou `letter-spacing` no CSS de laudos EPUB (desconecta letras cursivas e quebra ligaduras do árabe), usar `EdgeInsets`/`Alignment`/`Border`/`Positioned`/`BorderRadius` físicos não direcionais em lugar de `*Directional`, ou introduzir desvios inline por idioma (`ehPt` / comparações literais de código de idioma) fora da infraestrutura oficial de localização (validado em CI por `l10n_parity_test.dart`, `proibicao_letter_spacing_test.dart`, `proibicao_desvio_idioma_inline_test.dart`, `rtl_direcionalidade_test.dart` e `ios_info_plist_l10n_test.dart`).
- **Ecossistema e Ferramentas**: Nomes de pacotes de terceiros, APIs nativas do Flutter/Dart, termos técnicos consolidados do ecossistema e títulos de seção exigidos em inglês pelo schema do OpenSpec.

## II. Modularidade e Desacoplamento (Library-First)
Toda funcionalidade DEVE começar e ser estruturada como uma biblioteca ou módulo independente.
- As bibliotecas e módulos em `app/lib/core/` e `app/lib/features/` devem ser autossuficientes, testáveis de forma isolada e claramente documentados.
- Evite criar arquivos, classes ou widgets que sirvam apenas para fins puramente organizacionais; cada módulo separado deve ter um propósito funcional claro e uma interface pública coesa.
- Não misture regras de negócios (como geração de EPUB 3, assinatura XML-DSig ou auditoria GPS) em grandes monólitos de UI.

## III. Testes Orientados a Comportamento e Espelhamento 1:1
Os testes devem validar **o que** o código ou widget faz (comportamento), e nunca **como** ele foi implementado internamente.
- **Espelhamento 1:1 Obrigatório**: QUALQUER arquivo `.dart` de produção em `app/lib/` DEVE possuir um arquivo `_test.dart` correspondente em `app/test/` (validado automaticamente por `test_structure_mirror_test.dart`). Se decidimos separar código em um arquivo próprio, ele possui por definição uma interface pública que deve ser testada.
- **Um Teste por Comportamento (Behavior-Driven Testing)**: Cada bloco `test()` ou `testWidgets()` deve verificar um único comportamento ou fluxo observável através da API pública ou interação de UI (seguindo a estrutura *Dado/Quando/Então* ou *Preparar/Agir/Verificar*).
- **Proibição de Change-Detector Tests**: É estritamente proibido escrever testes acoplados à implementação interna (inspecionar estado privado, verificar chamadas de métodos auxiliares internos ou replicar a lógica de produção dentro do asserto). Uma refatoração interna que preserve o comportamento observável nunca deve quebrar os testes.

## IV. 100% de Cobertura Comportamental e TDD (Red-Green-Refactor)
O Desenvolvimento Orientado a Testes (Test-Driven Development) e a cobertura integral são **obrigatórios** e inegociáveis.
- **Ciclo Red-Green-Refactor**: Os testes DEVEM ser escritos e vistos falhar (*Red*) antes do início de qualquer implementação de código de produção (*Green*), seguidos de refatoração (*Refactor*).
- **100% de Unit & Widget Test Coverage via Comportamento**: Qualquer commit submetido no Fixalog deve manter 100% de cobertura de testes atingida exclusivamente exercitando comportamentos reais pela interface pública.
- **Resolução de Cobertura pelo Design**: Se uma linha ou ramificação (`if/else`, `try/catch`) não puder ser alcançada por um teste de comportamento público, **o defeito está no código de produção** (código morto, validação defensiva redundante ou acoplamento direto de I/O). A solução obrigatória é simplificar o código de produção ou remover a ramificação inalcançável — sendo proibido usar mocks internos ou expor métodos privados para forçar cobertura artificial.

## V. Fidelidade de Produção, Anti-Mocking e Testes de Integração em Primeiro Lugar
A suíte de testes deve ser representativa do comportamento real do aplicativo em produção.
- **Testes de Integração e Fronteira em Primeiro Lugar**: Priorize testar as fronteiras e os contratos entre os componentes do sistema (e fluxos de Widget) antes de descer para detalhes isolados.
- **Proibição de Mocks para Código Interno e Banco de Dados**: É proibido usar `mocktail`, `mockito` ou classes `extends Mock` para isolar classes, provedores Riverpod, banco de dados local (SQLite), modelos Protobuf, geradores de PDF/EPUB ou serviços internos do próprio projeto. Use sempre instâncias reais, bancos SQLite reais em memória (`BancoDadosLocal.abrirEmMemoria()` via `sqflite_common_ffi` com `:memory:`), containers Riverpod reais e diretórios temporários reais (`Directory.systemTemp`).
- **Persistência SQLite Pura (Zero `build_runner`)**: A persistência relacional local DEVE permanecer em `sqflite` puro (`BancoDadosLocal`), sem reintroduzir `build_runner` ou ORMs com geração de código (`.g.dart`); toda instrução SQL em `BancoDadosLocal` DEVE ser declarada como `static const String` parametrizada (`?`).
- **Bibliotecas `test-only` de Fakes Determinísticos**: Para fronteiras externas de hardware ou sistema operacional (câmera/hardware, GPS, armazenamento seguro, FFmpeg ou rede), devem ser utilizadas **bibliotecas `test-only` de Fakes determinísticos** em memória (configuráveis inclusive para simular falhas determinísticas de I/O), evitando reimplementar stubs ad-hoc em cada arquivo de teste. Para persistência relacional (`sqflite`), é proibido criar Fakes manuais de banco: utilize sempre SQLite real em memória (`:memory:`).
- **Fakes Também São Bibliotecas Testadas**: Toda biblioteca de Fake (`*_fake.dart`) é uma biblioteca de primeira classe e DEVE obrigatoriamente possuir seu próprio arquivo de teste espelhado (`*_fake_test.dart`) garantindo que o Fake cumpre fielmente o contrato real.

## VI. Simplicidade, Anti-Abstração e Documentação Contínua
O código DEVE ser simples, declarativo, bem documentado e fácil de compreender.
- Evite abstrações prematuras e códigos "espertos" (complexidade desnecessária). Siga a regra de ouro: *"Melhor um pouco de duplicação do que a abstração errada."*
- Pratique o DRY (Don't Repeat Yourself) de forma prudente: extraia apenas o que for óbvio e simples para reutilização clara.
- Toda implementação DEVE ser documentada através de **docstrings** (`///` no Dart) explicando *o porquê* (intenção) e atualizando os arquivos `README.md` pertinentes sempre que introduzir novos módulos.

## VII. Inegociabilidade Perante Código Legado (Regra do Escoteiro)
A existência de código ou testes legados no repositório que ainda não sigam integralmente estes padrões **NÃO é desculpa nem precedente** para violá-los.
- Agentes autônomos e desenvolvedores estão proibidos de imitar antipadrões presentes em arquivos vizinhos (como uso de `mocktail`/`mockito`, *change-detector tests* ou identificadores em inglês).
- Sempre que tocar em um arquivo ou módulo existente que viole este `AGENTS.md`, você DEVE refatorar o trecho e os testes afetados para que passem a seguir integralmente estes princípios.

## VIII. Fail-Fast, Proibição de Fallbacks Silenciosos e Observabilidade Obrigatória no Sentry
O código DEVE operar por padrão sob a filosofia **Fail-Fast** (falhar cedo, de forma ruidosa e explícita), realizar **cortes limpos** ao evoluir contratos, schemas e arquiteturas e reportar anomalias ao **Sentry**.
- **Proibição de Fallbacks Legados por Padrão**: Quando um contrato, schema, formato de arquivo pericial ou fluxo arquitetural for substituído, o caminho antigo DEVE ser integralmente removido na mesma alteração (migrando os dados existentes de uma só vez quando necessário). Por padrão, é proibido manter parâmetros opcionais legados, leitura dupla (*dual-read*) de formatos obsoletos ou ramificações de retrocompatibilidade.
- **Proibição de Degradação Silenciosa e Engolimento de Erros**: É proibido usar blocos `try/catch` genéricos que engulam exceções (blocos vazios, retorno de valores vazios/padrão mágicos) para mascarar pré-condições violadas ou acoplamento indevido entre módulos. Se uma pré-condição, dependência ou invariante falhar, o sistema DEVE lançar uma exceção clara imediatamente para que a falha seja capturada nos testes, no CI ou no Sentry.
- **Observabilidade Obrigatória no Sentry**: Toda funcionalidade nova ou refatorada no aplicativo, geradores periciais ou serviços de sincronização/rede DEVE integrar o relator oficial de erros do repositório para reportar imediatamente ao Sentry qualquer comportamento inesperado, falha de integridade/invariante ou anomalia HTTP definitiva (com rastreamento completo de `StackTrace`), sendo proibido esconder falhas apenas em `print`/`debugPrint` ou logs locais. Mesmo quando uma contingência explícita (*escape hatch*) for autorizada, seu acionamento anômalo DEVE ser reportado ao Sentry.
- **Exceção Explícita (*Escape Hatch*)**: Fallbacks (sejam de compatibilidade ou dentro da lógica de negócios) e degradações graciosas **SÓ** podem ser implementados quando **explicitamente solicitados pelo usuário** para um caso específico. Agentes autônomos jamais devem introduzir fallbacks por iniciativa própria; na dúvida se um cenário exige fallback ou erro explícito, o padrão é falhar explicitamente ou perguntar ao usuário.
- **Honestidade de Relato (Fail-Fast na Comunicação)**: Seja estritamente honesto em respostas, descrições de PR, diagnósticos e revisões: destaque com proeminência qualquer falha conhecida, lacuna de teste, verificação não executada ou pendente, efeito colateral fora do escopo ou dado ausente/parcial — nunca os omita nem minimize para aparentar sucesso. Trate *"testes passaram"* como fato restrito ao que foi exercitado, jamais como prova absoluta de ausência de defeitos.

## IX. Operação Offline-First e Integridade Pericial Criptográfica
O Fixalog é uma ferramenta de auditoria técnica e emissão de laudos periciais em ambientes remotos de montanha:
- **100% Offline-First**: Todas as funcionalidades de coleta, catalogação, compressão de mídia e geração de relatórios devem operar integralmente sem conexão à internet, com persistência local confiável.
- **Verificabilidade e Cadeia de Custódia**: A geração de pacotes periciais (EPUB 3 com assinatura digital XML-DSig X.509, sumários executivos em PDF e metadados Protobuf/GPS) deve preservar estritamente a integridade criptográfica e o determinismo dos artefatos gerados.

## X. Responsividade Inegociável da UI e Execução Pesada em Background (Orçamento de Meio Frame)
O Isolate principal de interface gráfica (UI Isolate do Flutter) **JAMAIS** deve executar trabalho síncrono que exceda o orçamento de **meio frame (`~8ms` a 60fps / `~4ms` a 120fps)**, mantendo margem folgada abaixo do limite de um frame para garantir fluidez em campo.
- **Processamento Pericial e de Mídia em Background**: Qualquer operação que possa exceder meio frame — como compressão/transcodificação de fotos e vídeos, cálculo de hashes SHA-256, assinatura criptográfica XML-DSig/X.509, montagem de pacotes ZIP/EPUB 3, renderização de PDFs ou migrações/consultas pesadas em lote — DEVE obrigatoriamente ser executada em background (`Isolate.run`, workers dedicados ou processos nativos assíncronos).
- **Feedback de Progresso e Cancelamento**: Operações periciais longas devem manter a UI responsiva com indicadores claros de progresso e atualização de estado coalescida no Riverpod.

## XI. Governança de Propostas de Melhoria do Aresta (PMAs) e Pull Requests
- **PMA Aprovada antes de Funcionalidades Novas**: é proibido iniciar mudanças OpenSpec ou código de funcionalidades novas ou mudanças de contratos sem uma `PMA-NNNN` aprovada e integrada na branch `main` em `aresta_api/pmas/` (sem campo `Status` de exceção como `Rascunho` ou `Rejeitada`). Caso não exista PMA aprovada, interrompa e conduza `/explorar-pma` (seguido de `/grill-me` e `/propor-pma`).
- **Via Rápida para Correções**: bugfixes, issues do Sentry/Robô Caótico, otimizações internas e refatorações sem alterar produto dispensam PMA (sendo o OpenSpec técnico opcional), mas exigem TDD e envio via Pull Request (sem `git push` direto na `main`).

## XII. Fronteiras de Repositório e Contratos Canônicos Obrigatórios em `aresta_api`
- **Confinamento de Infraestrutura de Backend em `aresta_backend`**: É estritamente proibido manter diretórios `supabase/` ou `cloudflare/` (migrations PostgreSQL, Edge Functions, Cloudflare Workers ou regras de sync) em `fixalog` ou em qualquer repositório cliente fora de `aresta_backend`.
- **Fonte Única de Contratos em `aresta_api`**: Toda comunicação entre processos ou servidores próprios do ecossistema (REST/OpenAPI 3.1 em `aresta_api/openapi/`, esquemas binários `.proto` em `aresta_api/proto/` e schemas SQLite/D1 compartilhados entre processos em `aresta_api/sql/`, ressalvadas tabelas SQLite estritamente internas de estado local do dispositivo) DEVE estar registrada e compilada no submódulo `aresta_api`.
- **Zero Duplicação Manual de Transporte**: Qualquer nova integração HTTP/REST ou evolução de contrato binário no `fixalog` DEVE consumir exclusivamente as constantes de rotas/servidores e os DTOs/Protobufs gerados em `aresta_api/openapi/generated/dart/` e `aresta_api/proto/generated/dart/`. *(A convergência dos `.proto` legados locais de `app/protos/` ocorrerá sob PMA dedicada do Fixalog).*

---
> **Nota para Agentes Autônomos**: Vocês estão estritamente obrigados a considerar este documento como diretriz de mais alta prioridade ao planejar arquitetura, sugerir refatorações, ou implementar novas rotinas (incluindo o uso do OpenSpec). Seja rigorosamente honesto em todas as suas respostas e relatórios: jamais oculte ou suavize limitações, etapas incompletas, chamadas pendentes ou contraevidências para entregar uma narrativa de sucesso.
