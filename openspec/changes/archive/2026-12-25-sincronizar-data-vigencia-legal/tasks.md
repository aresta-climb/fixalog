# Tasks

## 1. Extração da Data de Vigência e Normalização EOL (TDD)

- [x] 1.1 Escrever testes comportamentais em `ferramentas/atualizador_legal/test/atualizador_versao_legal_test.dart` cobrindo extração da data ISO dos documentos canônicos `pt-BR`, erro *Fail-Fast* para data ausente/inválida (`FormatException`), erro *Fail-Fast* para datas divergentes (`StateError`), equivalência de hashes CRLF vs LF e atualização exclusiva de data sem incrementar `kVersaoLegal`; confirmar falha inicial (*Red*) com `dart test` em `ferramentas/atualizador_legal`.
- [x] 1.2 Implementar extração/validação da data de vigência em português e normalização `\r\n` → `\n` no cálculo SHA-256 em `ferramentas/atualizador_legal/lib/atualizador_versao_legal.dart` (com docstrings em português e 100% de cobertura comportamental), verificando aprovação de `dart test` e `dart analyze --fatal-infos --fatal-warnings` em `ferramentas/atualizador_legal`.

## 2. Validação do Repositório

- [x] 2.1 Executar `flutter analyze --fatal-infos --fatal-warnings` e `flutter test` em `app/`, confirmando zero avisos e zero regressões.

## Workflow follow-up

- Arquivar a mudança OpenSpec (`openspec-archive-change`), sincronizando o delta em `governanca-termos-legais`.
- Abrir Pull Request com DCO (`-s`) e seção `## Governança PEA` (`Dispensa PEA`), aguardar CI verde e mesclar na `main` antes do PR de `arestaclimb.com`.
