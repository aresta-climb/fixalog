# Proposal

## Why

O utilitário `ferramentas/atualizador_legal/lib/atualizador_versao_legal.dart` preenche `kDataUltimaAtualizacaoLegal` usando `DateTime.now()` em UTC no momento em que o workflow é executado, em vez de extrair a data real de vigência declarada nos documentos canônicos do Fixalog (`pt-BR`). Além disso, o cálculo do hash SHA-256 sobre bytes brutos sem normalização de quebras de linha (`\r\n` vs `\n`) gera divergências de hash entre Windows e Linux.

**Governança PEA (Dispensa PEA):** Correção técnica interna na ferramenta CLI `ferramentas/atualizador_legal`, sem criação de funcionalidade nova nem alteração de contrato em `aresta_api`.

## What Changes

- Extrair a data de vigência em formato ISO (`YYYY-MM-DD`) diretamente dos documentos canônicos `public/docs/termos-de-uso-fixalog.md` e `public/docs/politica-de-privacidade-fixalog.md` em `pt-BR`.
- Aplicar validação *Fail-Fast*: lançar erro explícito se a data de vigência estiver ausente ou inválida em qualquer documento canônico, ou se as datas entre Termos de Uso e Política de Privacidade divergirem.
- Normalizar quebras de linha (`\r\n` → `\n`) antes de calcular os hashes SHA-256 de todos os arquivos monitorados (raiz e traduções).
- Sincronizar `kDataUltimaAtualizacaoLegal` com a data de vigência canônica sem incrementar `kVersaoLegal` quando apenas traduções ou a data registrada precisarem de correção.

## Capabilities

### New Capabilities

### Modified Capabilities
- `governanca-termos-legais`: Substituir o uso de data corrente do relógio na geração de `kDataUltimaAtualizacaoLegal` pela extração e validação da data de vigência dos documentos canônicos `pt-BR`, com normalização de fim de linha no cálculo SHA-256.

## Impact

- `ferramentas/atualizador_legal/lib/atualizador_versao_legal.dart`
- `ferramentas/atualizador_legal/test/atualizador_versao_legal_test.dart`
- Workflow `.github/workflows/atualizar_termos_legais.yml` (executa o utilitário automaticamente após merges em `arestaclimb.com`)
