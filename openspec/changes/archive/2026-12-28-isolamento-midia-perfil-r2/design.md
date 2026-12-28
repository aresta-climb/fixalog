# Design

## Context

Veja `proposal.md` para o contexto da **PMA-0057**. O Fixalog mantém cópias sincronizadas em `app/lib/core/contratos/*.g.dart` verificadas byte a byte por `paridade_contratos_aresta_api_test.dart`, e resolve o host de mídia via `AutenticacaoNuvemService._resolverUrlMidiaPerfil(base)` (que retorna `urlServidorPadraoMidiaPerfil` em produção ou o endereço loopback em testes HTTP locais).

## Goals / Non-Goals

**Goals:**
- Sincronizar byte a byte `identidade_perfil.g.dart` e `midia_perfil.g.dart` com `aresta_api` (`f1d68d5`).
- Resolver `urlMidia` antes de validar `sessao.avatarUrl` em `sincronizarPerfilNoSupabase`, passando `baseUrl: urlMidia` para `extrairEnderecoMidiaPerfilDeUrl`.
- Manter 100% dos testes e `flutter analyze --fatal-infos --fatal-warnings` verdes.

**Non-Goals:**
- Não altera telas de identidade, laudos EPUB/PDF, SQLite ou criptografia ECDSA.

## Decisions

- **Ordem de resolução de `base` e `urlMidia` em `sincronizarPerfilNoSupabase`**: mover o cálculo de `base` e `urlMidia` para o topo da função (antes de `avatarResolvido`) para garantir que a validação de origem de `sessao.avatarUrl` use exatamente a mesma origem `urlMidia` empregada no `PUT`/`DELETE`, funcionando tanto em produção (`https://perfil.arestaclimb.com`) quanto em servidores HTTP loopback de teste.

## Matriz de Integração Transversal

| Ponto de Integração no Repositório | Estado Atual | Ação Obrigatória neste PR |
| :--- | :--- | :--- |
| `aresta_api` (submódulo) | Aponta para `63bcad0` | Atualizar para `f1d68d5` (PR #67) |
| `app/lib/core/contratos/{identidade_perfil,midia_perfil}.g.dart` | Cópia antiga (`serving.arestaclimb.com/perfil/`) | Sobrescrever byte a byte com `aresta_api/openapi/generated/dart/{identidade_perfil,midia_perfil}.dart` |
| `app/lib/core/services/autenticacao_nuvem_service.dart` | Chama `extrairEnderecoMidiaPerfilDeUrl(sessao.avatarUrl!)` antes de resolver `urlMidia` e sem `baseUrl` | Resolver `base`/`urlMidia` antes e passar `baseUrl: urlMidia` |
| `app/test/architecture/paridade_contratos_aresta_api_test.dart` | Exige igualdade byte a byte com `../aresta_api` | Mantido e executado como gate obrigatório |
| `app/test/core/services/autenticacao_nuvem_service_test.dart` e demais testes de identidade/fake | Usam `https://serving.arestaclimb.com/perfil/...` | Atualizar para `https://perfil.arestaclimb.com/...` e cobrir `baseUrl: urlMidia` loopback + rejeição do host legado |
| `README.md` | Cita `serving.arestaclimb.com/perfil/{autor_id_publico}/avatar.webp` | Atualizar para `perfil.arestaclimb.com/{autor_id_publico}/avatar.webp` |
| Harnesses de caos/smoke pós-build (`app/tool/`, testes caóticos) | Não exercitam URL hardcoded de avatar em `serving.arestaclimb.com/perfil/` | `N/A` para novos casos de caos (sem alteração de telas/laudos); jornada HTTP local coberta em `autenticacao_nuvem_service_test.dart` |

## Risks / Trade-offs

- **[Dessincronização entre `aresta_api` e `app/lib/core/contratos/*.g.dart`]** → Bloqueada automaticamente pelo teste arquitetural `paridade_contratos_aresta_api_test.dart`.
