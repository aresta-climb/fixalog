# Tasks

## 1. Contratos Canônicos e Testes (Red)

- [x] 1.1 Sincronizar byte a byte `app/lib/core/contratos/identidade_perfil.g.dart` e `app/lib/core/contratos/midia_perfil.g.dart` a partir de `aresta_api/openapi/generated/dart/`.
- [x] 1.2 Atualizar `app/test/core/services/autenticacao_nuvem_service_test.dart`, `app/test/core/services/coordenador_carencia_exclusao_test.dart`, `app/test/fakes/autenticacao_nuvem_service_fake_test.dart`, `app/test/features/identity/viewmodels/identity_form_view_model_test.dart` e `app/test/features/identity/views/identity_setup_screen_test.dart` (Red) para `https://perfil.arestaclimb.com/{autor_id}/avatar.webp`, incluindo cobertura para `baseUrl: urlMidia` em loopback e rejeição da URL legada `serving.arestaclimb.com/perfil/`.

## 2. Implementação e Documentação (Green)

- [x] 2.1 Atualizar `app/lib/core/services/autenticacao_nuvem_service.dart` movendo a resolução de `base`/`urlMidia` para antes de `avatarResolvido` e repassando `baseUrl: urlMidia` em `extrairEnderecoMidiaPerfilDeUrl`.
- [x] 2.2 Atualizar `README.md` com o novo endereço `perfil.arestaclimb.com/{autor_id_publico}/avatar.webp`.

## 3. Validação Completa (`fixalog`)

- [x] 3.1 Executar `flutter analyze --fatal-infos --fatal-warnings` e `flutter test` em `app/` (incluindo `paridade_contratos_aresta_api_test.dart` e suíte completa), confirmando 100% verde.
