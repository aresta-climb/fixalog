// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/features/home/views/history_screen.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import 'package:fixalog/core/services/session_bundle_manager.dart';
import 'package:fixalog/features/pdf_generation/views/visualizador_relatorio_screen.dart';
import 'package:fixalog/features/wizard/views/wizard_screen.dart';
import 'package:fixalog/features/wizard/controllers/wizard_state_controller.dart';
import 'package:fixalog/core/models/proto/protos/registro.pb.dart';
import '../../../fakes/registro_logger_fake.dart';
import '../../../helpers/ambiente_teste_l10n.dart';

Future<BancoDadosLocal> _abrirBancoComRegistros(
  WidgetTester tester, {
  List<SubmissionRecord>? registros,
}) async {
  late BancoDadosLocal banco;
  await tester.runAsync(() async {
    banco = await BancoDadosLocal.abrirEmMemoria();
    final itens =
        registros ??
        List.generate(15, (index) {
          return SubmissionRecord()
            ..idSessao = 'sessao_padrao_$index'
            ..nomeProtocolo = 'Protocolo $index'
            ..dataInclusao = index == 0
                ? DateTime(2023, 10, 12)
                : DateTime(2023, 9, 25).subtract(Duration(minutes: index))
            ..status = SubmissionStatus.gerado
            ..pdfPath = '/caminho/doc_$index.pdf';
        });
    for (final registro in itens) {
      await banco.salvarSubmissao(registro);
    }
  });
  addTearDown(() async {
    await tester.runAsync(() async => await banco.fechar());
  });
  return banco;
}

Widget _montarTelaHistorico({required BancoDadosLocal banco}) {
  return ProviderScope(
    overrides: [
      overrideLocalePtBr,
      bancoDadosLocalProvider.overrideWithValue(banco),
    ],
    child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
  );
}

Future<void> _aguardarCargaHistorico(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('HistoryScreen — Listagem, Ações e Filtros (TDD)', () {
    testWidgets('Exibe o header FIXALOG', (tester) async {
      final banco = await _abrirBancoComRegistros(tester);
      await tester.pumpWidget(_montarTelaHistorico(banco: banco));
      await _aguardarCargaHistorico(tester);

      expect(find.text('FIXALOG'), findsOneWidget);
    });

    testWidgets('Exibe título da página "Histórico"', (tester) async {
      final banco = await _abrirBancoComRegistros(tester);
      await tester.pumpWidget(_montarTelaHistorico(banco: banco));
      await _aguardarCargaHistorico(tester);

      expect(find.text('Histórico'), findsOneWidget);
    });

    testWidgets('Exibe subtítulo descritivo', (tester) async {
      final banco = await _abrirBancoComRegistros(tester);
      await tester.pumpWidget(_montarTelaHistorico(banco: banco));
      await _aguardarCargaHistorico(tester);

      expect(find.text('Registros de manutenção preenchidos'), findsOneWidget);
    });

    testWidgets('Exibe os dois stat cards com valores dinâmicos', (
      WidgetTester tester,
    ) async {
      final banco = await _abrirBancoComRegistros(tester);
      await tester.pumpWidget(_montarTelaHistorico(banco: banco));
      await _aguardarCargaHistorico(tester);

      expect(find.text('LOGS TOTAIS'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('ÚLTIMO LOG'), findsOneWidget);
      expect(find.text('12/10/2023').first, findsOneWidget);
    });

    testWidgets('Exibe tags distintas para relatórios EM PROGRESSO e GERADO', (
      tester,
    ) async {
      final banco = await _abrirBancoComRegistros(
        tester,
        registros: [
          SubmissionRecord()
            ..idSessao = 's1'
            ..nomeProtocolo = 'Via Em Progresso'
            ..dataInclusao = DateTime(2025, 5, 10)
            ..status = SubmissionStatus.emProgresso
            ..pdfPath = '',
          SubmissionRecord()
            ..idSessao = 's2'
            ..nomeProtocolo = 'Via Concluída'
            ..dataInclusao = DateTime(2025, 5, 9)
            ..status = SubmissionStatus.gerado
            ..pdfPath = '/docs/relatorio.pdf',
        ],
      );

      await tester.pumpWidget(_montarTelaHistorico(banco: banco));
      await _aguardarCargaHistorico(tester);

      expect(find.text('Via Em Progresso'), findsOneWidget);
      expect(find.text('EM PROGRESSO'), findsOneWidget);

      expect(find.text('Via Concluída'), findsOneWidget);
      expect(find.text('GERADO'), findsOneWidget);
    });

    testWidgets(
      'Toque no item GERADO com epubPath vazio mas relatorio.epub na pasta da sessão abre VisualizadorRelatorioScreen e atualiza epubPath no banco',
      (tester) async {
        late Directory tempDir;
        late BancoDadosLocal banco;
        late File arquivoEpub;
        late SubmissionRecord record;

        await tester.runAsync(() async {
          tempDir = await Directory.systemTemp.createTemp('hist_sessao_epub_');
          banco = await BancoDadosLocal.abrirEmMemoria();
          final sessionManager = SessionBundleManager(
            baseDirectoryGetter: () async => tempDir,
          );
          arquivoEpub = File(
            await sessionManager.getEpubFilePath(sessionId: 's_relatorio_epub'),
          )..writeAsStringSync('epub valido');
          final arquivoYaml = await sessionManager.salvarRegistroSessao(
            sessionId: 's_relatorio_epub',
            registro: Registro(idSessao: 's_relatorio_epub'),
          );
          final arquivoPdf = File(
            await sessionManager.getReportFilePath(
              sessionId: 's_relatorio_epub',
            ),
          )..writeAsStringSync('pdf valido');

          record = SubmissionRecord()
            ..idSessao = 's_relatorio_epub'
            ..nomeProtocolo = 'Via com relatorio.epub na pasta'
            ..dataInclusao = DateTime(2026, 5, 10)
            ..status = SubmissionStatus.gerado
            ..epubPath = ''
            ..protobufPath = arquivoYaml.path
            ..pdfPath = arquivoPdf.path;

          await banco.salvarSubmissao(record);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
            ],
            child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
          ),
        );
        await _aguardarCargaHistorico(tester);

        await tester.tap(find.text('Via com relatorio.epub na pasta'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(VisualizadorRelatorioScreen), findsOneWidget);
        final atualizado = banco
            .listarSubmissoesSync()
            .singleWhere((r) => r.idSessao == 's_relatorio_epub');
        expect(atualizado.epubPath, equals(arquivoEpub.path));

        await tester.runAsync(() async {
          await banco.fechar();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
      },
    );

    testWidgets(
      'Toque no item GERADO cujo EPUB não existe em disco rebaixa status para EM_PROGRESSO, remove PDF órfão e abre WizardScreen para edição',
      (tester) async {
        late Directory tempDir;
        late BancoDadosLocal banco;
        late SessionBundleManager sessionManager;
        late File pdfOrfao;
        late SubmissionRecord record;

        const yamlTeste = '''
protocolo:
  id: manutencao_ferragens
  nome: "Manutenção de Proteções Fixas"
  versao: "1.0.0"
  blocos:
    - id: via
      titulo: "Identificação da Via"
      steps:
        - id: s1
          conteudos:
            - id: route_name
              campo_simples:
                label: "Nome da via"
                tipo: TEXT
                obrigatorio: true
''';

        await tester.runAsync(() async {
          tempDir = await Directory.systemTemp.createTemp('hist_sem_epub_');
          banco = await BancoDadosLocal.abrirEmMemoria();
          sessionManager = SessionBundleManager(
            baseDirectoryGetter: () async => tempDir,
          );

          final regPb = Registro(
            idSessao: 's_sem_epub',
            idProtocolo: 'manutencao_ferragens',
            versaoProtocolo: '1.0.0',
            yamlConteudo: yamlTeste,
            respostas: [
              MapEntry('route_name', Resposta(texto: 'Via Sem EPUB')),
            ],
          );
          final arqYaml = await sessionManager.salvarRegistroSessao(
            sessionId: 's_sem_epub',
            registro: regPb,
          );
          final dirSessao = await sessionManager.getSessionDirectory(
            's_sem_epub',
          );
          pdfOrfao = File('${dirSessao.path}/fixalog_s_sem_epub.pdf')
            ..writeAsStringSync('pdf orfao');

          record = SubmissionRecord()
            ..idSessao = 's_sem_epub'
            ..idProtocolo = 'manutencao_ferragens'
            ..nomeProtocolo = 'Manutenção de Proteções Fixas'
            ..tituloExibicao = 'Via Sem EPUB'
            ..dataInclusao = DateTime(2026, 5, 10)
            ..status = SubmissionStatus.gerado
            ..epubPath = '${dirSessao.path}/relatorio.epub'
            ..protobufPath = arqYaml.path
            ..pdfPath = pdfOrfao.path;

          await banco.salvarSubmissao(record);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
              sessionBundleManagerProvider.overrideWithValue(sessionManager),
            ],
            child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
          ),
        );
        await _aguardarCargaHistorico(tester);

        await tester.tap(find.text('Via Sem EPUB'));
        await tester.pumpAndSettle();

        expect(find.byType(WizardScreen), findsOneWidget);
        expect(pdfOrfao.existsSync(), isFalse);
        final atualizado = banco
            .listarSubmissoesSync()
            .singleWhere((r) => r.idSessao == 's_sem_epub');
        expect(atualizado.status, equals(SubmissionStatus.emProgresso));
        expect(atualizado.epubPath, isEmpty);
        expect(atualizado.pdfPath, isEmpty);

        await tester.runAsync(() async {
          await banco.fechar();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
      },
    );

    testWidgets('Exibe apenas 10 itens inicialmente e pagina para 15', (
      tester,
    ) async {
      final banco = await _abrirBancoComRegistros(tester);
      await tester.pumpWidget(_montarTelaHistorico(banco: banco));
      await _aguardarCargaHistorico(tester);

      expect(find.text('Protocolo 0'), findsOneWidget);
      expect(find.text('Protocolo 9'), findsOneWidget);
      expect(find.text('Protocolo 10'), findsNothing);

      final carregarMaisFinder = find.text('CARREGAR MAIS');
      expect(carregarMaisFinder, findsOneWidget);

      await tester.ensureVisible(carregarMaisFinder);
      await tester.tap(carregarMaisFinder);
      await tester.pumpAndSettle();

      expect(find.text('Protocolo 10'), findsOneWidget);
      expect(find.text('Protocolo 14'), findsOneWidget);
      expect(carregarMaisFinder, findsNothing);
    });

    testWidgets(
      'Toque no item com relatório EPUB (via epubPath mesmo com protobufPath apontando para registro.yaml e pdfPath preenchido) abre VisualizadorRelatorioScreen',
      (tester) async {
        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 's_epub'
              ..nomeProtocolo = 'Via com EPUB'
              ..dataInclusao = DateTime(2025, 5, 10)
              ..status = SubmissionStatus.gerado
              ..epubPath = '/path/to/sessoes/s_epub/relatorio.epub'
              ..protobufPath = '/path/to/sessoes/s_epub/registro.yaml'
              ..pdfPath = '/path/to/laudo.pdf',
          ],
        );

        await tester.pumpWidget(_montarTelaHistorico(banco: banco));
        await _aguardarCargaHistorico(tester);

        await tester.tap(find.text('Via com EPUB'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(VisualizadorRelatorioScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Menu de contexto exibe Abrir Relatório (e não Abrir PDF) e abre VisualizadorRelatorioScreen',
      (tester) async {
        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 's_context'
              ..nomeProtocolo = 'Via Context Menu'
              ..dataInclusao = DateTime(2025, 5, 10)
              ..status = SubmissionStatus.gerado
              ..protobufPath = '/path/to/laudo.epub',
          ],
        );

        await tester.pumpWidget(_montarTelaHistorico(banco: banco));
        await _aguardarCargaHistorico(tester);

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();

        expect(find.text('Abrir Relatório'), findsOneWidget);
        expect(find.text('Abrir PDF'), findsNothing);

        await tester.tap(find.text('Abrir Relatório'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(VisualizadorRelatorioScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Item com PDF que possui EPUB irmão correspondente abre VisualizadorRelatorioScreen',
      (tester) async {
        final tempDir = Directory.systemTemp.createTempSync('hist_epub_test_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
        final fakePdf = File('${tempDir.path}/relatorio_com_irmao.pdf')
          ..writeAsStringSync('fake pdf');
        File(
          '${tempDir.path}/relatorio_com_irmao.epub',
        ).writeAsStringSync('fake epub');

        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 's_irmao'
              ..nomeProtocolo = 'Via Irmão EPUB'
              ..dataInclusao = DateTime(2025, 5, 10)
              ..status = SubmissionStatus.gerado
              ..pdfPath = fakePdf.path,
          ],
        );

        await tester.pumpWidget(_montarTelaHistorico(banco: banco));
        await _aguardarCargaHistorico(tester);

        await tester.tap(find.text('Via Irmão EPUB'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(VisualizadorRelatorioScreen), findsOneWidget);
      },
    );

    testWidgets(
      'Separa Manutenções e Materiais permitindo alternar entre as categorias e exibir tituloExibicao',
      (tester) async {
        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 'manut_1'
              ..idProtocolo = 'manutencao_ferragens'
              ..nomeProtocolo = 'Manutenção de Proteções Fixas'
              ..tituloExibicao = 'Via Diedro Sul'
              ..tipoRegistro = SubmissionTipoRegistro.manutencao
              ..dataInclusao = DateTime(2026, 10, 10)
              ..status = SubmissionStatus.gerado
              ..protobufPath = '/path/to/manut.epub',
            SubmissionRecord()
              ..idSessao = 'mat_1'
              ..idProtocolo = 'cadastro_material'
              ..nomeProtocolo = 'Cadastro de Material de Manutenção'
              ..tituloExibicao = 'Kit Parabolt Inox 316 + Chapeleta'
              ..tipoRegistro = SubmissionTipoRegistro.material
              ..dataInclusao = DateTime(2026, 10, 11)
              ..status = SubmissionStatus.gerado
              ..protobufPath = '/path/to/mat.epub',
          ],
        );

        await tester.pumpWidget(_montarTelaHistorico(banco: banco));
        await _aguardarCargaHistorico(tester);

        expect(find.text('MANUTENÇÕES'), findsOneWidget);
        expect(find.text('MATERIAIS'), findsOneWidget);
        expect(find.text('Via Diedro Sul'), findsOneWidget);
        expect(find.text('Kit Parabolt Inox 316 + Chapeleta'), findsNothing);

        await tester.tap(find.text('MATERIAIS'));
        await tester.pumpAndSettle();

        expect(find.text('Kit Parabolt Inox 316 + Chapeleta'), findsOneWidget);
        expect(find.text('Via Diedro Sul'), findsNothing);

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();

        expect(find.text('Abrir Relatório'), findsOneWidget);
        expect(find.text('Editar'), findsOneWidget);
        expect(find.text('Excluir'), findsOneWidget);
      },
    );

    testWidgets(
      'Permite excluir relatório legado com artefato de assinatura e EPUB irmão sem erros',
      (tester) async {
        late Directory tempDir;
        late BancoDadosLocal banco;
        late SessionBundleManager sessionManager;
        late File relatorioPdf;
        late File relatorioEpubIrmao;
        late Directory dirSessao;
        late File arqAssinatura;
        late SubmissionRecord record;

        await tester.runAsync(() async {
          tempDir = await Directory.systemTemp.createTemp('hist_screen_del_');
          banco = await BancoDadosLocal.abrirEmMemoria();
          sessionManager = SessionBundleManager(
            baseDirectoryGetter: () async => tempDir,
          );

          relatorioPdf = File('${tempDir.path}/laudo_legado.pdf')
            ..writeAsStringSync('pdf');
          relatorioEpubIrmao = File('${tempDir.path}/laudo_legado.epub')
            ..writeAsStringSync('epub');
          dirSessao = await sessionManager.getSessionDirectory(
            'sessao_legada_1',
          );
          arqAssinatura = File('${dirSessao.path}/assinatura_c_original.png')
            ..writeAsBytesSync([1, 2, 3]);
          final arqManifesto = File('${dirSessao.path}/registro.binarypb')
            ..writeAsBytesSync([4, 5, 6]);

          record = SubmissionRecord()
            ..idSessao = 'sessao_legada_1'
            ..idProtocolo = 'manutencao_ferragens'
            ..nomeProtocolo = 'Manutenção Antiga com Assinatura'
            ..tituloExibicao = 'Via Legada Com Assinatura'
            ..tipoRegistro = SubmissionTipoRegistro.manutencao
            ..dataInclusao = DateTime(2025, 8, 10)
            ..status = SubmissionStatus.gerado
            ..pdfPath = relatorioPdf.path
            ..protobufPath = arqManifesto.path;

          await banco.salvarSubmissao(record);
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
              sessionBundleManagerProvider.overrideWithValue(sessionManager),
            ],
            child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
          ),
        );
        await _aguardarCargaHistorico(tester);

        expect(find.text('Via Legada Com Assinatura'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Excluir'));
        await tester.pumpAndSettle();

        expect(find.text('Excluir Protocolo'), findsOneWidget);
        await tester.tap(find.widgetWithText(TextButton, 'Excluir'));
        await tester.pumpAndSettle();

        expect(relatorioPdf.existsSync(), isFalse);
        expect(relatorioEpubIrmao.existsSync(), isFalse);
        expect(arqAssinatura.existsSync(), isFalse);
        expect(dirSessao.existsSync(), isFalse);
        expect(banco.listarSubmissoesSync(), isEmpty);

        await tester.runAsync(() async {
          await banco.fechar();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
      },
    );

    testWidgets(
      'Menu de 3 pontinhos exibe "Criar cópia" tanto para GERADO quanto EM PROGRESSO e abre WizardScreen na nova sessão com sufixo (Cópia)',
      (tester) async {
        late Directory tempDir;
        late BancoDadosLocal banco;
        late SessionBundleManager sessionManager;
        late SubmissionRecord recordGerado;
        late SubmissionRecord recordRascunho;

        const yamlTeste = '''
protocolo:
  id: manutencao_ferragens
  nome: "Manutenção de Proteções Fixas"
  versao: "1.0.0"
  blocos:
    - id: via
      titulo: "Identificação da Via"
      steps:
        - id: s1
          conteudos:
            - id: via_nome
              campo_simples:
                label: "Nome da via"
                tipo: TEXT
                obrigatorio: true
''';

        await tester.runAsync(() async {
          tempDir = await Directory.systemTemp.createTemp('hist_screen_dup_');
          banco = await BancoDadosLocal.abrirEmMemoria();
          sessionManager = SessionBundleManager(
            baseDirectoryGetter: () async => tempDir,
          );

          final regPb = Registro(
            idSessao: 'sessao_orig_1',
            idProtocolo: 'manutencao_ferragens',
            versaoProtocolo: '1.0.0',
            yamlConteudo: yamlTeste,
            respostas: [
              MapEntry('via_nome', Resposta(texto: 'Via do Diedro')),
            ],
          );
          await sessionManager.saveManifest(
            sessionId: 'sessao_orig_1',
            binarypb: regPb.writeToBuffer(),
          );

          recordGerado = SubmissionRecord()
            ..idSessao = 'sessao_orig_1'
            ..idProtocolo = 'manutencao_ferragens'
            ..nomeProtocolo = 'Manutenção de Proteções Fixas'
            ..tituloExibicao = 'Via do Diedro'
            ..tipoRegistro = SubmissionTipoRegistro.manutencao
            ..dataInclusao = DateTime(2026, 10, 20)
            ..status = SubmissionStatus.gerado
            ..pdfPath = '/tmp/via.pdf';

          recordRascunho = SubmissionRecord()
            ..idSessao = 'sessao_rasc_1'
            ..idProtocolo = 'manutencao_ferragens'
            ..nomeProtocolo = 'Manutenção de Proteções Fixas'
            ..tituloExibicao = 'Via em Rascunho'
            ..tipoRegistro = SubmissionTipoRegistro.manutencao
            ..dataInclusao = DateTime(2026, 10, 19)
            ..status = SubmissionStatus.emProgresso;

          await banco.salvarSubmissao(recordGerado);
          await banco.salvarSubmissao(recordRascunho);
        });

        late WidgetRef capturedRef;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
              sessionBundleManagerProvider.overrideWithValue(sessionManager),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    capturedRef = ref;
                    return const HistoryScreen();
                  },
                ),
              ),
            ),
          ),
        );
        await _aguardarCargaHistorico(tester);

        final botoesMenu = find.byIcon(Icons.more_vert);
        expect(botoesMenu, findsNWidgets(2));
        await tester.tap(botoesMenu.at(1));
        await tester.pumpAndSettle();
        expect(find.text('Continuar preenchimento'), findsOneWidget);
        expect(find.text('Criar cópia'), findsOneWidget);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await tester.tap(botoesMenu.at(0));
        await tester.pumpAndSettle();
        expect(find.text('Abrir Relatório'), findsOneWidget);
        expect(find.text('Editar'), findsOneWidget);
        expect(find.text('Criar cópia'), findsOneWidget);

        await tester.tap(find.text('Criar cópia'));
        await tester.pump();

        expect(find.text('Criando cópia do relatório...'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsWidgets);

        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();

        expect(find.byType(WizardScreen), findsOneWidget);
        final wizardState = capturedRef.read(wizardControllerProvider);
        expect(wizardState.sessionId, isNot(equals('sessao_orig_1')));
        expect(
          wizardState.answers['route_name']?.texto,
          equals('Via do Diedro (Cópia)'),
        );

        await tester.runAsync(() async {
          await capturedRef
              .read(wizardControllerProvider.notifier)
              .flushAutoSave();
          await banco.fechar();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
      },
    );

    testWidgets(
      'Renderiza títulos, abas, menus e diálogo de exclusão localizados em Inglês, Árabe e Japonês sem overflow visual',
      (tester) async {
        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 's1'
              ..nomeProtocolo = 'Route A'
              ..dataInclusao = DateTime(2026, 5, 10)
              ..status = SubmissionStatus.gerado
              ..pdfPath = '/docs/a.pdf',
            SubmissionRecord()
              ..idSessao = 's2'
              ..nomeProtocolo = 'Draft B'
              ..dataInclusao = DateTime(2026, 5, 9)
              ..status = SubmissionStatus.emProgresso,
          ],
        );

        late WidgetRef refCapturado;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              localesSistemaProvider.overrideWithValue(const [Locale('en')]),
              bancoDadosLocalProvider.overrideWithValue(banco),
            ],
            child: MaterialApp(
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: ResolvedorIdioma.localesSuportados,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    refCapturado = ref;
                    return const HistoryScreen();
                  },
                ),
              ),
            ),
          ),
        );
        await _aguardarCargaHistorico(tester);

        expect(tester.takeException(), isNull);
        expect(find.text('History'), findsOneWidget);
        expect(find.text('GENERATED'), findsOneWidget);
        expect(find.text('IN PROGRESS'), findsOneWidget);

        final botoesMenu = find.byIcon(Icons.more_vert);
        await tester.tap(botoesMenu.at(0));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await tester.pumpAndSettle();

        await tester.tap(botoesMenu.at(1));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('ar');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('السجل'), findsOneWidget);

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('ja');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('履歴'), findsOneWidget);
      },
    );

    testWidgets(
      'Exibe estado vazio em PT e EN ao alternar entre Manutenções e Materiais',
      (tester) async {
        final banco = await _abrirBancoComRegistros(tester, registros: const []);
        late WidgetRef refCapturado;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              localesSistemaProvider.overrideWithValue(const [Locale('pt')]),
              bancoDadosLocalProvider.overrideWithValue(banco),
            ],
            child: MaterialApp(
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: ResolvedorIdioma.localesSuportados,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    refCapturado = ref;
                    return const HistoryScreen();
                  },
                ),
              ),
            ),
          ),
        );
        await _aguardarCargaHistorico(tester);

        expect(find.text('Nenhum relatório preenchido.'), findsOneWidget);
        await tester.tap(find.text('MATERIAIS'));
        await tester.pumpAndSettle();
        expect(find.text('Nenhum material cadastrado.'), findsOneWidget);

        await tester.tap(find.text('MANUTENÇÕES'));
        await tester.pumpAndSettle();
        expect(find.text('Nenhum relatório preenchido.'), findsOneWidget);

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('en');
        await tester.pumpAndSettle();
        expect(find.text('No reports completed.'), findsOneWidget);
        await tester.tap(find.text('MATERIALS'));
        await tester.pumpAndSettle();
        expect(find.text('No materials registered.'), findsOneWidget);
      },
    );

    testWidgets(
      'Exibe mensagem de erro quando a leitura do SQLite falha com banco fechado',
      (tester) async {
        late BancoDadosLocal bancoFechado;
        await tester.runAsync(() async {
          bancoFechado = await BancoDadosLocal.abrirEmMemoria();
          await bancoFechado.fechar();
        });

        await tester.pumpWidget(_montarTelaHistorico(banco: bancoFechado));
        await _aguardarCargaHistorico(tester);

        expect(find.textContaining('Erro:'), findsOneWidget);
      },
    );

    testWidgets(
      'Exibe SnackBar de erro ao tocar em item EM PROGRESSO ou tentar duplicar sessão ausente em disco',
      (tester) async {
        final loggerFake = RegistroLoggerFake();
        RegistroLogger.instancia = loggerFake;
        addTearDown(RegistroLogger.resetarParaTestes);

        final tempDir = Directory.systemTemp.createTempSync('hist_err_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
        final sessionManager = SessionBundleManager(
          baseDirectoryGetter: () async => tempDir,
        );
        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 'sessao_inexistente'
              ..nomeProtocolo = ''
              ..tituloExibicao = ''
              ..dataInclusao = DateTime(2026, 11, 8)
              ..status = SubmissionStatus.emProgresso,
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
              sessionBundleManagerProvider.overrideWithValue(sessionManager),
            ],
            child: const MaterialApp(home: Scaffold(body: HistoryScreen())),
          ),
        );
        await _aguardarCargaHistorico(tester);

        expect(find.text('Protocolo'), findsOneWidget);
        await tester.tap(find.text('Protocolo'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Erro ao carregar sessão:'), findsOneWidget);

        ScaffoldMessenger.of(
          tester.element(find.byType(HistoryScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Criar cópia'));
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();
        expect(find.textContaining('Erro ao criar cópia:'), findsOneWidget);
        expect(loggerFake.errosRegistrados, hasLength(2));
      },
    );

    testWidgets(
      'Exibe Icons.cloud_done_outlined quando enviadoNuvem=true, Icons.cloud_upload_outlined quando enviadoNuvem=false e aciona sincronização manual',
      (tester) async {
        final banco = await _abrirBancoComRegistros(
          tester,
          registros: [
            SubmissionRecord()
              ..idSessao = 's_sincronizado'
              ..nomeProtocolo = 'Via na Nuvem'
              ..dataInclusao = DateTime(2026, 11, 8)
              ..status = SubmissionStatus.gerado
              ..pdfPath = '/docs/a.pdf'
              ..enviadoNuvem = true,
            SubmissionRecord()
              ..idSessao = 's_pendente'
              ..nomeProtocolo = 'Via Pendente Upload'
              ..dataInclusao = DateTime(2026, 11, 7)
              ..status = SubmissionStatus.gerado
              ..pdfPath = '/docs/b.pdf'
              ..enviadoNuvem = false,
          ],
        );

        await tester.pumpWidget(_montarTelaHistorico(banco: banco));
        await _aguardarCargaHistorico(tester);

        expect(find.byIcon(Icons.cloud_done_outlined), findsOneWidget);
        expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);

        final botaoSync = find.byKey(const Key('botao_sincronizar_nuvem'));
        expect(botaoSync, findsOneWidget);
        await tester.tap(botaoSync);
        await tester.pump();
      },
    );
  });
}
