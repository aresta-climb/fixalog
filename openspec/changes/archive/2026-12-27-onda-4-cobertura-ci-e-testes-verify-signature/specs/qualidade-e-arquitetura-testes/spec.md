## ADDED Requirements

### Requirement: Gate Automatizado de Cobertura LCOV no Pipeline de Pull Requests
O pipeline de validação de Pull Requests MUST executar a suíte Flutter com `--coverage` e validar o relatório LCOV excluindo código gerado, falhando automaticamente quando a cobertura global ficar abaixo do limiar configurado.

#### Scenario: Bloqueio de regressão de cobertura no validador de PR
- **WHEN** o pipeline de validação de PRs executa `flutter test --coverage` e aciona o verificador LCOV
- **THEN** arquivos gerados (`.g.dart`, `.pb*.dart`, `core/l10n/generated/`, `src/rust/`) são excluídos do cálculo e a execução falha com código de saída diferente de zero se a cobertura global cair abaixo do mínimo estabelecido

#### Scenario: Relatório claro de arquivos abaixo de 100% na CLI de cobertura
- **WHEN** o verificador LCOV processa um arquivo `lcov.info` contendo linhas descobertas
- **THEN** o verificador exibe o percentual global, lista os arquivos abaixo de 100% ordenados por linhas descobertas e retorna zero apenas quando o percentual atingir ou superar o limiar mínimo

### Requirement: Cobertura Unitária Automatizada para o Verificador Forense Python
O utilitário forense `verify_signature.py` MUST possuir suíte automatizada de testes unitários em Python executada no pipeline de validação de PRs, cobrindo assinaturas ECDSA válidas, adulteração, chaves inválidas e entradas malformadas.

#### Scenario: Validação positiva e negativa do verificador de assinaturas ECDSA no CI
- **WHEN** o pipeline de validação de PRs executa a suíte `unittest` sobre `verify_signature.py`
- **THEN** cenários de PDF assinado legitimamente retornam verdadeiro (saída `0`) e cenários de payload adulterado, assinatura inválida, chave RSA não-ECDSA, XMP ausente, atributos `fixalog:*` ausentes, Base64 corrompido ou arquivo inexistente retornam falso (saída não zero)
