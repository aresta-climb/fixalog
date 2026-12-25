## RENAMED Requirements
- FROM: `### Requirement: Suporte aos 7 Idiomas Oficiais com Detecção e Fallback para Inglês`
- TO: `### Requirement: Suporte aos 9 Idiomas Oficiais com Detecção e Fallback para Inglês`

## MODIFIED Requirements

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

### Requirement: Protocolos YAML com IDs Canônicos em Inglês e Dicionários por Idioma
O motor de protocolos DEVE (MUST) manter uma definição estrutural única por protocolo com identificadores técnicos canônicos em inglês (`id` de protocolo, blocos, passos, conteúdos e `valor` de opções) e injetar os textos humanos a partir dos 45 dicionários em `assets/protocols/i18n/<locale>/` cobrindo todos os 9 idiomas oficiais, reportando falhas inesperadas de leitura ao `RegistroLogger` (Sentry).

#### Scenario: Carregamento de protocolo no idioma ativo preservando IDs canônicos
- **WHEN** um usuário com idioma ativo em Japonês (`ja`), Italiano (`it`) ou Holandês (`nl`) inicia o protocolo de abertura de vias e preenche os campos
- **THEN** o Wizard exibe todos os títulos, rótulos e opções traduzidos no idioma ativo
- **THEN** o manifesto Protobuf `Registro` armazena exclusivamente os identificadores técnicos canônicos em inglês

#### Scenario: Fallback de tradução em protocolo YAML
- **WHEN** um campo de protocolo não possui tradução cadastrada no dicionário do idioma ativo
- **THEN** o parser utiliza o texto de fallback em Inglês (`en`) sem interromper o carregamento do protocolo

## ADDED Requirements

### Requirement: Paridade Completa do Motor `slang`, Protocolos e Laudos sem Desvios Inline
Todas as telas, ViewModels, serviços de relatório (`EpubDocumentBuilder` e `ConstrutorArvoreRelatorio`) e plurais de quantidade MUST consumir exclusivamente as traduções compiladas do `slang` (sem desvios `ehPt` nem textos hardcoded em português ou inglês), validados por testes de paridade nos 9 idiomas sem chaves faltantes, vazias ou órfãs.

#### Scenario: Geração de laudo EPUB 3 em Italiano, Holandês e Árabe sem textos presos em português
- **WHEN** `EpubDocumentBuilder` gera o XHTML de um laudo (completo ou resumido) em `it`, `nl` ou `ar`
- **THEN** todos os rótulos, cabeçalhos, link de retorno (sem seta direcional fixa no texto) e sufixo de versão resumida vêm exclusivamente das traduções compiladas do `slang` para aquele idioma, preservando `lang` e `dir="rtl"` no árabe e sem alterar laudos já assinados anteriormente

#### Scenario: Validação de paridade integral nos 9 idiomas em CI
- **WHEN** a suíte `app/test/architecture/l10n_parity_test.dart` é executada
- **THEN** confirma paridade exata de chaves e placeholders nos 9 idiomas do `slang` (zero chaves vazias ou órfãs sem uso em `app/lib/`), cobertura completa dos 45 dicionários de protocolos YAML e presença dos 18 documentos legais com aviso de prevalência `pt-BR` nos 8 idiomas traduzidos
