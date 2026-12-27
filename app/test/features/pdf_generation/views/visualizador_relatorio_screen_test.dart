// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/epub_extrator_service.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import 'package:fixalog/core/services/sincronizador_nuvem_service.dart';
import 'package:fixalog/features/pdf_generation/views/visualizador_relatorio_screen.dart';
import 'package:path/path.dart' as p;
import '../../../fakes/crypto_service_fake.dart';
import '../../../fakes/registro_logger_fake.dart';
import '../../../fakes/autenticacao_nuvem_service_fake.dart';
import '../../../fakes/sincronizador_nuvem_service_fake.dart';
import '../../../helpers/ambiente_teste_l10n.dart';

Uint8List _criarEpubAssinadoTeste() {
  final archive = Archive();
  final xhtml = utf8.encode(
    '<html><head><title>Manutenção de Ferragens</title></head>'
    '<body><h1>Manutenção de Ferragens</h1><h2>Via Paredão Sul</h2>'
    '<p>Mantenedor: Escalador Teste (FEMERJ)</p></body></html>',
  );
  archive.addFile(ArchiveFile('OEBPS/relatorio.xhtml', xhtml.length, xhtml));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Future<void> _aguardarExtracaoReal(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late AutenticacaoNuvemServiceFake auth;
  late ClienteHttpFixalogNuvemFake clienteHttp;
  late SincronizadorNuvemService sincronizador;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('vis_relatorio_test_');
    auth = AutenticacaoNuvemServiceFake(crypto: CryptoServiceFake());
    await auth.entrarComProvedorOidc(ProvedorOidc.google);
    clienteHttp = ClienteHttpFixalogNuvemFake();
    sincronizador = SincronizadorNuvemService(
      banco: null,
      autenticacaoService: auth,
      clienteHttp: clienteHttp,
      intervaloPollingModeracao: const Duration(milliseconds: 20),
    );
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Widget criarTelaParaTeste({
    Key? key,
    String? caminhoEpub,
    String? caminhoXhtml,
    String? idSessao,
    String titulo = 'Via Paredão Sul',
    EpubExtratorService? extratorService,
    SincronizadorNuvemService? sincronizadorOverride,
    Future<void> Function(List<String> paths, {String? text, String? subject})?
        compartilharArquivosProxy,
    Future<void> Function(String path)? abrirArquivoProxy,
    void Function(Future<bool> Function(String url) tratarUrl)?
        aoRegistrarTratadorUrl,
    Widget Function(BuildContext context, String caminhoXhtml)? webViewBuilder,
  }) {
    return ProviderScope(
      key: UniqueKey(),
      overrides: [
        overrideLocalePtBr,
        sincronizadorNuvemServiceProvider.overrideWithValue(
          sincronizadorOverride ?? sincronizador,
        ),
      ],
      child: MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: VisualizadorRelatorioScreen(
          key: key,
          caminhoEpub: caminhoEpub,
          caminhoXhtml: caminhoXhtml,
          idSessao: idSessao,
          titulo: titulo,
          extratorService: extratorService,
          sincronizadorNuvem: sincronizadorOverride,
          compartilharArquivosProxy: compartilharArquivosProxy,
          abrirArquivoProxy: abrirArquivoProxy,
          aoRegistrarTratadorUrl: aoRegistrarTratadorUrl,
          webViewBuilder:
              webViewBuilder ??
              (context, path) => Container(
                key: const Key('fake_webview'),
                child: Text('WebView carregando: $path'),
              ),
        ),
      ),
    );
  }

  testWidgets(
    'Exibe indicador de carregamento, carrega via WebView e não expõe nenhuma opção local de PDF',
    (tester) async {
      final epubFile = File(p.join(tempDir.path, 'relatorio_valido.epub'))
        ..writeAsBytesSync(_criarEpubAssinadoTeste());
      final extratorReal = EpubExtratorService(
        obterDiretorioTemporario: () async => tempDir,
      );

      await tester.pumpWidget(
        criarTelaParaTeste(
          caminhoEpub: epubFile.path,
          extratorService: extratorReal,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Carregando relatório...'), findsOneWidget);

      await _aguardarExtracaoReal(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('fake_webview')), findsOneWidget);
      expect(
        find.textContaining('relatorio.xhtml'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('opcao_compartilhar_pdf')), findsNothing);
    },
  );

  testWidgets(
    'Exibe modal de progresso em 2 etapas, bloqueia compartilhamento durante em_analise e libera link rico quando ativo',
    (tester) async {
      final epubFile = File(p.join(tempDir.path, 'sessao_1.epub'))
        ..writeAsBytesSync(_criarEpubAssinadoTeste());

      // Configura atraso no envio de chunk e 2 consultas em_analise para inspecionar Etapa 1 e Etapa 2
      clienteHttp.atrasoEnvioChunk = const Duration(milliseconds: 15);
      clienteHttp.consultasEmAnaliseAntesDeAtivar['sessao_1'] = 2;

      String? textoCompartilhado;
      String? assuntoCompartilhado;

      await tester.pumpWidget(
        criarTelaParaTeste(
          caminhoEpub: epubFile.path,
          caminhoXhtml: '/cache/relatorio.xhtml',
          idSessao: 'sessao_1',
          titulo: 'Via Paredão Sul',
          compartilharArquivosProxy: (paths, {text, subject}) async {
            textoCompartilhado = text;
            assuntoCompartilhado = subject;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_compartilhar')));
      await tester.pump();

      // Etapa 1: enviando blocos (ícone de upload ativo)
      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
      expect(find.byIcon(Icons.verified_user_outlined), findsOneWidget);

      // Avança para Etapa 2: verificando no servidor com barra de progresso contínua
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(
        find.textContaining('Enviando blocos do laudo'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Verificando integridade e mídias no servidor (1/'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('progresso_etapa_verificacao')),
        findsOneWidget,
      );
      expect(find.text('CONTINUAR EM 2º PLANO'), findsOneWidget);
      expect(
        find.byKey(const Key('btn_fechar_icone_modal_upload')),
        findsOneWidget,
      );
      expect(textoCompartilhado, isNull);

      // Aguarda concluir o polling até status_moderacao == 'ativo'
      await tester.pumpAndSettle(const Duration(milliseconds: 50));

      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsNothing,
      );
      expect(textoCompartilhado, isNotNull);
      expect(textoCompartilhado, contains('Manutenção de Ferragens'));
      expect(textoCompartilhado, contains('Via Paredão Sul'));
      expect(
        textoCompartilhado,
        contains('https://fixalog.app/v/sessao_1'),
      );
      expect(assuntoCompartilhado, equals('Via Paredão Sul'));

      // Testa também fechar o modal durante o processamento ("CONTINUAR EM 2º PLANO")
      clienteHttp.consultasEmAnaliseAntesDeAtivar['sessao_1'] = 2;
      textoCompartilhado = null;
      await tester.tap(find.byKey(const Key('btn_compartilhar')));
      await tester.pump(const Duration(milliseconds: 5));
      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('btn_fechar_icone_modal_upload')));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsNothing,
      );

      // Testa cancelar o envio diretamente pelo botão "CANCELAR ENVIO" do modal
      clienteHttp.consultasEmAnaliseAntesDeAtivar['sessao_1'] = 3;
      textoCompartilhado = null;
      await tester.tap(find.byKey(const Key('btn_compartilhar')));
      await tester.pump(const Duration(milliseconds: 20));
      expect(
        find.byKey(const Key('btn_cancelar_envio_modal_upload')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const Key('btn_cancelar_envio_modal_upload')),
      );
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsNothing,
      );
      expect(
        sincronizador.foiCanceladoPeloUsuario('sessao_1'),
        isTrue,
      );
      expect(textoCompartilhado, isNull);
    },
  );

  testWidgets(
    'Exibe aviso claro quando sem internet e permite exportar EPUB local ou fechar sem liberar link quebrado',
    (tester) async {
      final epubFile = File(p.join(tempDir.path, 'offline.epub'))
        ..writeAsBytesSync(_criarEpubAssinadoTeste());
      clienteHttp.deveLancarErroRede = true;

      String? textoCompartilhado;
      List<String>? arquivosCompartilhados;

      await tester.pumpWidget(
        criarTelaParaTeste(
          caminhoEpub: epubFile.path,
          caminhoXhtml: '/cache/relatorio.xhtml',
          idSessao: 'sessao_offline',
          compartilharArquivosProxy: (paths, {text, subject}) async {
            arquivosCompartilhados = paths;
            textoCompartilhado = text;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_appbar_compartilhar')));
      await tester.pumpAndSettle();

      // Aviso de falta de internet visível e nenhum link compartilhado
      expect(
        find.textContaining('necessária conexão com a internet'),
        findsOneWidget,
      );
      expect(textoCompartilhado, isNull);

      // Fecha o modal de aviso offline
      await tester.tap(find.byKey(const Key('btn_fechar_modal_upload')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsNothing,
      );

      // Exporta o pacote .epub assinado pelo botão da AppBar
      await tester.tap(find.byKey(const Key('btn_appbar_exportar_epub')));
      await tester.pumpAndSettle();
      expect(arquivosCompartilhados, equals([epubFile.path]));
    },
  );

  testWidgets(
    'Exibe erro de verificação quando o laudo é rejeitado pela moderação no servidor',
    (tester) async {
      final epubFile = File(p.join(tempDir.path, 'rejeitado.epub'))
        ..writeAsBytesSync(_criarEpubAssinadoTeste());
      clienteHttp.statusModeracaoForcadoPorSessao['rejeitado'] = 'rejeitado';
      clienteHttp.motivoModeracaoForcadoPorSessao['rejeitado'] =
          'WORKERS_AI_S12_NSFW:OEBPS/midias/b090ab85_p2.webp';

      await tester.pumpWidget(
        criarTelaParaTeste(
          caminhoEpub: epubFile.path,
          caminhoXhtml: '/cache/relatorio.xhtml',
          idSessao: null,
          compartilharArquivosProxy: (paths, {text, subject}) async {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_compartilhar')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('modal_progresso_upload_laudo')),
        findsOneWidget,
      );
      expect(find.text('Não foi possível publicar o laudo'), findsOneWidget);
      expect(
        find.textContaining('página 2 do documento PDF anexado'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('btn_fechar_modal_upload')));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Exibe estado de erro e registra no logger quando caminhoEpub e caminhoXhtml estão ausentes', (tester) async {
    final loggerFake = RegistroLoggerFake();
    RegistroLogger.instancia = loggerFake;
    addTearDown(RegistroLogger.resetarParaTestes);

    await tester.pumpWidget(
      criarTelaParaTeste(
        key: const Key('v_sem_caminho'),
        caminhoEpub: null,
        caminhoXhtml: null,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(loggerFake.errosRegistrados, hasLength(1));
  });

  testWidgets('Exibe erro ao falhar extração de EPUB corrompido e recupera ao tocar em Tentar novamente', (tester) async {
    final loggerFake = RegistroLoggerFake();
    RegistroLogger.instancia = loggerFake;
    addTearDown(RegistroLogger.resetarParaTestes);

    final epubRecuperavel = File(p.join(tempDir.path, 'corrompido.epub'))
      ..writeAsBytesSync([0x00, 0x01, 0x02]);
    final extratorReal = EpubExtratorService(
      obterDiretorioTemporario: () async => tempDir,
    );

    await tester.pumpWidget(
      criarTelaParaTeste(
        key: const Key('v_falha_ext'),
        caminhoEpub: epubRecuperavel.path,
        extratorService: extratorReal,
      ),
    );
    await _aguardarExtracaoReal(tester);
    await tester.pumpAndSettle();

    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(loggerFake.errosRegistrados, hasLength(1));

    epubRecuperavel.writeAsBytesSync(_criarEpubAssinadoTeste());
    await tester.tap(find.text('Tentar novamente'));
    await _aguardarExtracaoReal(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('fake_webview')), findsOneWidget);
  });

  testWidgets('Abre arquivo externamente e intercepta cliques em links PDF sem bloquear navegação XHTML', (tester) async {
    final abertos = <String>[];
    Future<bool> Function(String url)? tratarUrl;

    await tester.pumpWidget(
      criarTelaParaTeste(
        key: const Key('v_urls'),
        caminhoEpub: '/meu/laudo.epub',
        caminhoXhtml: '/cache/s1/OEBPS/relatorio.xhtml',
        idSessao: 's1',
        abrirArquivoProxy: (path) async => abertos.add(path),
        aoRegistrarTratadorUrl: (fn) => tratarUrl = fn,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_abrir_externo')));
    await tester.pump();
    expect(abertos.last, equals('/meu/laudo.epub'));

    expect(await tratarUrl!('materiais/u1/relatorio.xhtml'), isFalse);
    expect(await tratarUrl!('midias/nf.pdf'), isTrue);
    expect(await tratarUrl!('file:///tmp/nf2.pdf'), isTrue);
  });

  testWidgets('Exibe SnackBar e reporta ao logger quando exportar EPUB ou compartilhar link web falham', (tester) async {
    final loggerFake = RegistroLoggerFake();
    RegistroLogger.instancia = loggerFake;
    addTearDown(RegistroLogger.resetarParaTestes);

    await tester.pumpWidget(
      criarTelaParaTeste(
        key: const Key('v_erros_share'),
        caminhoEpub: '/meu/laudo.epub',
        caminhoXhtml: '/cache/s1/OEBPS/relatorio.xhtml',
        idSessao: 's1',
        compartilharArquivosProxy: (paths, {text, subject}) async {
          throw Exception('Falha share simulada');
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_appbar_exportar_epub')));
    await tester.pump();
    expect(find.textContaining('Erro ao compartilhar EPUB'), findsOneWidget);

    clienteHttp.epubsPublicosPorSessao['s1'] = _criarEpubAssinadoTeste();
    await tester.tap(find.byKey(const Key('btn_appbar_compartilhar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.textContaining('Erro ao compartilhar link web'),
      findsOneWidget,
    );
    expect(loggerFake.errosRegistrados, hasLength(2));
  });

  testWidgets('Exibe SnackBar e reporta ao logger quando abrir externamente falha', (tester) async {
    final loggerFake = RegistroLoggerFake();
    RegistroLogger.instancia = loggerFake;
    addTearDown(RegistroLogger.resetarParaTestes);

    await tester.pumpWidget(
      criarTelaParaTeste(
        key: const Key('v_erro_abrir'),
        caminhoEpub: '/meu/laudo.epub',
        caminhoXhtml: '/cache/s1/OEBPS/relatorio.xhtml',
        idSessao: 's1',
        abrirArquivoProxy: (path) async {
          throw Exception('Falha abrir externo');
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_appbar_abrir_externo')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.textContaining('Erro ao abrir aplicativo externo'),
      findsOneWidget,
    );
    expect(loggerFake.errosRegistrados, hasLength(1));
  });

  testWidgets('Renderiza ações localizadas em Inglês e Japonês sem erros de layout', (tester) async {
    late WidgetRef refCapturado;
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          localesSistemaProvider.overrideWithValue(const [Locale('en')]),
        ],
        child: MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: ResolvedorIdioma.localesSuportados,
          home: Consumer(
            builder: (context, ref, _) {
              refCapturado = ref;
              return VisualizadorRelatorioScreen(
                key: const Key('v_i18n'),
                caminhoEpub: '/meu/laudo.epub',
                caminhoXhtml: '/cache/relatorio.xhtml',
                webViewBuilder: (context, path) => const SizedBox.shrink(),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('SHARE'), findsOneWidget);

    await refCapturado
        .read(idiomaAtivoProvider.notifier)
        .selecionarIdioma('ja');
    await tester.pumpAndSettle();
    expect(find.text('共有'), findsOneWidget);
  });

  testWidgets('Delega compartilhamento e abertura padrão via executores injetados sem mutar estado estático', (tester) async {
    var chamadasShare = 0;
    var chamadasOpen = 0;

    await VisualizadorRelatorioScreen.compartilharPadrao(
      const ['/tmp/a.epub'],
      text: 't',
      subject: 's',
      executorShare: (_) async {
        chamadasShare++;
        return null;
      },
    );
    await VisualizadorRelatorioScreen.compartilharPadrao(
      const [],
      text: 't',
      executorShare: (_) async {
        chamadasShare++;
        return null;
      },
    );
    await VisualizadorRelatorioScreen.abrirArquivoPadrao(
      '/tmp/a.epub',
      executorOpen: (_) async {
        chamadasOpen++;
        return null;
      },
    );

    expect(chamadasShare, equals(2));
    expect(chamadasOpen, equals(1));
  });
}
