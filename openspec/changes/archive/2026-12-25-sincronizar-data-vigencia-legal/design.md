# Design

## Context

Veja `proposal.md` para a motivação. O pacote `ferramentas/atualizador_legal` é executado por `.github/workflows/atualizar_termos_legais.yml` no disparo automático vindo de `arestaclimb.com`. Atualmente calcula SHA-256 sobre bytes brutos sem normalizar `\r\n` e preenche `kDataUltimaAtualizacaoLegal` com `DateTime.now()` em UTC.

## Goals / Non-Goals

**Goals:**
- Extrair `kDataUltimaAtualizacaoLegal` diretamente das cláusulas de vigência de `termos-de-uso-fixalog.md` e `politica-de-privacidade-fixalog.md` (`pt-BR`).
- Aplicar validação *Fail-Fast* para data ausente, inválida ou divergente entre Termos e Política.
- Normalizar `\r\n` → `\n` antes de calcular SHA-256 em todos os documentos monitorados.

**Non-Goals:**
- Alterar telas do aplicativo Flutter (`app/lib/`) ou editar manualmente `versao_legal.g.dart` antes da propagação de `arestaclimb.com`.

## Decisions

1. **Extração determinística da data em `pt-BR` (`extrairDataVigenciaIso`)**:
   - Decisão: Analisar o texto canônico via regex (`entra(m) em vigor a partir de <dia> de <mês> de <ano>` / `entra(m) em vigor em ...`) validando o calendário com `DateTime.utc(ano, mes, dia)`.
   - Alternativa descartada: Manter `DateTime.now()` como fallback — rejeitada pelo princípio *Fail-Fast*.

2. **Normalização `\r\n` → `\n` no SHA-256**:
   - Decisão: Ler como UTF-8, normalizar `\r\n` para `\n` e aplicar SHA-256 nos bytes UTF-8 resultantes, mantendo 100% de compatibilidade com os hashes já gerados no runner Linux.

3. **Alinhamento de `kDataUltimaAtualizacaoLegal` sem bump artificial de versão**:
   - Decisão: Se os hashes canônicos permanecerem iguais mas a data registrada no `.g.dart` divergir da data canônica (ou apenas traduções mudarem), atualizar o arquivo mantendo `kVersaoLegal`.

## Risks / Trade-offs

- **[Risco] Mudança futura no texto padrão de vigência em `pt-BR`** → Mitigação: falha ruidosa imediata no CI com `FormatException`, impedindo geração silenciosa de data errada.
- **[Risco] Disparo do bot antes deste PR entrar na `main`** → Mitigação: mesclar este PR e o de `aresta_app` antes do PR de `arestaclimb.com`.
