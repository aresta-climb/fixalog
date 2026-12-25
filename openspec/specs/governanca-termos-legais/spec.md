# governanca-termos-legais Specification

## Purpose
Define a governança automatizada e o versionamento criptográfico (SHA-256) dos documentos legais de Termos de Uso e Política de Privacidade do Fixalog via ferramenta de linha de comando e esteira de CI/CD.

## Requirements

### Requirement: Atualização Automática de Versão Legal via CLI
O sistema DEVE (MUST) prover uma biblioteca independente de linha de comando (`ferramentas/atualizador_legal`) para calcular hashes SHA-256 normalizados (`\r\n` para `\n`) dos documentos de termos e política do Fixalog, extrair e validar a data de vigência canônica em `pt-BR` e gerar o arquivo `app/lib/core/constantes/versao_legal.g.dart`.

#### Scenario: Detecção de alterações nos documentos Markdown
- **WHEN** o utilitário CLI é executado e o hash SHA-256 normalizado de `termos-de-uso-fixalog.md` ou de `politica-de-privacidade-fixalog.md` difere dos hashes gravados, estando ambos com a mesma data de vigência válida em português
- **THEN** o utilitário incrementa a constante inteira `kVersaoLegal`
- **THEN** o utilitário grava `kDataUltimaAtualizacaoLegal` com a data ISO (`YYYY-MM-DD`) extraída dos documentos canônicos `pt-BR`
- **THEN** o utilitário grava o novo mapa `kHashesLegais` com os respectivos hashes SHA-256 normalizados no arquivo de saída

#### Scenario: Execução sem alterações nos documentos
- **WHEN** o utilitário CLI é executado e os hashes calculados (com equivalência entre `\r\n` e `\n`) e `kDataUltimaAtualizacaoLegal` já correspondem ao conteúdo e à data de vigência canônica
- **THEN** o utilitário mantém o arquivo inalterado e encerra com código de sucesso retornando `false`

#### Scenario: Atualização exclusiva de tradução ou correção de data preserva `kVersaoLegal`
- **WHEN** os documentos canônicos `pt-BR` mantêm os mesmos hashes normalizados, mas alguma tradução muda ou `kDataUltimaAtualizacaoLegal` difere da data canônica
- **THEN** o utilitário atualiza `kHashesLegais` e `kDataUltimaAtualizacaoLegal` mantendo `kVersaoLegal` inalterado

#### Scenario: Falha rápida diante de data ausente, inválida ou divergente entre Termos e Política
- **WHEN** `termos-de-uso-fixalog.md` ou `politica-de-privacidade-fixalog.md` omite data de vigência válida, declara data inexistente no calendário ou apresenta datas divergentes entre si
- **THEN** o utilitário lança exceção explícita (`FormatException` ou `StateError`) e não sobrescreve `versao_legal.g.dart`

### Requirement: Workflow de Sincronização Contínua em CI/CD
O repositório DEVE (MUST) conter uma automação no GitHub Actions (`.github/workflows/atualizar_termos_legais.yml`) para atualizar o submódulo de termos e disparar a atualização de versão legal.

#### Scenario: Disparo do workflow de atualização
- **WHEN** o evento de `repository_dispatch` (tipo `update-legal-terms`) ou disparo manual (`workflow_dispatch`) é recebido
- **THEN** o workflow atualiza o submódulo git `legal/repo`
- **THEN** o workflow executa a biblioteca CLI `ferramentas/atualizador_legal`
- **THEN** o workflow comita e envia as alterações geradas caso haja modificações
