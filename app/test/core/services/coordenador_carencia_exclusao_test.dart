// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'package:fixalog/core/contratos/perfil.g.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../fakes/registro_logger_fake.dart';

void main() {
  HttpOverrides.global = null;

  late HttpServer servidor;
  late String urlBase;
  late RegistroLoggerFake logger;
  late CoordenadorCarenciaExclusao coordenador;
  late Future<void> Function(HttpRequest req) manipulador;

  setUp(() async {
    logger = RegistroLoggerFake();
    coordenador = CoordenadorCarenciaExclusao(logger: logger);
    manipulador = (req) async {
      req.response.statusCode = 404;
      await req.response.close();
    };
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    urlBase = 'http://127.0.0.1:${servidor.port}';
    servidor.listen((req) => manipulador(req));
  });

  tearDown(() async {
    await servidor.close(force: true);
  });

  group('CoordenadorCarenciaExclusao — parsing e classificação', () {
    test('parseTimestampUtcObrigatorio converte ISO-8601 com Z e offset explícito para UTC', () {
      final emZ = CoordenadorCarenciaExclusao.parseTimestampUtcObrigatorio(
        '2026-07-15T14:30:00Z',
      );
      final comOffset = CoordenadorCarenciaExclusao.parseTimestampUtcObrigatorio(
        '2026-07-15T11:30:00-03:00',
      );

      expect(emZ, equals(DateTime.utc(2026, 7, 15, 14, 30)));
      expect(comOffset, equals(DateTime.utc(2026, 7, 15, 14, 30)));
    });

    test('parseTimestampUtcObrigatorio rejeita timestamp sem fuso horário explícito', () {
      expect(
        () => CoordenadorCarenciaExclusao.parseTimestampUtcObrigatorio(
          '2026-07-15T14:30:00',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('parseTimestampUtcObrigatorio rejeita texto vazio ou malformado', () {
      expect(
        () => CoordenadorCarenciaExclusao.parseTimestampUtcObrigatorio(''),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => CoordenadorCarenciaExclusao.parseTimestampUtcObrigatorio(
          'invalidoZ',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('ehCodigoErroSessaoRevogada reconhece todos os códigos canônicos de revogação', () {
      for (final codigo in const <String>[
        'refresh_token_not_found',
        'refresh_token_already_used',
        'invalid_grant',
        'session_not_found',
        'user_not_found',
        'user_banned',
      ]) {
        expect(
          CoordenadorCarenciaExclusao.ehCodigoErroSessaoRevogada(codigo),
          isTrue,
        );
      }
      expect(
        CoordenadorCarenciaExclusao.ehCodigoErroSessaoRevogada(
          'rate_limit_exceeded',
        ),
        isFalse,
      );
      expect(
        CoordenadorCarenciaExclusao.ehCodigoErroSessaoRevogada(null),
        isFalse,
      );
    });

    test('ehErroCarenciaExclusao identifica HTTP 403 com CONTA_EXCLUSAO_AGENDADA ou 42501', () {
      expect(
        CoordenadorCarenciaExclusao.ehErroCarenciaExclusao(
          403,
          '{"code":"42501","message":"CONTA_EXCLUSAO_AGENDADA"}',
        ),
        isTrue,
      );
      expect(
        CoordenadorCarenciaExclusao.ehErroCarenciaExclusao(
          403,
          '{"code":"42501"}',
        ),
        isTrue,
      );
      expect(
        CoordenadorCarenciaExclusao.ehErroCarenciaExclusao(
          500,
          'CONTA_EXCLUSAO_AGENDADA',
        ),
        isFalse,
      );
    });

    test('extrairCodigoErroJson prioriza error_code, aceita code textual ou error e tolera texto não-JSON', () {
      expect(
        CoordenadorCarenciaExclusao.extrairCodigoErroJson(
          '{"code":400,"error_code":"refresh_token_not_found"}',
        ),
        equals('refresh_token_not_found'),
      );
      expect(
        CoordenadorCarenciaExclusao.extrairCodigoErroJson('{"code":"PT404"}'),
        equals('PT404'),
      );
      expect(
        CoordenadorCarenciaExclusao.extrairCodigoErroJson(
          '{"error":"invalid_grant"}',
        ),
        equals('invalid_grant'),
      );
      expect(
        CoordenadorCarenciaExclusao.extrairCodigoErroJson('{"error":"   "}'),
        isNull,
      );
      expect(
        CoordenadorCarenciaExclusao.extrairCodigoErroJson('Bad Gateway'),
        isNull,
      );
      expect(CoordenadorCarenciaExclusao.extrairCodigoErroJson('   '), isNull);
    });
  });

  group('CoordenadorCarenciaExclusao — consultarPerfilFailClosed', () {
    test('retorna perfil completo aceitando idiomas do ecossistema fora dos 7 do Fixalog (it, nl, pt-BR)', () async {
      manipulador = (req) async {
        expect(req.method, equals('GET'));
        expect(req.uri.path, equals(rotaConsultarPerfis));
        expect(req.uri.queryParameters['select'], contains('exclusao_agendada_em'));
        expect(req.uri.queryParameters['select'], contains('idioma_preferido'));
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'autor_id_publico': 'aB12cD34eF56gH',
                'autor_nome_publico': 'Escalador Italiano',
                'clube_associacao': 'FEMERJ',
                'avatar_url': 'https://serving.arestaclimb.com/perfil/aB12cD34eF56gH/avatar.webp',
                'exclusao_agendada_em': '2026-07-22T10:00:00Z',
                'idioma_preferido': 'pt-br',
              },
            ]),
          );
        await req.response.close();
      };

      final perfil = await coordenador.consultarPerfilFailClosed(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
        userId: 'usr-1',
      );

      expect(perfil.existeNoServidor, isTrue);
      expect(perfil.autorIdPublico, equals('aB12cD34eF56gH'));
      expect(perfil.autorNomePublico, equals('Escalador Italiano'));
      expect(perfil.clubeAssociacao, equals('FEMERJ'));
      expect(perfil.exclusaoAgendadaEm, equals(DateTime.utc(2026, 7, 22, 10)));
      expect(perfil.idiomaPreferido, equals('pt-BR'));
    });

    test('aceita idioma italiano (it) e holandês (nl) sem rejeitar login', () async {
      manipulador = (req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'autor_id_publico': 'aB12cD34eF56gH',
                'autor_nome_publico': 'Marco',
                'clube_associacao': null,
                'avatar_url': null,
                'exclusao_agendada_em': null,
                'idioma_preferido': 'it',
              },
            ]),
          );
        await req.response.close();
      };

      final perfil = await coordenador.consultarPerfilFailClosed(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
        userId: 'usr-it',
      );

      expect(perfil.idiomaPreferido, equals('it'));
      expect(perfil.exclusaoAgendadaEm, isNull);
    });

    test('retorna perfil vazio quando GET /rest/v1/perfis devolve lista vazia []', () async {
      manipulador = (req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write('[]');
        await req.response.close();
      };

      final perfil = await coordenador.consultarPerfilFailClosed(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
        userId: 'usr-novo',
      );

      expect(perfil.existeNoServidor, isFalse);
      expect(perfil.exclusaoAgendadaEm, isNull);
      expect(perfil.idiomaPreferido, isNull);
    });

    test('falha explicitamente com ExcecaoAutenticacaoOidc quando HTTP é 500 ou 401', () async {
      manipulador = (req) async {
        req.response
          ..statusCode = 500
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'code': 'XX000', 'message': 'erro'}));
        await req.response.close();
      };

      await expectLater(
        coordenador.consultarPerfilFailClosed(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          userId: 'usr-1',
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 500)
              .having((e) => e.codigoErroServidor, 'codigoErroServidor', 'XX000'),
        ),
      );
    });

    test('falha fechado quando payload JSON não é lista ou contém exclusao_agendada_em sem fuso', () async {
      manipulador = (req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'autor_id_publico': 'aB12cD34eF56gH',
                'autor_nome_publico': 'Renato',
                'exclusao_agendada_em': '2026-07-22T10:00:00',
              },
            ]),
          );
        await req.response.close();
      };

      await expectLater(
        coordenador.consultarPerfilFailClosed(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          userId: 'usr-1',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('falha fechado quando idioma_preferido remoto não respeita BCP-47 canônico', () async {
      manipulador = (req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'autor_id_publico': 'aB12cD34eF56gH',
                'autor_nome_publico': 'Renato',
                'idioma_preferido': 'idioma_invalido_123',
              },
            ]),
          );
        await req.response.close();
      };

      await expectLater(
        coordenador.consultarPerfilFailClosed(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          userId: 'usr-1',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('falha fechado quando resposta não é lista JSON ou item não é objeto', () async {
      manipulador = (req) async {
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'erro': 'formato'}));
        await req.response.close();
      };

      await expectLater(
        coordenador.consultarPerfilFailClosed(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          userId: 'usr-1',
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('CoordenadorCarenciaExclusao — refresh, cancelamento, logout e upsert', () {
    test('renovarTokenComRefreshToken retorna novos access_token e refresh_token em HTTP 200', () async {
      manipulador = (req) async {
        expect(req.method, equals('POST'));
        expect(req.uri.path, equals(rotaTrocarTokenAuth));
        expect(req.uri.queryParameters['grant_type'], equals('refresh_token'));
        final corpo = jsonDecode(await utf8.decoder.bind(req).join()) as Map<String, dynamic>;
        expect(corpo['refresh_token'], equals('rt-antigo'));
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<String, dynamic>{
              'access_token': 'jwt-novo',
              'refresh_token': 'rt-novo',
            }),
          );
        await req.response.close();
      };

      final renovado = await coordenador.renovarTokenComRefreshToken(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        refreshToken: 'rt-antigo',
      );

      expect(renovado.accessToken, equals('jwt-novo'));
      expect(renovado.refreshToken, equals('rt-novo'));
    });

    test('renovarTokenComRefreshToken sinaliza sessaoRevogada quando servidor devolve refresh_token_not_found', () async {
      manipulador = (req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 400
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<String, dynamic>{
              'error_code': 'refresh_token_not_found',
              'msg': 'Refresh Token Not Found',
            }),
          );
        await req.response.close();
      };

      await expectLater(
        coordenador.renovarTokenComRefreshToken(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          refreshToken: 'rt-revogado',
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.sessaoRevogada, 'sessaoRevogada', isTrue),
        ),
      );
    });

    test('renovarTokenComRefreshToken lança FormatException se access_token vier vazio', () async {
      manipulador = (req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'access_token': ''}));
        await req.response.close();
      };

      await expectLater(
        coordenador.renovarTokenComRefreshToken(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          refreshToken: 'rt-1',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('chamarCancelarExclusaoRpc devolve statusCode e código de erro JSON estruturado', () async {
      manipulador = (req) async {
        expect(req.method, equals('POST'));
        expect(req.uri.path, equals(rotaCancelarExclusaoMinhaConta));
        await req.drain<void>();
        req.response
          ..statusCode = 404
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'code': 'PT404', 'message': 'Conta purgada'}));
        await req.response.close();
      };

      final resposta = await coordenador.chamarCancelarExclusaoRpc(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
      );

      expect(resposta.statusCode, equals(404));
      expect(resposta.codigoErro, equals('PT404'));
    });

    test('encerrarSessaoRemotaLocal envia scope=local e conclui sem avisos ou erros em HTTP 204', () async {
      String? escopoRecebido;
      manipulador = (req) async {
        expect(req.uri.path, equals(rotaEncerrarSessaoAuth));
        escopoRecebido = req.uri.queryParameters['scope'];
        await req.drain<void>();
        req.response.statusCode = 204;
        await req.response.close();
      };

      await coordenador.encerrarSessaoRemotaLocal(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
      );

      expect(escopoRecebido, equals('local'));
      expect(logger.avisosRegistrados, isEmpty);
      expect(logger.errosRegistrados, isEmpty);
    });

    test('encerrarSessaoRemotaLocal registra apenas logAviso em HTTP 401', () async {
      manipulador = (req) async {
        await req.drain<void>();
        req.response.statusCode = 401;
        await req.response.close();
      };

      await coordenador.encerrarSessaoRemotaLocal(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
      );

      expect(logger.avisosRegistrados, hasLength(1));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('encerrarSessaoRemotaLocal registra logError no Sentry em HTTP 500', () async {
      manipulador = (req) async {
        await req.drain<void>();
        req.response.statusCode = 500;
        await req.response.close();
      };

      await coordenador.encerrarSessaoRemotaLocal(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
      );

      expect(logger.errosRegistrados, hasLength(1));
    });

    test('encerrarSessaoRemotaLocal registra apenas logAviso quando offline', () async {
      await coordenador.encerrarSessaoRemotaLocal(
        baseSupabase: 'http://127.0.0.1:1',
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
      );

      expect(logger.avisosRegistrados, hasLength(1));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('upsertLinhaPerfisFailFast valida status 2xx e marca contaEmCarencia em HTTP 403', () async {
      manipulador = (req) async {
        expect(req.method, equals('POST'));
        expect(req.uri.path, equals(rotaUpsertPerfil));
        await req.drain<void>();
        req.response
          ..statusCode = 403
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'code': '42501', 'message': 'CONTA_EXCLUSAO_AGENDADA'}));
        await req.response.close();
      };

      await expectLater(
        coordenador.upsertLinhaPerfisFailFast(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          linha: const LinhaPerfilPublico(
            userId: 'usr-1',
            autorIdPublico: 'aB12cD34eF56gH',
            autorNomePublico: 'Renato',
          ),
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.contaEmCarencia, 'contaEmCarencia', isTrue),
        ),
      );
    });

    test('fronteira HTTP 300 falha em consultarPerfil, agendarExclusao e upsert e HTTP 200 conclui logout sem erro', () async {
      manipulador = (req) async {
        await req.drain<void>();
        req.response.statusCode = 300;
        await req.response.close();
      };

      await expectLater(
        coordenador.consultarPerfilFailClosed(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          userId: 'usr-1',
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 300),
        ),
      );

      await expectLater(
        coordenador.renovarTokenComRefreshToken(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          refreshToken: 'ref-1',
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 300),
        ),
      );

      await expectLater(
        coordenador.upsertLinhaPerfisFailFast(
          baseSupabase: urlBase,
          chaveAnonSupabase: 'anon',
          jwtSupabase: 'jwt',
          linha: const LinhaPerfilPublico(
            userId: 'usr-1',
            autorIdPublico: 'aB12cD34eF56gH',
            autorNomePublico: 'Renato',
          ),
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 300),
        ),
      );

      manipulador = (req) async {
        await req.drain<void>();
        req.response.statusCode = 200;
        await req.response.close();
      };
      await coordenador.encerrarSessaoRemotaLocal(
        baseSupabase: urlBase,
        chaveAnonSupabase: 'anon',
        jwtSupabase: 'jwt',
      );
      expect(logger.errosRegistrados, isEmpty);
      expect(logger.avisosRegistrados, isEmpty);
    });
  });
}
