// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';

import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/smoke_ci/configuracao_smoke_ci.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/captura_screenshots_lojas_main.dart';

void main() {
  testWidgets(
    'executarCapturaScreenshotsLojasFixalog troca idioma via Riverpod (pt-BR e ar RTL), popula histórico e sincroniza WebView sem deadlock',
    (WidgetTester tester) async {
      final dirTemp = Directory.systemTemp.createTempSync('fixalog_cap_e2e_');
      addTearDown(() {
        if (dirTemp.existsSync()) dirTemp.deleteSync(recursive: true);
      });

      final banco = await tester.runAsync(BancoDadosLocal.abrirEmMemoria);
      addTearDown(() async {
        await tester.runAsync(() => banco!.fechar());
      });

      final totalSubmissoesNoHistorico = <String, int>{};
      final capturasRecebidas = <String>[];
      final textosObservadosPorCaptura = <String, List<String>>{};
      final direcoesObservadas = <String, TextDirection>{};
      final xhtmlsGerados = <String, String>{};
      var concluidoComSucesso = false;
      const token = 'token-teste-captura-123';

      // IMPORTANTE: bind + listen devem ser registrados DENTRO de tester.runAsync
      // para que os callbacks do HttpServer executem fora da zona FakeAsync.
      final servidor = await tester.runAsync(() async {
        final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        s.listen((HttpRequest req) async {
          final caminho = req.uri.path;
          if (req.headers.value('X-Captura-Token') != token) {
            await req.drain<void>();
            req.response.statusCode = HttpStatus.unauthorized;
            await req.response.close();
            return;
          }
          if (req.method == 'GET' && caminho == '/__captura__/roteiro.json') {
            await req.drain<void>();
            req.response.statusCode = HttpStatus.ok;
            req.response.headers.contentType = ContentType.json;
            req.response.write(
              jsonEncode(<String, Object>{
                'idiomas': const <String>['pt-BR', 'ar'],
                'telas': const <String>[
                  'selecao_protocolo',
                  'wizard_vistoria',
                  'laudo_epub_assinado',
                  'historico_offline',
                ],
              }),
            );
            await req.response.close();
            return;
          }
          if (req.method == 'POST' && caminho == '/__captura__/tela-pronta') {
            await req.drain<void>();
            final locale = req.uri.queryParameters['locale']!;
            final tela = req.uri.queryParameters['tela']!;
            final chave = '$locale/$tela';
            capturasRecebidas.add(chave);
            if (tela == 'wizard_vistoria') {
              await banco!.salvarSubmissao(
                SubmissionRecord()
                  ..idSessao = 'rascunho-wizard-$locale'
                  ..idProtocolo = 'manutencao'
                  ..nomeProtocolo = 'Rascunho $locale'
                  ..tituloExibicao = 'Rascunho $locale'
                  ..tipoRegistro = SubmissionTipoRegistro.manutencao
                  ..dataInclusao = DateTime.utc(2027, 1, 1)
                  ..hashAssinatura = ''
                  ..pdfPath = ''
                  ..epubPath = ''
                  ..protobufPath = ''
                  ..enviadoNuvem = false
                  ..status = SubmissionStatus.emProgresso,
              );
            }
            if (tela == 'historico_offline') {
              totalSubmissoesNoHistorico[locale] =
                  (await banco!.listarSubmissoes()).length;
            }

            final textos = find
                .byType(Text)
                .evaluate()
                .map((e) => (e.widget as Text).data ?? '')
                .where((t) => t.isNotEmpty)
                .toList();
            textosObservadosPorCaptura[chave] = textos;

            final dirWidgets = find.byType(Directionality).evaluate().toList();
            if (dirWidgets.isNotEmpty) {
              direcoesObservadas[chave] =
                  (dirWidgets.last.widget as Directionality).textDirection;
            }

            req.response.statusCode = HttpStatus.ok;
            req.response.headers.contentType = ContentType.json;
            req.response.write(jsonEncode(<String, Object>{'capturado': true}));
            await req.response.close();
            return;
          }
          if (req.method == 'POST' && caminho == '/__captura__/concluido') {
            final corpo = await utf8.decoder.bind(req).join();
            final json = jsonDecode(corpo) as Map<String, dynamic>;
            concluidoComSucesso = json['sucesso'] == true;
            req.response.statusCode = HttpStatus.ok;
            req.response.headers.contentType = ContentType.json;
            req.response.write(jsonEncode(<String, Object>{'ok': true}));
            await req.response.close();
            return;
          }
          await req.drain<void>();
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
        });
        return s;
      });
      addTearDown(() async {
        await tester.runAsync(() => servidor!.close(force: true));
      });

      final config = ConfiguracaoSmokeCi.validar(
        servidorUrl: 'http://127.0.0.1:${servidor!.port}',
        token: token,
      );

      final httpOverridesAnterior = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = httpOverridesAnterior);

      await executarCapturaScreenshotsLojasFixalog(
        configOverride: config,
        bancoOverride: banco,
        dirTempOverride: dirTemp,
        executarRedeOverride: <T>(Future<T> Function() acao) async =>
            (await tester.runAsync<T>(acao)) as T,
        montadorAppOverride: (Widget app) async {
          await tester.pumpWidget(app);
        },
        aguardarQuadrosOverride: () async {
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
        },
        webViewBuilderOverride: (BuildContext _, String caminhoXhtml, VoidCallback aoConcluir) {
          xhtmlsGerados[caminhoXhtml] = File(caminhoXhtml).readAsStringSync();
          Future<void>.microtask(aoConcluir);
          return const SizedBox(key: ValueKey<String>('webview-simulado'));
        },
      );

      expect(concluidoComSucesso, isTrue);
      expect(capturasRecebidas.length, equals(8));

      // Garante que rascunhos criados ao abrir WizardScreen são descartados antes do histórico,
      // impedindo vazamento de sessões de idiomas anteriores (mantendo apenas os 2 laudos demo).
      expect(totalSubmissoesNoHistorico['pt-BR'], equals(2));
      expect(totalSubmissoesNoHistorico['ar'], equals(2));
      final restantes = await tester.runAsync(() => banco!.listarSubmissoes());
      expect(
        restantes!.every((s) => s.status == SubmissionStatus.gerado),
        isTrue,
      );

      // Verifica histórico populado (não vazio) em pt-BR e ar.
      expect(
        textosObservadosPorCaptura['pt-BR/historico_offline']!.join(' '),
        contains('Pedra Grande'),
      );
      expect(
        textosObservadosPorCaptura['ar/historico_offline']!.join(' '),
        contains('Pedra Grande'),
      );

      // Verifica que pt-BR e ar renderizam textos realmente distintos (não congelados em inglês) e RTL em árabe.
      final textosPt = textosObservadosPorCaptura['pt-BR/selecao_protocolo']!.join(' ');
      final textosAr = textosObservadosPorCaptura['ar/selecao_protocolo']!.join(' ');
      expect(textosPt, isNot(equals(textosAr)));
      expect(direcoesObservadas['ar/selecao_protocolo'], equals(TextDirection.rtl));

      // Verifica que o XHTML real gerado pelo EpubDocumentBuilder respeita lang e dir="rtl" em árabe.
      final xhtmlAr = xhtmlsGerados.entries
          .firstWhere((e) => e.key.contains('captura_laudo_ar'))
          .value;
      expect(xhtmlAr, contains('dir="rtl"'));
      expect(xhtmlAr, contains('estilo.css'));
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
