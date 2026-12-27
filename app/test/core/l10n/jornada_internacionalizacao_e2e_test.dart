// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/main.dart';
import 'package:fixalog/core/constantes/versao_legal.g.dart';
import 'package:fixalog/core/l10n/generated/strings.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/app_config_record.dart';
import 'package:fixalog/core/models/local/identity_record.dart';
import 'package:fixalog/core/models/proto/protos/registro.pb.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/protocol_parser.dart';
import 'package:fixalog/core/services/providers.dart';
import 'package:fixalog/core/services/session_bundle_manager.dart';
import 'package:fixalog/core/services/sincronizador_nuvem_service.dart';
import 'package:fixalog/core/services/xml_dsig_signer.dart';
import 'package:fixalog/features/home/views/home_screen.dart';
import 'package:fixalog/features/pdf_generation/providers/generation_provider.dart';
import 'package:fixalog/features/pdf_generation/services/generation_recovery_service.dart';
import 'package:fixalog/features/wizard/controllers/wizard_state_controller.dart';
import '../services/autenticacao_nuvem_service_fake.dart';
import '../services/sincronizador_nuvem_service_fake.dart';
import '../../fakes/crypto_service_fake.dart';

class _GenerationRecoveryServiceE2e extends GenerationRecoveryService {
  final Directory workspaceDir;

  _GenerationRecoveryServiceE2e(this.workspaceDir)
    : super(tempDirGetter: () async => workspaceDir);

  @override
  Future<Directory> getWorkspaceDir() async => workspaceDir;

  @override
  Future<void> markAsProcessing(bool isProcessing) async {}

  @override
  Future<bool> wasInterrupted() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Jornada E2E de Internacionalização Global (PEA-0049)', () {
    late Directory tempDir;
    late BancoDadosLocal banco;
    late CryptoServiceFake crypto;
    late AutenticacaoNuvemServiceFake auth;
    late SessionBundleManager sessionManager;
    late _GenerationRecoveryServiceE2e recoveryService;
    late SincronizadorNuvemService sincronizador;

    setUp(() async {
      tempDir = Directory.systemTemp.createTempSync('fixalog_i18n_e2e_');
      banco = await BancoDadosLocal.abrirEmMemoria();
      crypto = CryptoServiceFake();
      auth = AutenticacaoNuvemServiceFake(crypto: crypto);
      await auth.entrarComProvedorOidc(ProvedorOidc.google);
      sincronizador = SincronizadorNuvemService(
        banco: banco,
        autenticacaoService: auth,
        clienteHttp: ClienteHttpFixalogNuvemFake(),
      );

      await banco.salvarConfiguracao(
        AppConfigRecord(
          id: 1,
          acceptedTermsVersion: kVersaoLegal,
          dataHoraAceiteTermos: DateTime.utc(2026, 7, 1, 12, 0),
          idiomaPreferido: null,
        ),
      );
      await banco.salvarIdentidade(
        IdentityRecord()
          ..nome = 'Escalador Internacional'
          ..clubeAssociacao = 'CAI',
      );

      sessionManager = SessionBundleManager(
        baseDirectoryGetter: () async => tempDir,
      );
      recoveryService = _GenerationRecoveryServiceE2e(tempDir);
    });

    tearDown(() async {
      await banco.fechar();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    testWidgets(
      'Boot real em it_IT com idiomaPreferido nulo gera EPUB 3 real em Italiano, troca manualmente para Holandês e Árabe (RTL) em TelaConfiguracoes persistindo no SQLite',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
              localesSistemaProvider.overrideWithValue(const [Locale('it', 'IT')]),
              cryptoServiceProvider.overrideWithValue(crypto),
              autenticacaoNuvemServiceProvider.overrideWithValue(auth),
              sincronizadorNuvemServiceProvider.overrideWithValue(
                sincronizador,
              ),
              sessionBundleManagerProvider.overrideWithValue(sessionManager),
              generationRecoveryProvider.overrideWithValue(recoveryService),
            ],
            child: const FixalogApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Boot automático em Italiano sem preferência prévia no SQLite
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(banco.obterConfiguracaoSync(1)?.idiomaPreferido, isNull);
        expect(LocaleSettings.currentLocale, equals(AppLocale.it));
        expect(
          Directionality.of(tester.element(find.byType(HomeScreen))),
          equals(TextDirection.ltr),
        );
        expect(find.text('Nuovo Protocollo'), findsOneWidget);
        expect(find.text('Cronologia'), findsOneWidget);
        expect(find.text('Impostazioni'), findsOneWidget);

        // 2. Geração real de laudo EPUB 3 em Italiano pelo caminho de produção (GenerationNotifier)
        final container = ProviderScope.containerOf(
          tester.element(find.byType(HomeScreen)),
        );
        final yamlInspecao = File(
          'assets/protocols/inspecao_visual.yaml',
        ).readAsStringSync();
        final registroIt = Registro()
          ..idProtocolo = 'inspecao_visual'
          ..versaoProtocolo = '2'
          ..yamlConteudo = yamlInspecao
          ..respostas['via_nome'] = (Resposta()..texto = 'Spigolo Giallo')
          ..respostas['avaliacao_condicao'] = (Resposta()..texto = 'liberada');

        final caminhoEpubIt = '${tempDir.path}/laudo_e2e_it.epub';
        await tester.runAsync(() async {
          await sessionManager.saveManifest(
            sessionId: 'sessao-e2e-it',
            binarypb: Uint8List.fromList(registroIt.writeToBuffer()),
          );
          await container
              .read(generationProvider.notifier)
              .startGeneration(
                'Ispezione Visiva',
                caminhoEpubIt,
                sessionId: 'sessao-e2e-it',
              );
        });

        expect(container.read(generationProvider).isComplete, isTrue);
        final zipIt = ZipDecoder().decodeBytes(
          File(caminhoEpubIt).readAsBytesSync(),
        );
        final arquivosIt = <String, List<int>>{
          for (final f in zipIt.files)
            if (f.isFile) f.name: f.content as List<int>,
        };
        expect(
          arquivosIt.containsKey('OEBPS/fonts/NotoSans-Regular.ttf'),
          isTrue,
        );
        expect(
          arquivosIt.containsKey('OEBPS/fonts/NotoSansArabic-Regular.ttf'),
          isFalse,
        );

        final opfIt = utf8.decode(arquivosIt['OEBPS/content.opf']!);
        expect(opfIt, contains('<dc:language>it</dc:language>'));

        final navIt = utf8.decode(arquivosIt['OEBPS/nav.xhtml']!);
        expect(navIt, contains('lang="it"'));
        expect(navIt, contains('Indice di Navigazione'));
        expect(navIt, contains('Rapporto di Ispezione'));
        expect(navIt, isNot(contains('Relatório de Vistoria')));

        final xhtmlIt = utf8.decode(arquivosIt['OEBPS/relatorio.xhtml']!);
        expect(xhtmlIt, contains('lang="it"'));
        expect(xhtmlIt, contains('Ispezione Visiva delle Protezioni Fisse'));
        expect(xhtmlIt, contains('SESSIONE'));
        expect(xhtmlIt, isNot(contains('Relatório de Vistoria')));
        expect(xhtmlIt, isNot(contains('Voltar à página anterior')));

        // 3. Carregamento de sessão em edição no WizardStateController preserva o idioma italiano
        await tester.runAsync(() async {
          await container
              .read(wizardControllerProvider.notifier)
              .loadSession('sessao-e2e-it');
        });
        final protoEditadoIt = container.read(wizardControllerProvider).protocol;
        expect(
          protoEditadoIt?.nome,
          equals('Ispezione Visiva delle Protezioni Fisse'),
        );

        // 4. Troca manual em TelaConfiguracoes para Neerlandês (nl) -> atualiza UI e persiste no SQLite
        await tester.tap(find.text('Impostazioni'));
        await tester.pumpAndSettle();

        final dropdown = find.byKey(const Key('dropdown_idioma_config'));
        await tester.ensureVisible(dropdown);
        await tester.tap(dropdown);
        await tester.pumpAndSettle();

        final opcaoNl = find.byKey(const Key('opcao_idioma_nl'));
        await tester.ensureVisible(opcaoNl);
        await tester.tap(opcaoNl);
        await tester.pumpAndSettle();

        expect(find.text('Instellingen'), findsWidgets);
        expect(find.text('Taal van de app'), findsOneWidget);
        expect(LocaleSettings.currentLocale, equals(AppLocale.nl));
        expect(banco.obterConfiguracaoSync(1)?.idiomaPreferido, equals('nl'));

        // 5. Troca manual para Árabe (ar) -> ativa RTL real e persiste no SQLite
        await tester.ensureVisible(dropdown);
        await tester.tap(dropdown);
        await tester.pumpAndSettle();

        final opcaoAr = find.byKey(const Key('opcao_idioma_ar'));
        await tester.ensureVisible(opcaoAr);
        await tester.tap(opcaoAr);
        await tester.pumpAndSettle();

        expect(find.text('لغة التطبيق'), findsOneWidget);
        expect(LocaleSettings.currentLocale, equals(AppLocale.ar));
        expect(banco.obterConfiguracaoSync(1)?.idiomaPreferido, equals('ar'));
        expect(
          Directionality.of(tester.element(find.byType(HomeScreen))),
          equals(TextDirection.rtl),
        );
      },
    );

    testWidgets(
      'Boot real em ar_SA com idiomaPreferido nulo gera EPUB 3 real em Árabe (dir="rtl", NotoSansArabic assinada, nav.xhtml árabe e zero português)',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
              localesSistemaProvider.overrideWithValue(const [Locale('ar', 'SA')]),
              cryptoServiceProvider.overrideWithValue(crypto),
              autenticacaoNuvemServiceProvider.overrideWithValue(auth),
              sincronizadorNuvemServiceProvider.overrideWithValue(
                sincronizador,
              ),
              sessionBundleManagerProvider.overrideWithValue(sessionManager),
              generationRecoveryProvider.overrideWithValue(recoveryService),
            ],
            child: const FixalogApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(banco.obterConfiguracaoSync(1)?.idiomaPreferido, isNull);
        expect(
          Directionality.of(tester.element(find.byType(HomeScreen))),
          equals(TextDirection.rtl),
        );

        final container = ProviderScope.containerOf(
          tester.element(find.byType(HomeScreen)),
        );
        final yamlInspecao = File(
          'assets/protocols/inspecao_visual.yaml',
        ).readAsStringSync();
        final registroAr = Registro()
          ..idProtocolo = 'inspecao_visual'
          ..versaoProtocolo = '2'
          ..yamlConteudo = yamlInspecao
          ..respostas['via_nome'] = (Resposta()..texto = 'Wadi Rum Pillar')
          ..respostas['avaliacao_condicao'] = (Resposta()..texto = 'liberada');

        final caminhoEpubAr = '${tempDir.path}/laudo_e2e_ar.epub';
        await tester.runAsync(() async {
          await sessionManager.saveManifest(
            sessionId: 'sessao-e2e-ar',
            binarypb: Uint8List.fromList(registroAr.writeToBuffer()),
          );
          await container
              .read(generationProvider.notifier)
              .startGeneration(
                'الفحص البصري',
                caminhoEpubAr,
                sessionId: 'sessao-e2e-ar',
              );
        });

        expect(container.read(generationProvider).isComplete, isTrue);
        final zipAr = ZipDecoder().decodeBytes(
          File(caminhoEpubAr).readAsBytesSync(),
        );
        final arquivosAr = <String, List<int>>{
          for (final f in zipAr.files)
            if (f.isFile) f.name: f.content as List<int>,
        };

        expect(
          arquivosAr.containsKey('OEBPS/fonts/NotoSans-Regular.ttf'),
          isTrue,
        );
        expect(
          arquivosAr.containsKey('OEBPS/fonts/NotoSansArabic-Regular.ttf'),
          isTrue,
        );
        expect(
          arquivosAr.containsKey('OEBPS/fonts/NotoSansArabic-Bold.ttf'),
          isTrue,
        );

        final opfAr = utf8.decode(arquivosAr['OEBPS/content.opf']!);
        expect(opfAr, contains('<dc:language>ar</dc:language>'));

        final navAr = utf8.decode(arquivosAr['OEBPS/nav.xhtml']!);
        expect(navAr, contains('lang="ar" dir="rtl"'));
        expect(navAr, contains('فهرس التنقل'));
        expect(navAr, contains('تقرير الفحص'));
        expect(navAr, isNot(contains('Sumário')));
        expect(navAr, isNot(contains('Relatório de Vistoria')));

        final xhtmlAr = utf8.decode(arquivosAr['OEBPS/relatorio.xhtml']!);
        expect(xhtmlAr, contains('lang="ar" dir="rtl"'));
        expect(xhtmlAr, isNot(contains('Relatório de Vistoria')));
        expect(xhtmlAr, isNot(contains('Voltar à página anterior')));
        expect(xhtmlAr, isNot(contains('Sessão')));

        final sigXml = utf8.decode(arquivosAr['META-INF/signatures.xml']!);
        expect(sigXml, contains('URI="OEBPS/fonts/NotoSansArabic-Regular.ttf"'));
        final publicKeyPem = await crypto.getPublicKeyPem();
        expect(
          XmlDsigSigner().verificarAssinatura(
            signaturesXml: sigXml,
            arquivos: arquivosAr,
            publicKeyPem: publicKeyPem,
          ),
          isTrue,
        );
      },
    );

    test(
      'Carrega protocolo route_opening com tags regionais BCP 47 (it-IT e nl-NL) traduzindo rótulos e preservando 100% dos IDs canônicos',
      () async {
        final yamlAbertura = File(
          'assets/protocols/abertura_vias.yaml',
        ).readAsStringSync();

        await ProtocolParser.garantirTraducoesCarregadas('it-IT');
        final protoIt = ProtocolParser.fromYaml(
          yamlAbertura,
          codigoIdioma: 'it-IT',
        );
        expect(protoIt.id, equals('route_opening'));
        expect(protoIt.nome, equals('Apertura di Via'));
        final conteudosIt = protoIt.blocos
            .expand((b) => b.steps)
            .expand((s) => s.conteudos)
            .toList();
        final nomeViaIt = conteudosIt.firstWhere((c) => c.id == 'route_name');
        expect(nomeViaIt.campoSimples.label, equals('Nome della Via'));
        expect(
          conteudosIt.any((c) => c.id == 'route_gps'),
          isTrue,
        );

        await ProtocolParser.garantirTraducoesCarregadas('nl-NL');
        final protoNl = ProtocolParser.fromYaml(
          yamlAbertura,
          codigoIdioma: 'nl-NL',
        );
        expect(protoNl.id, equals('route_opening'));
        expect(protoNl.nome, equals('Route-opening'));
        final conteudosNl = protoNl.blocos
            .expand((b) => b.steps)
            .expand((s) => s.conteudos)
            .toList();
        final nomeViaNl = conteudosNl.firstWhere((c) => c.id == 'route_name');
        expect(nomeViaNl.campoSimples.label, equals('Routenaam'));
        expect(
          conteudosNl.map((c) => c.id).toList(),
          equals(conteudosIt.map((c) => c.id).toList()),
        );
      },
    );
  });
}
