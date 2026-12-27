# Tasks

## 1. Ferramenta CLI de Gate de Cobertura LCOV (TDD + Espelhamento 1:1)

- [x] 1.1 Criar em TDD o teste espelhado `app/test/tool/release_tools/verificar_cobertura_lcov_test.dart` e a ferramenta `app/tool/release_tools/verificar_cobertura_lcov.dart` (com cabeçalho SPDX MPL-2.0, normalização Windows/POSIX, exclusão de código gerado e limiar `--minimo`), validando com `flutter test test/tool/release_tools/verificar_cobertura_lcov_test.dart` e execução sobre `coverage/lcov.info` real.

## 2. Testes Unitários Python para `verify_signature.py`

- [x] 2.1 Ajustar `verify_signature.py` para retornar `bool` em `verify_pdf` com códigos de saída CLI (`0`/`1`/`2`) preservando `cryptography>=51.0.1` e criar a suíte `tests/test_verify_signature.py` cobrindo PDF válido, adulteração, chave RSA, XMP/atributos ausentes, Base64 corrompido, arquivo inexistente e CLI, validando com `python -m unittest discover -s tests -v`.

## 3. Pipeline de PR e Guarda Arquitetural de CI

- [x] 3.1 Atualizar `.github/workflows/pr-code-validator.yml` para executar `flutter test --coverage` + gate `verificar_cobertura_lcov.dart --minimo 97.0` e adicionar o job `testes-python-verificador` com `actions/setup-python` fixado em SHA-40 (`v7.1.0`), reforçando `app/test/architecture/conformidade_testes_agents_test.dart` e validando `flutter analyze --fatal-infos --fatal-warnings`, `flutter test --coverage`, `dart run tool/release_tools/verificar_cobertura_lcov.dart coverage/lcov.info --minimo 97.0` e `python -m unittest discover -s tests -v`.

## Workflow follow-up

- Sincronizar os requisitos adicionados em `openspec/specs/qualidade-e-arquitetura-testes/spec.md` e arquivar a mudança `onda-4-cobertura-ci-e-testes-verify-signature`.
- Commitar com DCO (`git commit -s`), enviar a branch `refactor/onda-4-cobertura-ci-e-testes-verify-signature` e abrir PR 4 empilhada sobre a branch da Onda 3.
