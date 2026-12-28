# isolamento-midia-perfil-r2 Specification

## Purpose

Define o consumo canônico no aplicativo **Fixalog** dos contratos da **PMA-0057** (`identidade_perfil.g.dart` e `midia_perfil.g.dart`) sincronizados byte a byte com `aresta_api`, utilizando o domínio dedicado `https://perfil.arestaclimb.com` e validação estrita da origem de mídia em `AutenticacaoNuvemService`.

## Requirements

### Requirement: Paridade byte a byte com os contratos `identidade_perfil` e `midia_perfil` da PMA-0057
Os artefatos `app/lib/core/contratos/identidade_perfil.g.dart` e `app/lib/core/contratos/midia_perfil.g.dart` SHALL permanecer idênticos byte a byte aos arquivos gerados em `aresta_api/openapi/generated/dart/`, adotando `https://perfil.arestaclimb.com` como domínio de mídia de perfil e chaves de 2 segmentos sem prefixo `perfil/`.

#### Scenario: Teste arquitetural de paridade valida artefatos gerados da PMA-0057
- **WHEN** a suíte `paridade_contratos_aresta_api_test.dart` executa sobre o repositório
- **THEN** `identidade_perfil.g.dart` e `midia_perfil.g.dart` SHALL coincidir byte a byte com `../aresta_api/openapi/generated/dart/`

### Requirement: Validação estrita de `avatarUrl` contra `urlMidia` em `AutenticacaoNuvemService`
O método `AutenticacaoNuvemService.sincronizarPerfilNoSupabase` SHALL resolver `urlMidia` antes da validação do avatar atual e chamar `extrairEnderecoMidiaPerfilDeUrl(sessao.avatarUrl!, baseUrl: urlMidia)`, preservando avatares já hospedados na origem ativa e reimportando URLs externas OAuth ou do domínio legado `serving.arestaclimb.com/perfil/`.

#### Scenario: Avatar canônico na origem ativa é preservado sem novo upload
- **WHEN** `sincronizarPerfilNoSupabase` executa com `sessao.avatarUrl` pertencente à origem resolvida em `urlMidia` (`https://perfil.arestaclimb.com/{autor_id}/avatar.webp` ou loopback de teste)
- **THEN** o serviço SHALL preservar a URL em `public.perfis` sem executar novo download ou `PUT`

#### Scenario: URL legada `serving.arestaclimb.com/perfil/` ou externa não é tratada como canônica
- **WHEN** `sincronizarPerfilNoSupabase` recebe `sessao.avatarUrl` apontando para `https://serving.arestaclimb.com/perfil/{autor_id}/avatar.webp` ou para um provedor OAuth externo
- **THEN** `extrairEnderecoMidiaPerfilDeUrl(..., baseUrl: urlMidia)` SHALL retornar `null`, tratando a URL como externa para importação ao novo bucket
