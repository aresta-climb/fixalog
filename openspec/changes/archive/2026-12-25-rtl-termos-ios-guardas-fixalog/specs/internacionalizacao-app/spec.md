## MODIFIED Requirements

### Requirement: Suporte a Escrita da Direita para a Esquerda (RTL) para Árabe
Quando o idioma ativo for Árabe (`ar`), o sistema MUST configurar a direcionalidade global como `RTL`, usando exclusivamente APIs direcionais (`*Directional`) na UI, propriedades lógicas (`border-inline-start`, `margin-inline-start`, `text-align: start`) e `<spine page-progression-direction="rtl">` nos laudos EPUB 3, proibindo `letterSpacing` em `app/lib/` e `letter-spacing` no CSS do EPUB para preservar ligaduras cursivas.

#### Scenario: Ativação do idioma Árabe na interface
- **WHEN** o idioma ativo do aplicativo é definido como Árabe (`ar`)
- **THEN** a árvore de widgets assume direção `TextDirection.rtl`, espelhando espaçamentos, alinhamentos, bordas e posicionamentos via APIs direcionais
- **THEN** o EPUB 3 gerado utiliza `border-inline-start`, `margin-inline-start` e `text-align: start` sem `letter-spacing`, e declara `<spine page-progression-direction="rtl">` em `OEBPS/content.opf`

#### Scenario: Troca de idioma diretamente no seletor compacto da tela de Termos de Uso
- **WHEN** o usuário no primeiro acesso toca no seletor compacto `seletor_idioma_termos` no cabeçalho dos Termos de Uso (sigla ISO + nome autônimo, sem bandeiras) e escolhe Árabe (`ar`), Italiano (`it`) ou Neerlandês (`nl`)
- **THEN** o aplicativo atualiza imediatamente a direção de layout, os textos da tela e o Markdown dos Termos/Política de Privacidade, persistindo o idioma selecionado no SQLite

## ADDED Requirements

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
