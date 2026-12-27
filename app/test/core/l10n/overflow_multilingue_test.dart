// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/constantes/versao_legal.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/app_config_record.dart';
import 'package:fixalog/core/models/local/identity_record.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/providers.dart';
import 'package:fixalog/core/services/sincronizador_nuvem_service.dart';
import 'package:fixalog/features/home/providers/history_provider.dart';
import 'package:fixalog/features/home/views/history_screen.dart';
import 'package:fixalog/features/home/views/home_screen.dart';
import 'package:fixalog/features/identity/views/identity_setup_screen.dart';
import 'package:fixalog/features/identity/views/tela_conta_exclusao_agendada.dart';
import 'package:fixalog/features/onboarding/views/tela_termos_de_uso.dart';
import 'package:fixalog/features/pdf_generation/views/visualizador_relatorio_screen.dart';
import 'package:fixalog/features/settings/views/tela_configuracoes.dart';
import 'package:fixalog/features/wizard/views/wizard_screen.dart';
import '../services/autenticacao_nuvem_service_fake.dart';
import '../services/sincronizador_nuvem_service_fake.dart';
import '../../fakes/crypto_service_fake.dart';

class _PacoteAssetsLegaisOverflow extends Fake implements AssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      '# Legal Document\n\nTerms and privacy notice for Fixalog.';

  @override
  Future<ByteData> load(String key) async {
    final bytes = Uint8List.fromList((await loadString(key)).codeUnits);
    return ByteData.sublistView(bytes);
  }
}

/// Tema escuro idêntico ao `FixalogApp` em produção (`lib/main.dart`).
ThemeData _temaProducaoFixalog() {
  return ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'NotoSans',
    fontFamilyFallback: const ['NotoSansArabic', 'NotoSansJP'],
    scaffoldBackgroundColor: const Color(0xFF121416),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFFF6B00),
      primaryContainer: Color(0xFFFF6B00),
      onPrimaryContainer: Colors.black,
      secondary: Color(0xFF4F6D44),
      surface: Color(0xFF1A1C1E),
      surfaceContainerHighest: Color(0xFF333537),
    ),
    textTheme: ThemeData.dark().textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontFamily: 'NotoSans',
        fontFamilyFallback: ['NotoSansArabic', 'NotoSansJP'],
      ),
      bodyMedium: const TextStyle(
        fontFamily: 'NotoSans',
        fontFamilyFallback: ['NotoSansArabic', 'NotoSansJP'],
      ),
      labelMedium: const TextStyle(
        fontFamily: 'NotoSans',
        fontFamilyFallback: ['NotoSansArabic', 'NotoSansJP'],
        textBaseline: TextBaseline.alphabetic,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.black,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF333537),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFFF6B00), width: 2),
      ),
      border: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const localesCriticos = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('ja'),
    Locale('it'),
    Locale('nl'),
  ];

  group('Regressão de Overflow Multilíngue (360×800, TextScaler 1.3x)', () {
    late BancoDadosLocal banco;
    late CryptoServiceFake crypto;
    late String yamlInspecao;

    setUp(() async {
      banco = await BancoDadosLocal.abrirEmMemoria();
      crypto = CryptoServiceFake();
      yamlInspecao = File(
        'assets/protocols/inspecao_visual.yaml',
      ).readAsStringSync();
      await banco.salvarConfiguracao(
        AppConfigRecord(
          id: 1,
          acceptedTermsVersion: kVersaoLegal,
          dataHoraAceiteTermos: DateTime.utc(2026, 7, 1, 12, 0),
        ),
      );
      await banco.salvarIdentidade(
        IdentityRecord()
          ..nome = 'Escalador Internacional'
          ..clubeAssociacao = 'UIAA',
      );
    });

    tearDown(() async {
      await banco.fechar();
    });

    Future<void> verificarTelaSemOverflow(
      WidgetTester tester, {
      required Locale locale,
      required Widget tela,
      required String nomeTela,
      List<Override> overrides = const [],
    }) async {
      final errosLayout = <FlutterErrorDetails>[];
      final onErrorOriginal = FlutterError.onError;
      FlutterError.onError = (details) {
        errosLayout.add(details);
      };
      addTearDown(() => FlutterError.onError = onErrorOriginal);

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(banco),
            localesSistemaProvider.overrideWithValue([locale]),
            cryptoServiceProvider.overrideWithValue(crypto),
            ...overrides,
          ],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: ResolvedorIdioma.localesSuportados,
            themeMode: ThemeMode.dark,
            darkTheme: _temaProducaoFixalog(),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              );
            },
            home: tela,
          ),
        ),
      );
      await tester.pumpAndSettle();

      FlutterError.onError = onErrorOriginal;
      expect(
        errosLayout,
        isEmpty,
        reason:
            'Erro de layout/overflow em $nomeTela (${locale.languageCode}): '
            '${errosLayout.map((e) => e.exceptionAsString()).join(' | ')}',
      );
    }

    for (final locale in localesCriticos) {
      testWidgets(
        'Renderiza todas as telas centrais sem RenderFlex overflowed em "${locale.languageCode}"',
        (tester) async {
          final authDeslogado = AutenticacaoNuvemServiceFake(crypto: crypto);
          final authLogado = AutenticacaoNuvemServiceFake(crypto: crypto);
          await authLogado.entrarComProvedorOidc(ProvedorOidc.google);
          final sincronizador = SincronizadorNuvemService(
            banco: banco,
            autenticacaoService: authLogado,
            clienteHttp: ClienteHttpFixalogNuvemFake(),
          );
          final logsExemplo = <SubmissionRecord>[
            SubmissionRecord()
              ..idSessao = 's1'
              ..nomeProtocolo = 'Visual Inspection'
              ..tituloExibicao = 'Spigolo Giallo — Setor Principal'
              ..dataInclusao = DateTime(2026, 7, 1)
              ..status = SubmissionStatus.gerado
              ..epubPath = '/tmp/a.epub'
              ..enviadoNuvem = true,
            SubmissionRecord()
              ..idSessao = 's2'
              ..nomeProtocolo = 'Maintenance'
              ..tituloExibicao = 'Via em Progresso'
              ..dataInclusao = DateTime(2026, 6, 30)
              ..status = SubmissionStatus.emProgresso,
          ];

          // 1. TelaTermosDeUso
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'TelaTermosDeUso',
            tela: TelaTermosDeUso(assetBundle: _PacoteAssetsLegaisOverflow()),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authDeslogado),
            ],
          );

          // 2. IdentitySetupScreen — Etapa 1 (deslogado, iOS)
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'IdentitySetupScreen (Etapa 1)',
            tela: const IdentitySetupScreen(),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authDeslogado),
            ],
          );

          // 3. IdentitySetupScreen — Etapa 2 (autenticado)
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'IdentitySetupScreen (Etapa 2)',
            tela: const IdentitySetupScreen(),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
            ],
          );

          // 4. TelaContaExclusaoAgendada
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'TelaContaExclusaoAgendada',
            tela: TelaContaExclusaoAgendada(
              exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
            ),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
            ],
          );

          // 5. HomeScreen + NewProtocolScreen
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'HomeScreen / NewProtocolScreen',
            tela: const HomeScreen(),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
              sincronizadorNuvemServiceProvider.overrideWithValue(sincronizador),
              historyProvider.overrideWith((ref) => Stream.value(logsExemplo)),
            ],
          );

          // 6. HistoryScreen
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'HistoryScreen',
            tela: const Scaffold(body: HistoryScreen()),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
              sincronizadorNuvemServiceProvider.overrideWithValue(sincronizador),
              historyProvider.overrideWith((ref) => Stream.value(logsExemplo)),
            ],
          );

          // 7. TelaConfiguracoes
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'TelaConfiguracoes',
            tela: const Scaffold(body: TelaConfiguracoes()),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
              sincronizadorNuvemServiceProvider.overrideWithValue(sincronizador),
            ],
          );

          // 8. WizardScreen (protocolo inspecao_visual.yaml)
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'WizardScreen',
            tela: WizardScreen(initialYaml: yamlInspecao),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
              sincronizadorNuvemServiceProvider.overrideWithValue(sincronizador),
            ],
          );

          // 9. VisualizadorRelatorioScreen
          await verificarTelaSemOverflow(
            tester,
            locale: locale,
            nomeTela: 'VisualizadorRelatorioScreen',
            tela: VisualizadorRelatorioScreen(
              caminhoEpub: '/tmp/laudo.epub',
              caminhoXhtml: '/tmp/relatorio.xhtml',
              idSessao: 's1',
              titulo: 'Spigolo Giallo',
              webViewBuilder: (context, path) => const SizedBox.shrink(),
            ),
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authLogado),
              sincronizadorNuvemServiceProvider.overrideWithValue(sincronizador),
            ],
          );
        },
      );
    }
  });
}
