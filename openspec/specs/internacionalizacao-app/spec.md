# Internacionalização e Suporte Multilinguagem do Aplicativo

## Purpose

Provê o suporte nativo e offline aos 9 idiomas oficiais do ecossistema Aresta (`pt`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`) em todas as camadas do Fixalog sobre o motor compilado `slang`, incluindo detecção e persistência de idioma, adaptação de layout RTL sem `letterSpacing`, padronização tipográfica com Google Noto Sans, permissões nativas iOS localizadas, laudos EPUB 3 integralmente localizados, localização dinâmica dos protocolos YAML mantendo identificadores técnicos canônicos em inglês e guardas arquiteturais de CI.

## Requirements

### Requirement: Suporte aos 9 Idiomas Oficiais com Detecção e Fallback para Inglês
O sistema DEVE (MUST) suportar nativamente os 9 idiomas oficiais de `aresta_api` (`pt`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`) com negociação hierárquica BCP 47 e motor compilado `slang` (`base_locale: pt-BR`), sem desvios condicionais inline por idioma nem detecção artificial de ambiente de teste em código de produção. Sem preferência salva no SQLite, o sistema MUST selecionar o idioma do SO se suportado, ou Inglês (`en`) como fallback padrão.

#### Scenario: Primeiro acesso com sistema operacional em idioma suportado
- **WHEN** o usuário abre o aplicativo pela primeira vez em um dispositivo configurado em Francês (`fr`), Italiano (`it-IT`), Holandês (`nl-NL`) ou Japonês (`ja`)
- **THEN** o aplicativo inicializa e renderiza toda a interface no idioma correspondente do dispositivo sem exigir traduções parciais ou fallbacks em inglês

#### Scenario: Primeiro acesso com sistema operacional em idioma não suportado
- **WHEN** o usuário abre o aplicativo pela primeira vez em um dispositivo configurado em Coreano (`ko`) ou Chinês (`zh`)
- **THEN** o aplicativo aplica o fallback padrão e renderiza toda a interface em Inglês (`en`)

### Requirement: Persistência e Troca Reativa de Idioma em Tempo de Execução
O sistema DEVE (MUST) persistir o código de idioma escolhido pelo usuário no banco de dados local SQLite (`configuracao_app`), sincronizar com o perfil remoto autenticado quando houver sessão ativa e atualizar imediatamente toda a interface (`TranslationProvider`), os protocolos carregados e os documentos legais nos 9 idiomas sem exigir reinicialização do aplicativo.

#### Scenario: Alteração manual de idioma na aba de Configurações
- **WHEN** o usuário seleciona Espanhol (`es`), Italiano (`it`) ou Holandês (`nl`) no seletor de idioma da tela de Configurações
- **THEN** o sistema grava o código correspondente no SQLite, atualiza imediatamente todas as telas e menus sem strings hardcoded de outro idioma e agenda a sincronização do idioma preferido no perfil remoto

#### Scenario: Restauração do idioma escolhido ao reabrir o aplicativo
- **WHEN** o usuário que havia selecionado Alemão (`de`) ou Italiano (`it`) fecha e abre novamente o aplicativo
- **THEN** o sistema lê a preferência persistida no SQLite e inicializa no idioma salvo, ignorando o idioma padrão do sistema operacional

### Requirement: Suporte a Escrita da Direita para a Esquerda (RTL) para Árabe
Quando o idioma ativo for Árabe (`ar`), o sistema MUST configurar a direcionalidade global como `RTL`, usando exclusivamente APIs direcionais (`*Directional`) na UI, propriedades lógicas (`border-inline-start`, `margin-inline-start`, `text-align: start`) e `<spine page-progression-direction="rtl">` nos laudos EPUB 3, proibindo `letterSpacing` em `app/lib/` e `letter-spacing` no CSS do EPUB para preservar ligaduras cursivas.

#### Scenario: Ativação do idioma Árabe na interface
- **WHEN** o idioma ativo do aplicativo é definido como Árabe (`ar`)
- **THEN** a árvore de widgets assume direção `TextDirection.rtl`, espelhando espaçamentos, alinhamentos, bordas e posicionamentos via APIs direcionais
- **THEN** o EPUB 3 gerado utiliza `border-inline-start`, `margin-inline-start` e `text-align: start` sem `letter-spacing`, e declara `<spine page-progression-direction="rtl">` em `OEBPS/content.opf`

#### Scenario: Troca de idioma diretamente no seletor compacto da tela de Termos de Uso
- **WHEN** o usuário no primeiro acesso toca no seletor compacto `seletor_idioma_termos` no cabeçalho dos Termos de Uso (sigla ISO + nome autônimo, sem bandeiras) e escolhe Árabe (`ar`), Italiano (`it`) ou Neerlandês (`nl`)
- **THEN** o aplicativo atualiza imediatamente a direção de layout, os textos da tela e o Markdown dos Termos/Política de Privacidade, persistindo o idioma selecionado no SQLite

### Requirement: Padronização Tipográfica Universal Offline com Google Noto Sans
O sistema DEVE (MUST) embutir localmente nos assets do aplicativo as fontes da família Google Noto Sans (`NotoSans` para escrita latina, `NotoSansArabic` para árabe e `NotoSansJP` para japonês) e aplicá-las como padrão tipográfico unificado da interface no Android e no iOS.

#### Scenario: Renderização de caracteres CJK, Árabes e Latinos sem conexão à internet
- **WHEN** o aplicativo é executado em modo avião nos idiomas Japonês (`ja`), Árabe (`ar`) ou Alemão (`de`)
- **THEN** todos os textos da interface são renderizados utilizando as fontes `NotoSans` locais sem depender de download de fontes pela rede

### Requirement: Protocolos YAML com IDs Canônicos em Inglês e Dicionários por Idioma
O motor de protocolos DEVE (MUST) manter uma definição estrutural única por protocolo com identificadores técnicos canônicos em inglês (`id` de protocolo, blocos, passos, conteúdos e `valor` de opções) e injetar os textos humanos a partir dos 45 dicionários em `assets/protocols/i18n/<locale>/` cobrindo todos os 9 idiomas oficiais, reportando falhas inesperadas de leitura ao `RegistroLogger` (Sentry).

#### Scenario: Carregamento de protocolo no idioma ativo preservando IDs canônicos
- **WHEN** um usuário com idioma ativo em Japonês (`ja`), Italiano (`it`) ou Holandês (`nl`) inicia o protocolo de abertura de vias e preenche os campos
- **THEN** o Wizard exibe todos os títulos, rótulos e opções traduzidos no idioma ativo
- **THEN** o manifesto Protobuf `Registro` armazena exclusivamente os identificadores técnicos canônicos em inglês

#### Scenario: Fallback de tradução em protocolo YAML
- **WHEN** um campo de protocolo não possui tradução cadastrada no dicionário do idioma ativo
- **THEN** o parser utiliza o texto de fallback em Inglês (`en`) sem interromper o carregamento do protocolo

### Requirement: Paridade Completa do Motor `slang`, Protocolos e Laudos sem Desvios Inline
Todas as telas, ViewModels, serviços de relatório (`EpubDocumentBuilder` e `ConstrutorArvoreRelatorio`) e plurais de quantidade MUST consumir exclusivamente as traduções compiladas do `slang` (sem desvios `ehPt` nem textos hardcoded em português ou inglês), validados por testes de paridade nos 9 idiomas sem chaves faltantes, vazias ou órfãs.

#### Scenario: Geração de laudo EPUB 3 em Italiano, Holandês e Árabe sem textos presos em português
- **WHEN** `EpubDocumentBuilder` gera o XHTML de um laudo (completo ou resumido) em `it`, `nl` ou `ar`
- **THEN** todos os rótulos, cabeçalhos, link de retorno (sem seta direcional fixa no texto) e sufixo de versão resumida vêm exclusivamente das traduções compiladas do `slang` para aquele idioma, preservando `lang` e `dir="rtl"` no árabe e sem alterar laudos já assinados anteriormente

#### Scenario: Validação de paridade integral nos 9 idiomas em CI
- **WHEN** a suíte `app/test/architecture/l10n_parity_test.dart` é executada
- **THEN** confirma paridade exata de chaves e placeholders nos 9 idiomas do `slang` (zero chaves vazias ou órfãs sem uso em `app/lib/`), cobertura completa dos 45 dicionários de protocolos YAML e presença dos 18 documentos legais com aviso de prevalência `pt-BR` nos 8 idiomas traduzidos

### Requirement: Permissões Nativas iOS Localizadas nos 9 Idiomas
O aplicativo iOS MUST fornecer `app/ios/Runner/<locale>.lproj/InfoPlist.strings` para os 9 idiomas oficiais (`pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`), registrar `CFBundleLocalizations` em `Info.plist` (com fallbacks raiz em inglês alinhados a `developmentRegion = en`) e vincular o grupo `InfoPlist.strings` no `project.pbxproj` com quotação OpenStep válida, localizando as 7 chaves `*UsageDescription` com valores não vazios.

#### Scenario: Validação das 7 chaves nativas iOS nos 9 idiomas em CI
- **WHEN** a suíte arquitetural `ios_info_plist_l10n_test.dart` é executada
- **THEN** confirma `CFBundleLocalizations` com os 9 locales em `Info.plist`, integridade e quotação OpenStep das referências de `InfoPlist.strings` em `project.pbxproj` e sintaxe estrita das 7 chaves `*UsageDescription` válidas e não vazias nos 9 `.lproj`

### Requirement: Guardas Arquiteturais de CI e Integridade Visual Multilíngue
A suíte arquitetural em `app/test/architecture/` MUST bloquear regressões de `letterSpacing`, desvios inline por idioma em todo `app/lib/`, APIs físicas não direcionais (Flutter e CSS EPUB) e falhas de paridade iOS, além de verificar ausência de `RenderFlex overflowed` nas telas centrais nos idiomas críticos (`ar`, `de`, `ja`, `it`, `nl`).

#### Scenario: Renderização das telas centrais em tela estreita e escala aumentada sem overflow
- **WHEN** as telas Termos de Uso, Identidade (Etapas 1 e 2), Conta com Exclusão Agendada, Novo Protocolo, Histórico, Wizard, Visualizador de Relatório e Configurações são renderizadas com o tema de produção em `360×800` e `TextScaler.linear(1.3)` em `ar` (RTL), `de`, `ja`, `it` e `nl`
- **THEN** todas as telas renderizam sem lançar exceções de layout nem `RenderFlex overflowed`

### Requirement: Declaração nativa `android:localeConfig` e reação integral em runtime a `didChangeLocales`
O aplicativo Android MUST declarar `android:localeConfig="@xml/locales_config"` em `AndroidManifest.xml` apontando para `res/xml/locales_config.xml` em paridade 1:1 com `catalogoIdiomasOficiaisAresta`, e `_FixalogAppState`, `ControladorIdiomaAtivo`, `TelaTermosDeUso` e `WizardScreen`/`WizardStateController` MUST reagir a `didChangeLocales` sem perder rascunhos nem sobrescrever preferência manual.

#### Scenario: Manifesto Android e `locales_config.xml` espelham 1:1 o catálogo oficial de `aresta_api`
- **WHEN** a suíte arquitetural `app/test/architecture/android_locale_config_test.dart` valida `AndroidManifest.xml` (desconsiderando comentários XML) e `res/xml/locales_config.xml`
- **THEN** confirma `android:localeConfig="@xml/locales_config"` e `android:supportsRtl="true"` na tag `<application>`, presença de `locale` e `layoutDirection` em `android:configChanges` da `.MainActivity` e paridade exata (ordem, conjunto e ausência de duplicatas) entre os `<locale android:name="...">` do XML e `catalogoIdiomasOficiaisAresta.map((e) => e.codigoBcp47)`

#### Scenario: Troca de idioma por aplicativo no Android 13+ atualiza o app em runtime e sobrevive a rebuilds sem sobrescrever preferência manual
- **WHEN** o sistema operacional dispara `didChangeLocales` com `FixalogApp` montado em memória (sem preferência manual salva no SQLite)
- **THEN** `ControladorIdiomaAtivo` atualiza `_ultimosLocalesSistema` e o idioma ativo em `O(1)` (sincronizando `LocaleSettings` e `Directionality` em `ar` sem I/O SQLite), mantém esse locale caso o provider reconstrua (`build()`) e recalcula `_selecionadoManualmente` de forma determinística
- **AND** se o usuário já definiu preferência explícita no aplicativo, o idioma escolhido permanece preservado

#### Scenario: `TelaTermosDeUso` recarrega Termos e Política de Privacidade Markdown quando o idioma muda via `didChangeLocales`
- **WHEN** `TelaTermosDeUso` está montada no primeiro acesso e `idiomaAtivoProvider` muda (por `didChangeLocales`, `adotarIdiomaRemoto` ou seletor de idioma)
- **THEN** `_TelaTermosDeUsoState` recarrega `_termosMarkdown` e `_politicaMarkdown` no novo idioma com guarda contra corridas assíncronas em trocas rápidas

#### Scenario: `WizardScreen` relocaliza o protocolo ativo sem perder respostas, ramos injetados ou itens de lista
- **WHEN** o usuário está preenchendo um protocolo aberto no `WizardScreen` (com respostas, ramos selecionados e itens em `StepListaAcoes`) e `idiomaAtivoProvider` muda via `didChangeLocales`
- **THEN** `WizardStateController.relocalizarProtocoloAtivo` recarrega os textos do protocolo no novo idioma atualizando `protocol`, `queue` (preservando a ordem e os `step.id`s injetados por `ramoInjectedStepIds`) e `lists` (atualizando `tipoLabel`, `tipoIconName` e `tipo` por `tipoId`) mantendo intactos `sessionId`, `currentIndex`, `answers`, `refSelections`, `expandedListItems`, `possuiAlteracoesPendentes` e `processandoMidiasPorCampo`
