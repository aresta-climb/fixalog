# Tasks

## 1. Adaptadores Finos de Fronteira e Eliminação de `noSuchMethod` / `extends Fake`

- [x] 1.1 Introduzir interface `ClienteNotificacoesLocais` + `ClienteNotificacoesLocaisPlugin` em `app/lib/core/services/gerenciador_notificacao_upload_laudo.dart`, atualizar `app/test/fakes/plugin_notificacoes_locais_fake.dart` e `plugin_notificacoes_locais_fake_test.dart` removendo todos os `noSuchMethod`, e validar `flutter test test/fakes/plugin_notificacoes_locais_fake_test.dart test/core/services/gerenciador_notificacao_upload_laudo_test.dart`.
- [x] 1.2 Introduzir fronteiras finas `MotorFfmpeg` em `video_transcoder_service.dart`, `CompressorImagemNativo` em `media_compressor_service.dart`, `ClienteSeletorArquivo` em `seletor_documento_service.dart` e `ServicoLocalizacaoNativa` em `app/lib/core/services/servico_localizacao_nativa.dart` (com espelho `app/test/core/services/servico_localizacao_nativa_test.dart`), criar seus Fakes oficiais espelhados em `app/test/fakes/` (`motor_ffmpeg_fake.dart`, `compressor_imagem_nativo_fake.dart`, `cliente_seletor_arquivo_fake.dart`, `servico_localizacao_nativa_fake.dart`, `pacote_assets_fake.dart`) e verificar seus testes `*_fake_test.dart`.
- [x] 1.3 Migrar `media_compressor_service_test.dart`, `video_transcoder_service_test.dart`, `seletor_documento_service_test.dart`, `session_bundle_manager_test.dart`, `wizard_state_controller_test.dart`, `wizard_screen_test.dart`, `epub_packager_service_test.dart`, `protocol_parser_test.dart`, `overflow_multilingue_test.dart` e `tela_termos_de_uso_test.dart` para os Fakes oficiais e instâncias reais sem `extends Fake`, `noSuchMethod` nem mutação de `*Platform.instance`, verificando todos esses testes.

## 2. Unificação de Fakes em `app/test/fakes/` e Eliminação de Fakes Internos/Duplicados

- [x] 2.1 Mover `autenticacao_nuvem_service_fake.dart` (+ `_test.dart`) e `sincronizador_nuvem_service_fake.dart` (+ `_test.dart`) para `app/test/fakes/`, atualizar todos os imports no repositório e enriquecer `MediaCompressorServiceFake`, `CryptoServiceFake` e `ClienteHttpFixalogNuvemFake` (atualizando seus `*_fake_test.dart`).
- [x] 2.2 Eliminar Fakes de serviços internos e cópias duplicadas: substituir `FakeEpubExtratorService` em `visualizador_relatorio_screen_test.dart` por `EpubExtratorService` real, `_FakeGenerationRecoveryService`/`_GenerationRecoveryServiceE2e` por `GenerationRecoveryService` real, as 2 cópias ad-hoc de `MediaCompressorServiceFake` em `generation_provider_test.dart` e `generation_flow_test.dart` pela biblioteca oficial, `_ClienteHttpNuvemCaosFake` em `fabrica_dataset_caos.dart` por `ClienteHttpFixalogNuvemFake`, subclasses de `CryptoServiceFake` em `executor_jornada_smoke_test.dart` por flags no Fake oficial, e handlers manuais de `MethodChannel` do `flutter_secure_storage` em `executor_jornada_smoke_test.dart`, `main_smoke_ci_test.dart` e `wizard_screen_test.dart` por `FlutterSecureStorage.setMockInitialValues`, além de adicionar `addTearDown` nos handlers de `MethodChannel` sem reset em `autenticacao_nuvem_service_test.dart`.

## 3. Migração de `http.MockClient` para `HttpServer` Loopback Real

- [x] 3.1 Substituir `package:http/testing.dart` (`MockClient`) por `HttpServer.bind(InternetAddress.loopbackIPv4, 0)` real com `addTearDown` determinístico em `app/test/features/feedback/services/servico_fila_feedback_test.dart` e `app/test/core/services/agendador_sincronizacao_background_test.dart`, verificando ambos os arquivos com `flutter test`.

## 4. Limpeza de `dev_dependencies`, Endurecimento da Guarda e Validação Integral

- [x] 4.1 Remover dependências `*_platform_interface` e `plugin_platform_interface` órfãs de `app/pubspec.yaml`, rodar `flutter pub get`, endurecer `app/test/architecture/conformidade_testes_agents_test.dart` proibindo `noSuchMethod`, `extends Fake`, `package:http/testing.dart`/`MockClient`, `*_fake.dart` fora de `app/test/fakes/` e classes Fake declaradas inline em `*_test.dart`, e validar `flutter analyze --fatal-infos --fatal-warnings` e `flutter test` completos em `app/`.

## Workflow follow-up

- Arquivar a mudança `onda-2-fronteiras-fakes-oficiais-e-http-server` sincronizando `openspec/specs/qualidade-e-arquitetura-testes/spec.md`.
- Commitar com DCO (`git commit -s`), enviar a branch `refactor/onda-2-fronteiras-fakes-oficiais-e-http-server` e abrir PR 2 empilhada sobre a branch da Onda 1.
