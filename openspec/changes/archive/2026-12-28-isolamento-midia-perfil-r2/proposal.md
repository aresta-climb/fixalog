# Proposal

## Why

A **PMA-0057** aprovada na `main` do `aresta_api` isola as fotos de perfil dos escaladores no bucket dedicado `aresta-perfil` (`https://perfil.arestaclimb.com/{autor_id_publico}/avatar.webp?v={sha256}`). O aplicativo **Fixalog** precisa atualizar o submódulo `aresta_api`, sincronizar byte a byte os contratos Dart gerados (`identidade_perfil.g.dart` e `midia_perfil.g.dart`) e repassar explicitamente `baseUrl: urlMidia` em `AutenticacaoNuvemService.sincronizarPerfilNoSupabase` para validar URLs tanto em produção (`https://perfil.arestaclimb.com`) quanto em testes loopback.

## What Changes

- **Submódulo `aresta_api` e contratos sincronizados**: atualiza `aresta_api` para `f1d68d5` (`aresta-climb/aresta_api#67`) e copia byte a byte `openapi/generated/dart/{identidade_perfil,midia_perfil}.dart` para `app/lib/core/contratos/{identidade_perfil,midia_perfil}.g.dart`.
- **BREAKING — `app/lib/core/services/autenticacao_nuvem_service.dart`**: resolve `urlMidia` antes da checagem de `avatarResolvido` e passa `baseUrl: urlMidia` em `extrairEnderecoMidiaPerfilDeUrl(sessao.avatarUrl!, baseUrl: urlMidia)`.
- **Testes e documentação**: atualiza `README.md` e os testes de serviço, fake e interface de identidade para `https://perfil.arestaclimb.com/{autor_id_publico}/avatar.webp`, verificando a paridade byte a byte com `aresta_api` e a rejeição do host legado `serving.arestaclimb.com/perfil/`.

## Capabilities

### New Capabilities
- `isolamento-midia-perfil-r2`: Sincronização canônica dos contratos da PMA-0057 no Fixalog (`perfil.arestaclimb.com`, chaves de 2 segmentos) e validação estrita de origem contra `urlMidia` em `AutenticacaoNuvemService`.

### Modified Capabilities
<!-- Nenhuma capability existente em openspec/specs/ sofre alteração de requisitos. -->

## Impact

- **Governança**: Implementa a **PMA-0057** aprovada na `main` de `aresta_api` (dependente do merge de `aresta-climb/aresta_api#67`).
- **Offline-first e criptografia**: Zero alteração nos laudos locais SQLite, nas chaves ECDSA `secp256r1` ou nos certificados X.509.
