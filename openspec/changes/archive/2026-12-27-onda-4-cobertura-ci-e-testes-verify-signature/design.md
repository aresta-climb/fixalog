# Design

## Context

Veja `proposal.md` para a motivação desta Onda 4. A medição real de baseline sobre a Onda 3 (`flutter test --coverage`) demonstrou **97,15%** de cobertura efetiva (`8.781 / 9.039` linhas em `66` arquivos autorais não gerados de `app/lib/`, com `52/66` arquivos em `100%` e `0` arquivos autorais ausentes do `lcov.info`). Os ~2,85% restantes correspondem majoritariamente aos adaptadores finos de plugins nativos introduzidos na Onda 2, ao bootstrap `main()` e a ramificações residuais de UI do wizard.

## Goals / Non-Goals

**Goals:**
- Garantir execução contínua de `flutter test --coverage` e verificação automatizada do limiar LCOV em `.github/workflows/pr-code-validator.yml`.
- Implementar o verificador LCOV em Dart puro (`app/tool/release_tools/verificar_cobertura_lcov.dart`) sem dependências externas nem ferramentas específicas de SO (como `lcov`/`bc`/`awk`), com espelho 1:1 em `app/test/tool/release_tools/verificar_cobertura_lcov_test.dart`.
- Criar suíte `unittest` determinística (`tests/test_verify_signature.py`) exercitando `verify_signature.py` com chaves ECDSA P-256 e RSA geradas em memória via `cryptography` e execução real da CLI.
- Proteger as novas etapas de CI com teste arquitetural em `app/test/architecture/conformidade_testes_agents_test.dart`.

**Non-Goals:**
- Reintroduzir `ecdsa` ou qualquer outra dependência Python além de `cryptography>=51.0.1`.
- Forçar 100% artificial via exclusões de código de domínio ou mocks de adaptadores nativos nesta onda; o limiar inicial de `97.0%` atua como piso anti-regressão imediato e pode subir progressivamente conforme o wizard ganhar testes adicionais.
- Alterar fluxos de release/deploy (`build_android.yml`, `build_ios.yml`, `release_new_app_version.yml`).

## Decisions

1. **Verificador LCOV em Dart puro em `app/tool/release_tools/`** (vs. script Bash/`lcov`/`genhtml`):
   - *Racional*: já existe o padrão estabelecido de ferramentas CLI testadas em `app/tool/release_tools/` com espelho obrigatório em `app/test/tool/release_tools/` (`conformidade_testes_agents_test.dart`). Funciona identicamente em Windows (desenvolvimento local) e Linux (`ubuntu-latest` no CI), normalizando `SF:` (`\` → `/`) e sem instalar pacotes apt extras.
2. **Limiar mínimo inicial `--minimo 97.0`** (sobre baseline real de `97.15%`):
   - *Racional*: bloqueia qualquer regressão relevante já no próximo PR mantendo margem mínima segura contra variações triviais de 1-2 linhas entre ambientes Windows/Linux.
3. **Retorno `bool` e códigos de saída em `verify_signature.py`**:
   - *Racional*: `verify_pdf(pdf_path)` passa a retornar `True`/`False` (em vez de `None`) e o entrypoint `__main__` encerra com `sys.exit(0)` (válido), `sys.exit(1)` (inválido/erro) ou `sys.exit(2)` (uso sem argumento), mantendo todas as mensagens de saída e a assinatura pública `verify_pdf(pdf_path)`.
4. **Job paralelo `testes-python-verificador` em `pr-code-validator.yml`**:
   - *Racional*: isola o setup de Python (`actions/setup-python@6d4fd22b20465ccc0f7354476588e8df7c9ca0e0 # v7.1.0` com `cache: pip`) do job Flutter, executando em paralelo (~15s) sem aumentar o tempo total de CI do PR.

## Risks / Trade-offs

- **Diferença de separador de caminho no `lcov.info` entre Windows e Linux** → O parser normaliza todos os `\` em `/` antes de aplicar os padrões de exclusão de código gerado.
- **Execução do `pr-code-validator.yml` em PRs que não tenham `requirements.txt` alterado** → O cache nativo de `actions/setup-python` (`cache: 'pip'`, `cache-dependency-path: requirements.txt`) minimiza o tempo de instalação da roda `cryptography`.
- **Artefato temporário `app/coverage/lcov.info` gerado localmente** → Já coberto por `.gitignore` (`coverage/`) e `app/.gitignore` (`/coverage/`); o teste arquitetural não depende da existência prévia do arquivo no workspace.
