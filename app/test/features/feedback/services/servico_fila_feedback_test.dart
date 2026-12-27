// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/models/local/identity_record.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/crypto_service.dart';
import 'package:fixalog/core/services/gravador_breadcrumbs.dart';
import 'package:fixalog/core/services/servico_telemetria.dart';
import 'package:fixalog/features/feedback/services/servico_fila_feedback.dart';
import 'package:fixalog/features/feedback/utils/compressor_imagem_feedback.dart';

import '../../../fakes/autenticacao_nuvem_service_fake.dart';
import '../../../fakes/registro_logger_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ServicoFilaFeedback — Enfileiramento SQLite, Envio Multipart e Limpeza', () {
    late BancoDadosLocal banco;
    late Directory tempDir;
    late RegistroLoggerFake loggerFake;
    late AutenticacaoNuvemServiceFake authFake;
    late CompressorImagemFeedback compressorDeterministico;
    HttpOverrides? overridesOriginais;

    setUp(() async {
      overridesOriginais = HttpOverrides.current;
      HttpOverrides.global = null;
      banco = await BancoDadosLocal.abrirEmMemoria();
      tempDir = await Directory.systemTemp.createTemp('fila_feedback_test_');
      loggerFake = RegistroLoggerFake();
      authFake = AutenticacaoNuvemServiceFake(
        crypto: CryptoService(),
        tokenAppCheckRetornado: 'token_app_check_teste_123',
        sessaoArmazenada: const SessaoUsuarioNuvem(
          userId: 'usr_teste_001',
          email: 'renato@aresta.com',
          provedor: ProvedorOidc.google,
          nomeCompleto: 'Renato Auditor',
          clubeAssociacao: 'FEMERJ',
          jwtSupabase: 'jwt_123',
          atestadoOidcJwt: 'oidc_123',
          fingerprintChavePublica: 'fp_123',
        ),
      );
      compressorDeterministico = CompressorImagemFeedback(
        logger: loggerFake,
        compressaoNativa: (
          bytes, {
          required quality,
          required minWidth,
          required minHeight,
        }) async => Uint8List.fromList([82, 73, 70, 70]),
      );
    });

    tearDown(() async {
      HttpOverrides.global = overridesOriginais;
      await banco.fechar();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'enfileirarEDespacharFeedback persiste no SQLite, transmite via HTTP multipart real com X-Firebase-AppCheck e remove imagem após HTTP 200',
      () async {
        await banco.salvarIdentidade(
          IdentityRecord()
            ..nome = 'Renato Auditor'
            ..clubeAssociacao = 'FEMERJ'
            ..dataRegistro = DateTime.utc(2026, 11, 9),
        );

        String? headerAppCheckRecebido;
        String? descricaoRecebida;
        String? categoriaRecebida;
        Map<String, dynamic>? metadadosRecebidos;
        String? nomeArquivoRecebido;

        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        server.listen((HttpRequest request) async {
          headerAppCheckRecebido = request.headers.value('x-firebase-appcheck');
          final corpoBytes = await request.expand((chunk) => chunk).toList();
          final bodyTexto = utf8.decode(corpoBytes, allowMalformed: true);
          if (bodyTexto.contains('Inconsistência no Bloco 3')) {
            descricaoRecebida = 'Inconsistência no Bloco 3';
          }
          if (bodyTexto.contains('protocolo')) {
            categoriaRecebida = 'protocolo';
          }
          if (bodyTexto.contains('screenshot.webp')) {
            nomeArquivoRecebido = 'screenshot.webp';
          }
          final matchMeta = RegExp(
            r'\{"app":"fixalog".*\}',
          ).firstMatch(bodyTexto);
          if (matchMeta != null) {
            metadadosRecebidos =
                jsonDecode(matchMeta.group(0)!) as Map<String, dynamic>;
          }
          request.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('{"ok":true}');
          await request.response.close();
        });

        final servico = ServicoFilaFeedback(
          banco: banco,
          autenticacaoService: authFake,
          compressorImagem: compressorDeterministico,
          logger: loggerFake,
          obterDiretorioSuporte: () async => tempDir,
          geradorIdFeedback: () => 'fb-sucesso-001',
          urlEdgeFunction:
              'http://127.0.0.1:${server.port}/functions/v1/app-feedback',
        );

        GravadorBreadcrumbs.resetarParaTestes();
        await ServicoTelemetria.instancia.registrarNavegacaoAba('configuracoes');

        final registro = await servico.enfileirarEDespacharFeedback(
          mensagem: 'Inconsistência no Bloco 3',
          capturaTela: Uint8List.fromList([1, 2, 3, 4]),
          categoria: 'protocolo',
          metadadosExtras: {'id_protocolo': 'manutencao_ferragens'},
        );

        expect(registro.idFeedback, equals('fb-sucesso-001'));
        expect(headerAppCheckRecebido, equals('token_app_check_teste_123'));
        expect(descricaoRecebida, equals('Inconsistência no Bloco 3'));
        expect(categoriaRecebida, equals('protocolo'));
        expect(nomeArquivoRecebido, equals('screenshot.webp'));
        expect(metadadosRecebidos?['autor_nome'], equals('Renato Auditor'));
        expect(metadadosRecebidos?['clube'], equals('FEMERJ'));
        expect(
          metadadosRecebidos?['id_protocolo'],
          equals('manutencao_ferragens'),
        );
        final breadcrumbsAnexados =
            metadadosRecebidos?['breadcrumbs'] as List<dynamic>?;
        expect(breadcrumbsAnexados, isNotNull);
        expect(breadcrumbsAnexados, isNotEmpty);
        expect(
          (breadcrumbsAnexados!.first as Map<String, dynamic>)['evento'],
          equals('navegar_aba'),
        );

        expect(await banco.listarFeedbacksPendentes(), isEmpty);
        expect(File(registro.caminhoImagem).existsSync(), isFalse);
      },
    );

    test(
      'mantém registro pendente e arquivo de imagem quando offline (SocketException) ou HTTP 500, rebaixando falha de rede para logAviso',
      () async {
        // 1. Porta fechada em loopback para produzir SocketException real do SO
        final serverFechado = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );
        final portaFechada = serverFechado.port;
        await serverFechado.close(force: true);

        final compressorPng = CompressorImagemFeedback(
          logger: loggerFake,
          compressaoNativa: (
            bytes, {
            required quality,
            required minWidth,
            required minHeight,
          }) async => Uint8List(0),
        );

        final servicoOffline = ServicoFilaFeedback(
          banco: banco,
          autenticacaoService: authFake,
          compressorImagem: compressorPng,
          logger: loggerFake,
          obterDiretorioSuporte: () async => tempDir,
          geradorIdFeedback: () => 'fb-offline-002',
          urlEdgeFunction: 'http://127.0.0.1:$portaFechada/feedback',
        );

        final registro = await servicoOffline.enfileirarEDespacharFeedback(
          mensagem: 'Relato sem rede na falésia',
          capturaTela: Uint8List.fromList([137, 80, 78, 71]),
          categoria: 'aplicativo',
        );

        final pendentes = await banco.listarFeedbacksPendentes();
        expect(pendentes, hasLength(1));
        expect(pendentes.single.idFeedback, equals('fb-offline-002'));
        expect(registro.caminhoImagem, endsWith('.png'));
        expect(File(registro.caminhoImagem).existsSync(), isTrue);
        expect(loggerFake.errosRegistrados, isEmpty);
        expect(
          loggerFake.avisosRegistrados,
          contains(contains('Falha ao despachar feedback (fb-offline-002)')),
        );

        // 2. Servidor HTTP loopback real para 503, 500 e recuperação 201
        var modoFalha = 'erro_503';
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));

        server.listen((HttpRequest request) async {
          await request.drain<void>();
          if (modoFalha == 'erro_503') {
            request.response
              ..statusCode = 503
              ..write('Gateway indisponivel');
          } else if (modoFalha == 'erro_500') {
            request.response
              ..statusCode = 500
              ..write('Erro interno');
          } else {
            request.response
              ..statusCode = 201
              ..headers.contentType = ContentType.json
              ..write('{"ok":true}');
          }
          await request.response.close();
        });

        final servicoOnline = ServicoFilaFeedback(
          banco: banco,
          autenticacaoService: authFake,
          compressorImagem: compressorPng,
          logger: loggerFake,
          obterDiretorioSuporte: () async => tempDir,
          urlEdgeFunction: 'http://127.0.0.1:${server.port}/feedback',
        );

        // HTTP 503 (transitório) mantém na fila e registra apenas aviso
        expect(await servicoOnline.processarFilaPendentes(), equals(0));
        expect(await banco.listarFeedbacksPendentes(), hasLength(1));
        expect(loggerFake.errosRegistrados, isEmpty);

        // HTTP 500 (erro definitivo) mantém na fila e registra erro no Sentry
        modoFalha = 'erro_500';
        expect(await servicoOnline.processarFilaPendentes(), equals(0));
        expect(await banco.listarFeedbacksPendentes(), hasLength(1));
        expect(loggerFake.errosRegistrados, hasLength(1));

        // Erro inesperado não-rede (falha no provedor App Check) registra erro e mantém na fila
        authFake.deveFalharAppCheck = true;
        expect(await servicoOnline.processarFilaPendentes(), equals(0));
        expect(loggerFake.errosRegistrados, hasLength(2));
        authFake.deveFalharAppCheck = false;

        // Recuperação de sinal envia o item pendente e limpa o arquivo
        modoFalha = 'ok';
        expect(await servicoOnline.processarFilaPendentes(), equals(1));
        expect(await banco.listarFeedbacksPendentes(), isEmpty);
        expect(File(registro.caminhoImagem).existsSync(), isFalse);
      },
    );

    test(
      'trata captura de tela vazia, banco nulo e provider Riverpod com segurança',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((HttpRequest request) async {
          await request.drain<void>();
          request.response
            ..statusCode = 200
            ..write('OK');
          await request.response.close();
        });

        final servicoSemBanco = ServicoFilaFeedback(
          banco: null,
          autenticacaoService: authFake,
          compressorImagem: compressorDeterministico,
          logger: loggerFake,
          obterDiretorioSuporte: () async => tempDir,
          urlEdgeFunction: 'http://127.0.0.1:${server.port}/feedback',
        );

        final reg = await servicoSemBanco.enfileirarEDespacharFeedback(
          mensagem: 'Feedback sem imagem e sem banco',
          capturaTela: Uint8List(0),
          despacharImediatamente: false,
        );
        expect(reg.caminhoImagem, isEmpty);
        expect(await servicoSemBanco.processarFilaPendentes(), equals(0));
        expect(await servicoSemBanco.enviarItemFeedback(reg), isTrue);

        final container = ProviderContainer(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(banco),
          ],
        );
        addTearDown(container.dispose);
        expect(
          container.read(servicoFilaFeedbackProvider),
          isA<ServicoFilaFeedback>(),
        );
      },
    );

    test(
      'realiza mock gracioso em desenvolvimento e suspende envio silenciosamente em produção quando o token do App Check é nulo ou vazio',
      () async {
        authFake.tokenAppCheckRetornado = null;
        var chamouHttp = false;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        server.listen((HttpRequest request) async {
          chamouHttp = true;
          await request.drain<void>();
          request.response.statusCode = 500;
          await request.response.close();
        });

        final urlLocal = 'http://127.0.0.1:${server.port}/feedback';

        final servicoDevMock = ServicoFilaFeedback(
          banco: banco,
          autenticacaoService: authFake,
          compressorImagem: compressorDeterministico,
          logger: loggerFake,
          obterDiretorioSuporte: () async => tempDir,
          geradorIdFeedback: () => 'fb-dev-mock-001',
          urlEdgeFunction: urlLocal,
          emModoDesenvolvimento: true,
        );

        final registro = await servicoDevMock.enfileirarEDespacharFeedback(
          mensagem: 'Feedback em dev sem App Check registrado',
          capturaTela: Uint8List.fromList([1, 2, 3]),
        );

        expect(chamouHttp, isFalse);
        expect(await banco.listarFeedbacksPendentes(), isEmpty);
        expect(File(registro.caminhoImagem).existsSync(), isFalse);
        expect(
          loggerFake.infosRegistrados,
          contains(
            contains(
              '📝 [DEBUG MOCK] Feedback concluído localmente (App Check não registrado em dev): fb-dev-mock-001',
            ),
          ),
        );

        final servicoRelease = ServicoFilaFeedback(
          banco: banco,
          autenticacaoService: authFake,
          compressorImagem: compressorDeterministico,
          logger: loggerFake,
          obterDiretorioSuporte: () async => tempDir,
          geradorIdFeedback: () => 'fb-release-002',
          urlEdgeFunction: urlLocal,
          emModoDesenvolvimento: false,
        );
        final regRelease = await servicoRelease.enfileirarEDespacharFeedback(
          mensagem: 'Feedback em emulador rodando release oficial',
          capturaTela: Uint8List.fromList([4, 5, 6]),
        );
        expect(chamouHttp, isFalse);
        expect(loggerFake.errosRegistrados, isEmpty);
        expect(
          loggerFake.avisosRegistrados,
          contains(
            contains(
              'Envio de feedback (fb-release-002) adiado: token do App Check indisponível',
            ),
          ),
        );
        final pendentesRelease = await banco.listarFeedbacksPendentes();
        expect(pendentesRelease, hasLength(1));
        expect(
          pendentesRelease.single.idFeedback,
          equals(regRelease.idFeedback),
        );
        expect(File(regRelease.caminhoImagem).existsSync(), isTrue);
      },
    );
  });
}
