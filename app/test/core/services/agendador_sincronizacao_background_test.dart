// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:fixalog/core/models/local/feedback_record.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/agendador_sincronizacao_background.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/sincronizador_nuvem_service.dart';
import 'package:fixalog/features/feedback/services/servico_fila_feedback.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import '../../fakes/autenticacao_nuvem_service_fake.dart';
import '../../fakes/crypto_service_fake.dart';
import '../../fakes/sincronizador_nuvem_service_fake.dart';

Uint8List _criarEpubMinimo() {
  final archive = Archive();
  final bytes = utf8.encode('<html><body>Laudo</body></html>');
  archive.addFile(ArchiveFile('OEBPS/relatorio.xhtml', bytes.length, bytes));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late BancoDadosLocal banco;
  late AutenticacaoNuvemServiceFake auth;
  late ClienteHttpFixalogNuvemFake clienteNuvem;
  late SincronizadorNuvemService sincronizadorNuvem;
  late ServicoFilaFeedback servicoFeedback;
  late HttpServer servidorFeedback;
  HttpOverrides? overridesOriginais;
  int chamadasFeedbackHttp = 0;

  setUp(() async {
    overridesOriginais = HttpOverrides.current;
    HttpOverrides.global = null;
    tempDir = Directory.systemTemp.createTempSync('fixalog_agendador_bg_test_');
    banco = await BancoDadosLocal.abrirEmMemoria();
    auth = AutenticacaoNuvemServiceFake(crypto: CryptoServiceFake());
    await auth.entrarComProvedorOidc(ProvedorOidc.google);
    clienteNuvem = ClienteHttpFixalogNuvemFake();
    sincronizadorNuvem = SincronizadorNuvemService(
      banco: banco,
      autenticacaoService: auth,
      clienteHttp: clienteNuvem,
    );
    chamadasFeedbackHttp = 0;
    servidorFeedback = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    servidorFeedback.listen((HttpRequest req) async {
      chamadasFeedbackHttp++;
      await req.drain<void>();
      req.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write('{"ok":true}');
      await req.response.close();
    });
    servicoFeedback = ServicoFilaFeedback(
      banco: banco,
      autenticacaoService: auth,
      obterDiretorioSuporte: () async => tempDir,
      urlEdgeFunction: 'http://127.0.0.1:${servidorFeedback.port}/feedback',
    );
  });

  tearDown(() async {
    HttpOverrides.global = overridesOriginais;
    await servidorFeedback.close(force: true);
    await banco.fechar();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('AgendadorSincronizacaoBackground', () {
    test('Aborta instantaneamente em Modo Avião sem realizar chamadas HTTP e aplica backoff', () async {
      final epubFile = File(p.join(tempDir.path, 'pendente.epub'))
        ..writeAsBytesSync(_criarEpubMinimo());
      await banco.salvarSubmissao(
        SubmissionRecord()
          ..idSessao = 's_aviao'
          ..idProtocolo = 'manutencao_ferragens'
          ..nomeProtocolo = 'Via Offline'
          ..tipoRegistro = SubmissionTipoRegistro.manutencao
          ..status = SubmissionStatus.gerado
          ..epubPath = epubFile.path
          ..enviadoNuvem = false,
      );

      final agendador = AgendadorSincronizacaoBackground(
        banco: banco,
        sincronizadorNuvem: sincronizadorNuvem,
        servicoFilaFeedback: servicoFeedback,
        verificadorRedeAtiva: () async => false,
        intervalosBackoff: const [
          Duration(milliseconds: 20),
          Duration(milliseconds: 40),
        ],
      );
      addTearDown(agendador.cancelarTimer);

      final executou = await agendador.executarCicloSeNecessario();
      expect(executou, isFalse);
      expect(clienteNuvem.ordemIdsEnviados, isEmpty);
      expect(chamadasFeedbackHttp, equals(0));
      expect(agendador.timerAtivo, isTrue);
      expect(agendador.indiceBackoffAtual, equals(1));
    });

    test('Processa filas pendentes de laudos e feedbacks quando há rede e desliga timer ao zerar fila', () async {
      final epubFile = File(p.join(tempDir.path, 'laudo_ok.epub'))
        ..writeAsBytesSync(_criarEpubMinimo());
      await banco.salvarSubmissao(
        SubmissionRecord()
          ..idSessao = 's_sync_bg'
          ..idProtocolo = 'manutencao_ferragens'
          ..nomeProtocolo = 'Via Online'
          ..tipoRegistro = SubmissionTipoRegistro.manutencao
          ..status = SubmissionStatus.gerado
          ..epubPath = epubFile.path
          ..enviadoNuvem = false,
      );
      await banco.inserirFeedback(
        FeedbackRecord(
          idFeedback: 'fb_1',
          mensagem: 'Feedback pendente',
          categoria: 'aplicativo',
          caminhoImagem: '',
          metadadosJson: '{}',
          dataCriacao: DateTime.utc(2026, 11, 9),
          enviado: false,
        ),
      );

      bool redeAtiva = true;
      final agendador = AgendadorSincronizacaoBackground(
        banco: banco,
        sincronizadorNuvem: sincronizadorNuvem,
        servicoFilaFeedback: servicoFeedback,
        verificadorRedeAtiva: () async => redeAtiva,
        intervalosBackoff: const [Duration(milliseconds: 15)],
      );
      addTearDown(agendador.cancelarTimer);

      clienteNuvem.deveLancarErroRede = true;
      final execucoesConcorrentes = await Future.wait([
        agendador.iniciarMonitoramento(),
        agendador.executarCicloSeNecessario(),
      ]);
      expect(execucoesConcorrentes, contains(true));
      expect(agendador.timerAtivo, isTrue);

      clienteNuvem.deveLancarErroRede = false;
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(clienteNuvem.ordemIdsEnviados, contains('s_sync_bg'));
      expect(chamadasFeedbackHttp, equals(1));
      expect(await agendador.possuiItensPendentes(), isFalse);
      expect(agendador.timerAtivo, isFalse);
      expect(agendador.indiceBackoffAtual, equals(0));

      await agendador.aoRetomarAplicativo();
      expect(agendador.timerAtivo, isFalse);
    });

    test('Pausa o timer periódico após esgotar os intervalos de backoff e reinicia a sequência ao retomar o aplicativo', () async {
      await banco.inserirFeedback(
        FeedbackRecord(
          idFeedback: 'fb_loop_guard',
          mensagem: 'Feedback aguardando App Check',
          categoria: 'aplicativo',
          caminhoImagem: '',
          metadadosJson: '{}',
          dataCriacao: DateTime.utc(2026, 11, 22),
          enviado: false,
        ),
      );

      var tentativasRede = 0;
      final serverFalha = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => serverFalha.close(force: true));
      serverFalha.listen((HttpRequest req) async {
        tentativasRede++;
        await req.drain<void>();
        req.response
          ..statusCode = 503
          ..write('Indisponivel');
        await req.response.close();
      });

      final servicoFeedbackFalhando = ServicoFilaFeedback(
        banco: banco,
        autenticacaoService: auth,
        obterDiretorioSuporte: () async => tempDir,
        urlEdgeFunction: 'http://127.0.0.1:${serverFalha.port}/feedback',
      );

      final agendador = AgendadorSincronizacaoBackground(
        banco: banco,
        sincronizadorNuvem: sincronizadorNuvem,
        servicoFilaFeedback: servicoFeedbackFalhando,
        verificadorRedeAtiva: () async => true,
        intervalosBackoff: const [
          Duration(milliseconds: 20),
          Duration(milliseconds: 25),
          Duration(milliseconds: 30),
        ],
      );
      addTearDown(agendador.cancelarTimer);

      await agendador.iniciarMonitoramento();
      expect(tentativasRede, equals(1));
      expect(agendador.timerAtivo, isTrue);
      expect(agendador.indiceBackoffAtual, equals(1));

      await Future<void>.delayed(const Duration(milliseconds: 220));

      expect(tentativasRede, equals(4));
      expect(agendador.timerAtivo, isFalse);
      expect(agendador.indiceBackoffAtual, equals(3));

      await agendador.aoRetomarAplicativo();
      expect(tentativasRede, equals(5));
      expect(agendador.timerAtivo, isTrue);
      expect(agendador.indiceBackoffAtual, equals(1));
      agendador.cancelarTimer();
    });

    test('Valida verificador de interface de rede padrão, ausência de banco e provider Riverpod', () async {
      final resultadoInterface =
          await AgendadorSincronizacaoBackground.verificarInterfaceRedeAtivaPadrao();
      expect(resultadoInterface, isA<bool>());

      final semBanco = AgendadorSincronizacaoBackground(
        banco: null,
        sincronizadorNuvem: sincronizadorNuvem,
        servicoFilaFeedback: servicoFeedback,
      );
      expect(await semBanco.possuiItensPendentes(), isFalse);
      expect(await semBanco.executarCicloSeNecessario(), isFalse);

      final container = ProviderContainer(
        overrides: [bancoDadosLocalProvider.overrideWithValue(banco)],
      );
      addTearDown(container.dispose);
      expect(
        container.read(agendadorSincronizacaoBackgroundProvider),
        isA<AgendadorSincronizacaoBackground>(),
      );
    });
  });
}
