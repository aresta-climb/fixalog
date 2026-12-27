# Design

## Context

Veja `proposal.md` para a motivação completa. Na Onda 2 consolidamos a regra central do Princípio V do `AGENTS.md`: **código interno roda real** (SQLite `:memory:`, `EpubExtratorService`, `GenerationRecoveryService`, `GenerationNotifier`, `SincronizadorNuvemService`), e **apenas fronteiras externas** (SO, plugins nativos de hardware e rede) usam Fakes tipados centralizados em `app/test/fakes/` ou `HttpServer` loopback local (`127.0.0.1:0`).

## Goals / Non-Goals

**Goals:**
- Eliminar 100% dos usos de `noSuchMethod`, `extends Fake`, `*Platform.instance = ...`, `http.MockClient`, Fakes ad-hoc inline e Fakes de serviços internos.
- Encapsular cada plugin nativo de superfície extensa atrás de um adaptador fino com apenas os métodos consumidos pelo Fixalog.
- Unificar todos os `*_fake.dart` (e seus `*_fake_test.dart`) em `app/test/fakes/`.
- Limpar `dev_dependencies` de interfaces de plataforma órfãs (`*_platform_interface`, `plugin_platform_interface`).
- Endurecer `conformidade_testes_agents_test.dart` para impedir qualquer regressão desses antipadrões.

**Non-Goals:**
- Fatiamento de mega-testes, eliminação dos hooks estáticos `executorSharePlus`/`executorOpenFilex`/`executorPrintingRaster` e tradução de títulos em inglês (escopo da **Onda 3**).
- Gate de `--coverage` no CI e testes de `verify_signature.py` (escopo da **Onda 4**).

## Decisions

### 1. Fronteiras Finas em `app/lib/` (1–8 métodos cada, zero abstração prematura)
- **Notificações Locais** (`gerenciador_notificacao_upload_laudo.dart`): interface `ClienteNotificacoesLocais` + implementação `ClienteNotificacoesLocaisPlugin` delegando para `FlutterLocalNotificationsPlugin`. O Fake `PluginNotificacoesLocaisFake` em `app/test/fakes/plugin_notificacoes_locais_fake.dart` passa a implementar `ClienteNotificacoesLocais` diretamente sem `noSuchMethod`.
- **FFmpeg / FFprobe** (`video_transcoder_service.dart`): interface `MotorFfmpeg` (`executarComando`, `inspecionarDuracaoSegundos`) + implementação `MotorFfmpegKit`. `VideoTranscoderService` e `MediaCompressorService` consomem `MotorFfmpeg` opcionalmente. Em `app/test/fakes/motor_ffmpeg_fake.dart`, `MotorFfmpegFake` substitui os 2 `FakeFFmpegKitPlatform` com `noSuchMethod` por substring.
- **Compressão Nativa de Imagem** (`media_compressor_service.dart`): interface `CompressorImagemNativo` (`comprimirArquivo`) + implementação `CompressorImagemNativoPlugin` delegando para `FlutterImageCompress.compressAndGetFile`. Em `app/test/fakes/compressor_imagem_nativo_fake.dart`, `CompressorImagemNativoFake` substitui `FakeFlutterImageCompressPlatform` e `_FakeImageCompressPlatform`.
- **Geolocalização** (`app/lib/core/services/servico_localizacao_nativa.dart` + espelho `app/test/core/services/servico_localizacao_nativa_test.dart`): interface `ServicoLocalizacaoNativa` (`servicoHabilitado`, `verificarPermissao`, `solicitarPermissao`, `obterPosicaoAtual`) + `ServicoLocalizacaoGeolocator` + `servicoLocalizacaoNativaProvider`. `WizardScreen` consome o provider e `ServicoLocalizacaoNativaFake` em `app/test/fakes/` substitui `_FakeGeolocatorDesativado`.
- **Seletor Nativo de PDF** (`seletor_documento_service.dart`): interface `ClienteSeletorArquivo` (`selecionarPdfBruto`) + `ClienteSeletorArquivoFilePicker`. `ClienteSeletorArquivoFake` em `app/test/fakes/` substitui `FakePlatformFile` e `FakeFilePickerPlatform`.
- **PathProvider (`SessionBundleManager`)**: já possui `baseDirectoryGetter`; passar `() async => tempDir` nos testes elimina os 2 `FakePathProviderPlatform` e `PathProviderPlatform.instance`.
- **AssetBundle**: criar 1 único `PacoteAssetsFake extends CachingAssetBundle` em `app/test/fakes/pacote_assets_fake.dart` substituindo os 4 fakes ad-hoc de `AssetBundle`.

### 2. Substituição de Fakes Internos por Instâncias Reais
- `FakeEpubExtratorService` em `visualizador_relatorio_screen_test.dart` → `EpubExtratorService(obterDiretorioTemporario: () async => tempDir)` real operando sobre arquivos `.epub` reais (e arquivo corrompido real para testar falha + retry!).
- `_FakeGenerationRecoveryService` em `generation_provider_test.dart` e `_GenerationRecoveryServiceE2e` em `jornada_internacionalizacao_e2e_test.dart` → `GenerationRecoveryService(tempDirGetter: () async => tempDir)` real (com `SharedPreferences.setMockInitialValues({})`).
- `MediaCompressorServiceFake` oficial enriquecido com mapas opcionais por UUID, substituindo as 2 cópias inline em `generation_provider_test.dart` e `generation_flow_test.dart`.
- `ClienteHttpFixalogNuvemFake` oficial com flag `deveLancarErroRede` (ou callback `verificadorOnline`) reutilizado em `fabrica_dataset_caos.dart`, removendo `_ClienteHttpNuvemCaosFake`.
- `CryptoServiceFake` enriquecido com flags `retornarCertificadoNulo` e `deveFalharLeituraChavePrivada`, removendo `_CryptoSemCertificadoX509` e `_CryptoFalhaNaGeracaoEpub`.

### 3. `HttpServer` Loopback Real em `ServicoFilaFeedback` e `AgendadorSincronizacaoBackground`
- Subir `HttpServer.bind(InternetAddress.loopbackIPv4, 0)` com `HttpOverrides.global = null` (restaurado em `addTearDown`) e `addTearDown(() => server.close(force: true))`.
- Para cenários offline (`SocketException` real), encerrar o servidor loopback ou apontar para porta fechada em `127.0.0.1` — produzindo exceção de socket real do sistema operacional.

## Risks / Trade-offs

- **Cobertura das implementações finas `*Plugin` / `*Kit` em `app/lib/`** → Mitigação: manter os wrappers padrão extremamente enxutos (1 linha de delegação por método) e exercitar sua instanciação e construção de argumentos nos testes unitários sem `noSuchMethod`, preparando o terreno para o gate de cobertura da Onda 4.
- **Limpeza de `dev_dependencies`** → Mitigação: verificar com `flutter pub get && flutter analyze --fatal-infos --fatal-warnings && flutter test` que nenhum arquivo (inclusive `integration_test/` e `tool/`) depende dos pacotes `*_platform_interface` removidos.
