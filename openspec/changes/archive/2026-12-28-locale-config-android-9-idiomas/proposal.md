# Proposta: Declaração Nativa `android:localeConfig`, Paridade `aresta_api` e Reação Completa a `didChangeLocales` (`PMA-0055` — PR 6a)

## Governança PMA
- **PMA aprovada**: `PMA-0055` (`aresta_api/pmas/PMA-0055-internacionalizacao-web-emails-lojas-ecossistema.md` + `aresta_api/pmas/anexos/PMA-0055-anexo-tecnico.md`, seção 4.4 e seção 6 — Fatia PR 6a).
- **Dependência de contrato**: `aresta-climb/aresta_api#66` (`catalogoIdiomasOficiaisAresta` em `openapi/generated/dart/idiomas_oficiais.dart` e `DadosOtpEmailAuth` em `openapi/generated/dart/perfil.dart`).

## Por quê
1. **Preferência de idioma por aplicativo no Android 13+**: o Fixalog já suporta integralmente os 9 idiomas oficiais na UI (`slang`), protocolos YAML, laudos EPUB 3 e permissões iOS (`InfoPlist.strings`), mas ainda não declara `android:localeConfig="@xml/locales_config"` no `AndroidManifest.xml`, impedindo que o usuário configure o idioma do Fixalog diretamente nas Configurações nativas do Android 13+.
2. **Reação completa em runtime sem perder estado de campo**: como `MainActivity` declara `android:configChanges="...|locale|layoutDirection|..."`, o Android 13+ despacha `didChangeLocales` sem recriar a `Activity`. Para evitar estados híbridos com casca traduzida e conteúdo congelado no idioma antigo, é necessário: (a) encaminhar `WidgetsBindingObserver.didChangeLocales` em `_FixalogAppState` para `ControladorIdiomaAtivo.sincronizarComLocalesSistema` (com preservação de `_ultimosLocalesSistema` e reset determinístico de `_selecionadoManualmente` em rebuilds); (b) recarregar os documentos legais Markdown em `TelaTermosDeUso` quando `idiomaAtivoProvider` mudar; e (c) relocalizar o protocolo ativo em `WizardStateController` / `WizardScreen` preservando integralmente respostas, ramos injetados, listas, mídias e sessão.
3. **Paridade canônica com `aresta_api`**: atualizar o submódulo `aresta_api` e os contratos espelhados `idiomas_oficiais.g.dart` e `perfil.g.dart` permite derivar `ResolvedorIdioma`, validar `locales_config.xml` e manter `ios_info_plist_l10n_test.dart` sincronizados diretamente com `catalogoIdiomasOficiaisAresta`.

## O que muda
1. Atualizar o submódulo `aresta_api` para o commit da `PMA-0055` (`aresta-climb/aresta_api#66`) e sincronizar byte-a-byte `app/lib/core/contratos/idiomas_oficiais.g.dart` e `app/lib/core/contratos/perfil.g.dart`.
2. Criar `app/android/app/src/main/res/xml/locales_config.xml` com as 9 tags BCP 47 oficiais (`pt-BR`, `en`, `es`, `fr`, `de`, `it`, `nl`, `ja`, `ar`) e declarar `android:localeConfig="@xml/locales_config"` em `<application>` no `app/android/app/src/main/AndroidManifest.xml`.
3. Criar `app/test/architecture/android_locale_config_test.dart` (removendo comentários XML antes da validação, checando `android:localeConfig`, `android:supportsRtl`, `locale`/`layoutDirection` em `android:configChanges` e paridade 1:1 com `catalogoIdiomasOficiaisAresta`) e derivar `localesIos` em `ios_info_plist_l10n_test.dart` de `catalogoIdiomasOficiaisAresta`.
4. Derivar metadados de `ResolvedorIdioma` de `catalogoIdiomasOficiaisAresta`, adicionar `ControladorIdiomaAtivo.sincronizarComLocalesSistema` (com `_ultimosLocalesSistema` e reset determinístico de `_selecionadoManualmente` em `build()`) e registrar `WidgetsBindingObserver.didChangeLocales` em `_FixalogAppState` (`app/lib/main.dart`).
5. Reagir a `idiomaAtivoProvider` em `TelaTermosDeUso` (recarregamento de Markdown com guarda de geração contra corridas assíncronas) e em `WizardScreen` / `WizardStateController.relocalizarProtocoloAtivo` (reparseando `protocolRawYaml` sem perda de respostas, ramos ou listas).

## Fora de escopo
- Fichas de loja como código (`lojas/metadados/`), contrato JSON estrito de `release_notes`, fallback `androidpublisher v3` multilíngue e workflow `sincronizar_fichas_lojas.yml` (entregues na fatia empilhada **PR 6b**).
- Alteração de laudos EPUB 3 já assinados ou documentos legais `.md` já existentes.
