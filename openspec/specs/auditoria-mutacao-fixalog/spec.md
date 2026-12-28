# auditoria-mutacao-fixalog Specification

## Purpose

Avaliar continuamente a força dos testes comportamentais do `fixalog` nos módulos críticos de criptografia, empacotamento EPUB/laudos, persistência e protocolo e nos arquivos alterados desde a última auditoria concluída, sob cadência condicional diária com piso semanal.

## Requirements

### Requirement: Auditoria de Mutation Testing Incremental em Dart
O repositório SHALL manter `app/tool/auditor_mutacao.dart` (com teste espelhado `app/test/tool/auditor_mutacao_test.dart`) e `.github/workflows/auditoria-mutacao-recorrente.yml` avaliando sempre os 6 módulos críticos acrescidos automaticamente dos arquivos `.dart` modificados em `app/lib/` que possuam teste espelhado 1:1 (`--base-sha`), com limiar mínimo de `80%` e cadência condicional diária com piso de 7 dias.

#### Scenario: Auditor combina módulos críticos e arquivos modificados sem duplicatas e reprova abaixo do limiar
- **WHEN** `auditor_mutacao.dart` recebe `--base-sha` ou `--arquivos-modificados` e executa os mutantes sobre os testes espelhados restaurando sempre os arquivos originais
- **THEN** o auditor reporta o Mutation Score global e cada mutante sobrevivente, retornando código `0` se score `>= 80%` e `1` caso contrário
