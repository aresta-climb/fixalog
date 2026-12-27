# Proposal

## Why

Mesmo após a Onda 1 remover `mocktail` e os testes pulados com `skip:`, a suíte ainda contém equivalentes de mocks mágicos em Dart (`noSuchMethod` em `FakeFFmpegKitPlatform` e `PluginNotificacoesLocaisFake`, e `extends Fake` em 7 arquivos de teste), Fakes ad-hoc duplicados que isolam serviços internos reais (`FakeEpubExtratorService`, `_FakeGenerationRecoveryService`, `_GenerationRecoveryServiceE2e`, 3 cópias de `MediaCompressorServiceFake`, `_ClienteHttpNuvemCaosFake`, subclasses de `CryptoServiceFake`), vazamento de singletons `*.instance` sem restauração no `tearDown` e uso de `http.MockClient` em vez de `HttpServer` loopback real.

**Governança PEA — Dispensa Técnica:** Esta mudança trata-se exclusivamente de refatoração interna de fronteiras de teste, Fakes oficiais e testes de rede loopback, sem alterar comportamento de produto ou contratos externos, estando dispensada de PEA conforme o Princípio XI do `AGENTS.md`. Esta é a **Onda 2 (PR 2 de 4)** do plano estruturado de conformidade da suíte de testes.

## What Changes

- Encapsulamento das fronteiras externas de plugins de superfície extensa atrás de adaptadores finos próprios em `app/lib/` (com espelho 1:1 em `app/test/`): notificações locais (`ClienteNotificacoesLocais`), FFmpeg/FFprobe (`MotorFfmpeg`), compressão nativa de imagem (`CompressorImagemNativo`), geolocalização (`ServicoLocalizacaoNativa`) e seletor nativo de arquivos (`ClienteSeletorArquivo`), eliminando 100% de `noSuchMethod`, `extends Fake` e mutações globais de `*Platform.instance`.
- Unificação canônica de todas as bibliotecas `test-only` de Fakes sob `app/test/fakes/` (movendo `autenticacao_nuvem_service_fake.dart` e `sincronizador_nuvem_service_fake.dart` de `app/test/core/services/`), com novos Fakes tipados e espelhados (`*_fake_test.dart`): `motor_ffmpeg_fake.dart`, `compressor_imagem_nativo_fake.dart`, `servico_localizacao_nativa_fake.dart`, `cliente_seletor_arquivo_fake.dart` e `pacote_assets_fake.dart` (estendendo `CachingAssetBundle`).
- Eliminação de todos os Fakes de código interno e cópias ad-hoc inline: uso das implementações reais de `EpubExtratorService` e `GenerationRecoveryService`, consolidação das 3 versões de `MediaCompressorServiceFake` na biblioteca oficial, reutilização de `ClienteHttpFixalogNuvemFake` em `fabrica_dataset_caos.dart`, flags configuráveis em `CryptoServiceFake` no lugar de subclasses inline, e substituição de handlers manuais de `MethodChannel` do `flutter_secure_storage` por `FlutterSecureStorage.setMockInitialValues`.
- Migração de `http.MockClient` (`package:http/testing.dart`) para `HttpServer` loopback real (`127.0.0.1:0`) em `servico_fila_feedback_test.dart` e `agendador_sincronizacao_background_test.dart`, com dreno e fechamento determinístico em `addTearDown`.
- Remoção dos pacotes `*_platform_interface` e `plugin_platform_interface` órfãos de `dev_dependencies` em `app/pubspec.yaml` e endurecimento de `app/test/architecture/conformidade_testes_agents_test.dart` para proibir `noSuchMethod`, `extends Fake`, `package:http/testing.dart`/`MockClient`, `*_fake.dart` fora de `app/test/fakes/` e classes Fake declaradas inline em `*_test.dart`.

## Capabilities

### New Capabilities

### Modified Capabilities
- `qualidade-e-arquitetura-testes`: Adiciona requisitos obrigatórios de proibição de `noSuchMethod` e `extends Fake`, centralização única de Fakes de fronteira em `app/test/fakes/`, proibição de Fakes ad-hoc inline e uso de servidor HTTP loopback real no lugar de `http.MockClient`.

## Impact

- `app/lib/core/services/gerenciador_notificacao_upload_laudo.dart`, `app/lib/features/media/services/video_transcoder_service.dart`, `app/lib/features/media/services/media_compressor_service.dart`, `app/lib/features/media/services/seletor_documento_service.dart`, `app/lib/features/wizard/views/wizard_screen.dart` e novo `app/lib/core/services/servico_localizacao_nativa.dart`.
- `app/pubspec.yaml` e `app/pubspec.lock`.
- `app/test/fakes/` (diretório unificado de todos os Fakes oficiais e seus `*_fake_test.dart`).
- `app/test/architecture/conformidade_testes_agents_test.dart` e todos os testes consumidores das fronteiras migradas.
