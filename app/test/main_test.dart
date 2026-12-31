// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:ui';

import 'package:feedback/feedback.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:fixalog/main.dart';
import 'package:fixalog/core/constantes/versao_legal.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/app_config_record.dart';
import 'package:fixalog/core/models/local/identity_record.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/providers.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import 'package:fixalog/core/services/servico_app_check.dart';
import 'package:fixalog/core/services/servico_configuracao_remota.dart';
import 'package:fixalog/core/services/servico_telemetria.dart';
import 'package:fixalog/features/home/views/home_screen.dart';
import 'package:fixalog/features/identity/views/identity_setup_screen.dart';
import 'package:fixalog/features/identity/views/tela_conta_exclusao_agendada.dart';
import 'package:fixalog/features/onboarding/views/tela_termos_de_uso.dart';

import 'fakes/autenticacao_nuvem_service_fake.dart';
import 'fakes/crypto_service_fake.dart';
import 'fakes/registro_logger_fake.dart';
import 'helpers/ambiente_teste_l10n.dart';

void main() {
  group('FixalogApp — Roteamento Raiz, Tema e Telemetria', () {
    testWidgets('instancia FixalogApp com tema dark, família NotoSans e delegates dos 9 idiomas', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(null),
          ],
          child: const FixalogApp(),
        ),
      );

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'Fixalog');
      expect(find.byType(BetterFeedback), findsOneWidget);
      expect(materialApp.themeMode, ThemeMode.dark);
      expect(materialApp.darkTheme?.colorScheme.primary, const Color(0xFFFF6B00));
      expect(
        materialApp.supportedLocales,
        equals(ResolvedorIdioma.localesSuportados),
      );
      expect(materialApp.localizationsDelegates, isNotNull);
      expect(
        materialApp.darkTheme?.textTheme.headlineLarge?.fontFamily,
        equals('NotoSans'),
      );
      expect(
        materialApp.darkTheme?.textTheme.bodyMedium?.fontFamily,
        equals('NotoSans'),
      );
      final builderAndroid = materialApp
          .darkTheme
          ?.pageTransitionsTheme
          .builders[TargetPlatform.android];
      expect(builderAndroid, isA<ZoomPageTransitionsBuilder>());
      expect(
        (builderAndroid as ZoomPageTransitionsBuilder).allowSnapshotting,
        isFalse,
      );
    });

    testWidgets(
      'roteia declarativamente entre TelaTermosDeUso, IdentitySetupScreen, HomeScreen e estado de erro no _StartupRouter',
      (tester) async {
        late BancoDadosLocal banco;
        final authFake = AutenticacaoNuvemServiceFake(
          crypto: CryptoServiceFake(),
        );
        await tester.runAsync(() async {
          banco = await BancoDadosLocal.abrirEmMemoria();
        });
        addTearDown(() async {
          await tester.runAsync(() async {
            await banco.fechar();
          });
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
              autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
            ],
            child: const FixalogApp(),
          ),
        );
        await tester.pump();

        // 1. Termos não aceitos -> exibe TelaTermosDeUso com callback aoAceitar conectado
        final telaTermos = tester.widget<TelaTermosDeUso>(
          find.byType(TelaTermosDeUso),
        );
        expect(telaTermos.aoAceitar, isNotNull);

        // 2. Ao aceitar termos sem identidade cadastrada -> transiciona para IdentitySetupScreen
        await tester.runAsync(() async {
          await banco.salvarConfiguracao(
            AppConfigRecord()..acceptedTermsVersion = kVersaoLegal,
          );
        });
        telaTermos.aoAceitar!();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(IdentitySetupScreen), findsOneWidget);

        // 3. Quando identidade local e sessão OIDC existem -> exibe HomeScreen
        await tester.runAsync(() async {
          await banco.salvarIdentidade(
            IdentityRecord()
              ..nome = 'Escalador Raiz'
              ..clubeAssociacao = 'FEMERJ',
          );
          await authFake.entrarComProvedorOidc(ProvedorOidc.google);
        });
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
              autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
            ],
            child: const FixalogApp(),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(HomeScreen), findsOneWidget);

        // 4. Quando a leitura no SQLite falha (banco fechado) -> exibe mensagem de erro fatal
        await tester.runAsync(() => banco.fechar());
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
              autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
            ],
            child: const FixalogApp(),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Erro fatal ao ler banco:'),
          findsOneWidget,
        );
      },
    );

    testWidgets('aplica idioma preferido do banco e direcionalidade RTL em árabe (ar)', (tester) async {
      final banco = await BancoDadosLocal.abrirEmMemoria();
      addTearDown(banco.fechar);
      await banco.salvarConfiguracao(
        AppConfigRecord()..idiomaPreferido = 'ar',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(banco),
          ],
          child: const FixalogApp(),
        ),
      );
      await tester.pump();

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.locale, equals(const Locale('ar')));
      final scaffoldContext = tester.element(find.byType(Scaffold).first);
      expect(Directionality.of(scaffoldContext), equals(TextDirection.rtl));
    });

    test(
      'inicializarObservabilidade opera com resiliência sem rede, configura Sentry quando DSN presente e encaminha erros globais ao RegistroLogger',
      () async {
        final handlerFlutterAnterior = FlutterError.onError;
        final handlerPlatformAnterior = PlatformDispatcher.instance.onError;
        addTearDown(() {
          FlutterError.onError = handlerFlutterAnterior;
          PlatformDispatcher.instance.onError = handlerPlatformAnterior;
        });

        final loggerFake = RegistroLoggerFake();
        var appRunnerExecutado = 0;

        final appCheck = ServicoAppCheck(
          logger: loggerFake,
          ativarAppCheck: ({
            required providerAndroid,
            required providerApple,
          }) async {},
        );
        final telemetria = ServicoTelemetria(
          logger: loggerFake,
          configurarColetaAnalytics: (_) async {},
        );
        final configRemota = ServicoConfiguracaoRemota(
          logger: loggerFake,
          sincronizarRemoto: (padroes) async => padroes,
        );

        RegistroLogger.instancia = loggerFake;
        ServicoAppCheck.instancia = appCheck;
        ServicoTelemetria.instancia = telemetria;
        ServicoConfiguracaoRemota.instancia = configRemota;

        // 1. Inicialização sem DSN usando instâncias globais padrão
        await inicializarObservabilidade(
          appRunner: () {
            appRunnerExecutado++;
          },
          sentryDsn: '',
        );

        RegistroLogger.resetarParaTestes();
        ServicoAppCheck.resetarParaTestes();
        ServicoTelemetria.resetarParaTestes();
        ServicoConfiguracaoRemota.resetarParaTestes();

        expect(appRunnerExecutado, equals(1));
        expect(
          loggerFake.avisosRegistrados,
          contains(contains('Firebase Core indisponível no boot')),
        );

        // 2. Verifica tratadores globais de erro instalados
        FlutterError.onError?.call(
          FlutterErrorDetails(
            exception: StateError('Erro de widget simulado'),
            stack: StackTrace.current,
          ),
        );
        final tratouPlatform = PlatformDispatcher.instance.onError?.call(
          StateError('Erro assíncrono simulado'),
          StackTrace.current,
        );
        expect(tratouPlatform, isTrue);
        expect(loggerFake.crashesRegistrados, hasLength(2));

        // 3. Inicialização com DSN do Sentry configurado
        final opcoesSentry = SentryFlutterOptions();
        await inicializarObservabilidade(
          appRunner: () {
            appRunnerExecutado++;
          },
          sentryDsn: 'https://chave@o1.ingest.sentry.io/123',
          inicializadorFirebaseCore: () async {},
          servicoAppCheck: appCheck,
          servicoTelemetria: telemetria,
          servicoConfiguracaoRemota: configRemota,
          logger: loggerFake,
          inicializadorSentry: (configurador, runner) async {
            configurador(opcoesSentry);
            await runner();
          },
        );

        expect(appRunnerExecutado, equals(2));
        expect(
          opcoesSentry.dsn,
          equals('https://chave@o1.ingest.sentry.io/123'),
        );
        expect(opcoesSentry.sendDefaultPii, isFalse);
        expect(opcoesSentry.maxBreadcrumbs, equals(100));
        expect(opcoesSentry.environment, equals('development'));
      },
    );

    test(
      'detecta Firebase Test Lab via MethodChannel nativo e configura environment pre_launch_report e tag robo_loja no Sentry',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(kCanalAmbienteNativoFixalog, null);
        });

        // 1. Sem handler nativo e sob PlatformException -> retorna false
        expect(await detectarExecucaoFirebaseTestLab(), isFalse);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(kCanalAmbienteNativoFixalog, (call) async {
          throw PlatformException(code: 'ERRO_SETTINGS');
        });
        expect(await detectarExecucaoFirebaseTestLab(), isFalse);

        // 2. Release oficial fora do Test Lab -> production sem beforeSend
        final loggerFake = RegistroLoggerFake();
        final appCheck = ServicoAppCheck(
          logger: loggerFake,
          ativarAppCheck: ({
            required providerAndroid,
            required providerApple,
          }) async {},
        );
        final telemetria = ServicoTelemetria(
          logger: loggerFake,
          configurarColetaAnalytics: (_) async {},
        );
        final configRemota = ServicoConfiguracaoRemota(
          logger: loggerFake,
          sincronizarRemoto: (padroes) async => padroes,
        );

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(kCanalAmbienteNativoFixalog, (call) async {
          if (call.method == 'estaEmFirebaseTestLab') return false;
          return null;
        });
        final opcoesProd = SentryFlutterOptions();
        await inicializarObservabilidade(
          appRunner: () {},
          sentryDsn: 'https://chave@o1.ingest.sentry.io/123',
          emModoDesenvolvimento: false,
          inicializadorFirebaseCore: () async {},
          servicoAppCheck: appCheck,
          servicoTelemetria: telemetria,
          servicoConfiguracaoRemota: configRemota,
          logger: loggerFake,
          inicializadorSentry: (configurador, runner) async {
            configurador(opcoesProd);
            await runner();
          },
        );
        expect(opcoesProd.environment, equals('production'));
        expect(opcoesProd.beforeSend, isNull);

        // 3. Release oficial em aparelho físico do Firebase Test Lab -> pre_launch_report + tag robo_loja
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(kCanalAmbienteNativoFixalog, (call) async {
          if (call.method == 'estaEmFirebaseTestLab') return true;
          return null;
        });
        final opcoesRobo = SentryFlutterOptions();
        await inicializarObservabilidade(
          appRunner: () {},
          sentryDsn: 'https://chave@o1.ingest.sentry.io/123',
          emModoDesenvolvimento: false,
          inicializadorFirebaseCore: () async {},
          servicoAppCheck: appCheck,
          servicoTelemetria: telemetria,
          servicoConfiguracaoRemota: configRemota,
          logger: loggerFake,
          inicializadorSentry: (configurador, runner) async {
            configurador(opcoesRobo);
            await runner();
          },
        );
        expect(opcoesRobo.environment, equals('pre_launch_report'));
        expect(opcoesRobo.beforeSend, isNotNull);

        final eventoProcessado = await opcoesRobo.beforeSend!(
          SentryEvent(tags: const {'origem': 'teste'}),
          Hint(),
        );
        expect(eventoProcessado?.tags?['origem'], equals('teste'));
        expect(eventoProcessado?.tags?['robo_loja'], equals('true'));
      },
    );

    testWidgets(
      'FixalogApp exibe portão bloqueante quando conta está em carência e sair preserva laudos SQLite e chaves ECDSA retornando ao onboarding',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        late BancoDadosLocal banco;
        final crypto = CryptoServiceFake();
        await tester.runAsync(() async {
          banco = await BancoDadosLocal.abrirEmMemoria();
          await banco.salvarConfiguracao(
            AppConfigRecord(id: 1, acceptedTermsVersion: kVersaoLegal),
          );
          await banco.salvarIdentidade(
            IdentityRecord()
              ..id = 1
              ..nome = 'Renato'
              ..clubeAssociacao = 'FEMERJ'
              ..dataRegistro = DateTime.utc(2026, 7, 1),
          );
          await banco.salvarSubmissao(
            SubmissionRecord()
              ..idSessao = 'laudo_preservado_1'
              ..idProtocolo = 'manutencao_ferragens'
              ..nomeProtocolo = 'Manutenção'
              ..tituloExibicao = 'Via Preservada'
              ..status = SubmissionStatus.emProgresso
              ..dataInclusao = DateTime.utc(2026, 7, 1),
          );
          await crypto.generateAndStoreKeysIfNeeded();
        });
        addTearDown(() async {
          await tester.runAsync(() async => banco.fechar());
        });

        final authFake = AutenticacaoNuvemServiceFake(
          crypto: crypto,
          exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
        );
        await tester.runAsync(() async {
          await authFake.entrarComProvedorOidc(ProvedorOidc.google);
        });
        final chaveAntes = await tester.runAsync(
          () => crypto.getPublicKeyPem(),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
              cryptoServiceProvider.overrideWithValue(crypto),
              autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
            ],
            child: const FixalogApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TelaContaExclusaoAgendada), findsOneWidget);

        final botaoSair = find.byKey(const Key('botao_sair_conta_carencia'));
        await tester.ensureVisible(botaoSair);
        await tester.tap(botaoSair);
        await tester.pumpAndSettle();

        expect(find.byType(TelaContaExclusaoAgendada), findsNothing);
        expect(find.byType(IdentitySetupScreen), findsOneWidget);
        final laudos = await tester.runAsync(() => banco.listarSubmissoes());
        expect(laudos, hasLength(1));
        expect(laudos!.single.idSessao, equals('laudo_preservado_1'));
        expect(
          await tester.runAsync(() => crypto.getPublicKeyPem()),
          equals(chaveAntes),
        );
      },
    );

    testWidgets(
      'FixalogApp reage a didChangeLocales via platformDispatcher.localesTestValue aplicando RTL em ar e preservando seleção manual explícita',
      (tester) async {
        tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);

        final container = ProviderContainer(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(null),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const FixalogApp(),
          ),
        );
        await tester.pump();

        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
          equals(const Locale('en')),
        );

        // Troca de idioma por aplicativo no SO (Android 13+) -> muda para Árabe com RTL imediato
        tester.platformDispatcher.localesTestValue = const [Locale('ar', 'SA')];
        await tester.pump();

        final appAr = tester.widget<MaterialApp>(find.byType(MaterialApp));
        final fbAr = tester.widget<BetterFeedback>(find.byType(BetterFeedback));
        expect(appAr.locale, equals(const Locale('ar')));
        expect(fbAr.localeOverride, equals(const Locale('ar')));
        expect(
          Directionality.of(
            tester.element(find.byType(Scaffold).first),
          ),
          equals(TextDirection.rtl),
        );

        // Após seleção manual explícita no app, novo didChangeLocales do SO não sobrescreve
        await container
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('it');
        await tester.pump();
        tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
        await tester.pump();

        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
          equals(const Locale('it')),
        );
      },
    );
  });
}
