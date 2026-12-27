# Proposal

## Why

Embora as Ondas 1 a 3 tenham eliminado mocks mágicos, consolidado Fakes tipados de fronteira, adotado `HttpServer` loopback e migrado os testes de tela para SQLite real `:memory:`, o pipeline de validação de PRs (`.github/workflows/pr-code-validator.yml`) ainda executa apenas `flutter test` sem aferição automatizada de cobertura LCOV (`--coverage`), permitindo regressões silenciosas de cobertura. Além disso, o utilitário forense `verify_signature.py` na raiz do repositório — responsável por validar matematicamente assinaturas ECDSA SHA-256 em metadados XMP de PDFs periciais — não possui suíte de testes unitários automatizados nem verificação no CI.

> **Governança PEA — Dispensa Técnica Explícita:** Refatoração interna de qualidade de testes e CI/CD sem alteração de produto, sem mudança de contratos públicos em `aresta_api` e sem impacto na experiência do usuário final (Princípio XI do `AGENTS.md`).

## What Changes

- **Ferramenta CLI de Gate de Cobertura LCOV (`app/tool/release_tools/verificar_cobertura_lcov.dart`)**: parser determinístico de `coverage/lcov.info` em Dart puro (com espelho 1:1 em `app/test/tool/release_tools/verificar_cobertura_lcov_test.dart`) que normaliza caminhos Windows/POSIX, exclui código gerado (`.g.dart`, `.pb*.dart`, `core/l10n/generated/`, `src/rust/`), emite relatório claro dos arquivos abaixo de 100% e falha com código de saída diferente de zero quando a cobertura global ficar abaixo do limiar configurado (`97.0%`, calibrado sobre o baseline real medido de `97.15%`).
- **Suíte de Testes Python para `verify_signature.py` (`tests/test_verify_signature.py`)**: testes comportamentais usando `unittest` e `cryptography` (gerando chaves ECDSA/RSA reais e payloads PDF/XMP determinísticos) cobrindo PDF válido, adulteração de Protobuf, assinatura inválida, chave pública não-ECDSA, ausência de tags XMP, ausência de atributos `fixalog:*`, Base64 inválido, arquivo inexistente e retorno de código de saída na CLI.
- **Retorno booleano e código de saída CLI em `verify_signature.py`**: ajustar `verify_pdf(pdf_path)` para retornar `bool` (`True` para assinatura válida, `False` para falha) e propagar código de saída adequado (`0`/`1`/`2`) no bloco `__main__` sem alterar a interface de uso ou dependência (`cryptography>=51.0.1`).
- **Endurecimento do Pipeline de PR (`.github/workflows/pr-code-validator.yml`)**:
  - Atualizar a execução Flutter para `flutter test --coverage` seguido do gate `dart run tool/release_tools/verificar_cobertura_lcov.dart coverage/lcov.info --minimo 97.0`.
  - Adicionar job dedicado `testes-python-verificador` com `actions/setup-python` fixado por commit SHA-40 (`v7.1.0`), instalando `requirements.txt` e executando `python -m unittest discover -s tests -v`.
- **Guarda Arquitetural de CI (`app/test/architecture/conformidade_testes_agents_test.dart`)**: adicionar verificação automatizada garantindo que `pr-code-validator.yml` mantenha `flutter test --coverage`, o gate `verificar_cobertura_lcov.dart` e a execução da suíte Python de `verify_signature.py`.

## Capabilities

### New Capabilities
- Nenhuma (estende a capability existente `qualidade-e-arquitetura-testes`).

### Modified Capabilities
- `qualidade-e-arquitetura-testes`: adiciona requisitos de gate automatizado de cobertura LCOV no CI de PRs e cobertura unitária automatizada para o verificador forense `verify_signature.py`.

## Impact

- **Ferramentas e Testes Dart**: `app/tool/release_tools/verificar_cobertura_lcov.dart`, `app/test/tool/release_tools/verificar_cobertura_lcov_test.dart`, `app/test/architecture/conformidade_testes_agents_test.dart`.
- **Verificador Forense Python**: `verify_signature.py` e `tests/test_verify_signature.py`.
- **CI/CD**: `.github/workflows/pr-code-validator.yml`.
- **Dependências**: zero novos pacotes no `pubspec.yaml` ou `requirements.txt` (mantém exclusivamente `cryptography>=51.0.1`, sem reintroduzir `ecdsa`).
