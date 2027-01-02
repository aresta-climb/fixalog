// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:basic_utils/basic_utils.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:fixalog/core/services/crypto_service.dart';
import 'package:fixalog/core/services/providers.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../fakes/crypto_service_fake.dart';
import '../../fakes/registro_logger_fake.dart';
import '../../fakes/autenticacao_nuvem_service_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  late CryptoService cryptoService;
  late FlutterSecureStorage secureStorage;

  Future<CredencialOidcBruta> autenticadorTesteValido(
    ProvedorOidc provedor,
    String rawNonce,
  ) async {
    final email = provedor == ProvedorOidc.apple
        ? 'escalador@privaterelay.appleid.com'
        : 'escalador@gmail.com';
    final idToken = AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
      provedor: provedor,
      sub: 'sub_${provedor.valor}',
      email: email,
      nomeCompleto: 'Escalador Aresta',
      rawNonce: rawNonce,
    );
    return CredencialOidcBruta(
      userId: 'usr_${provedor.valor}',
      email: email,
      provedor: provedor,
      nomeCompleto: 'Escalador Aresta',
      jwtSupabase: 'jwt_supabase_${provedor.valor}',
      idTokenOidc: idToken,
    );
  }

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    secureStorage = const FlutterSecureStorage();
    cryptoService = CryptoService(secureStorage: secureStorage);
  });

  group('AutenticacaoNuvemService — OpenPubkey OIDC e App Check', () {
    test('entrarComProvedorOidc gera chave ECDSA local, injeta rawNonce no id_token OIDC e persiste sessão e X.509', () async {
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        autenticadorOidc: autenticadorTesteValido,
      );

      final sessaoGoogle = await service.entrarComProvedorOidc(
        ProvedorOidc.google,
      );
      expect(sessaoGoogle.provedor, equals(ProvedorOidc.google));
      expect(sessaoGoogle.email, equals('escalador@gmail.com'));
      expect(sessaoGoogle.fingerprintChavePublica.length, equals(64));
      expect(
        await cryptoService.obterAtestadoOidcJwt(),
        equals(sessaoGoogle.atestadoOidcJwt),
      );
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: sessaoGoogle.atestadoOidcJwt,
          rawNonceEsperado: sessaoGoogle.fingerprintChavePublica,
        ),
        isTrue,
      );

      final sessaoSalva = await service.obterSessaoAtual();
      expect(sessaoSalva, isNotNull);
      expect(sessaoSalva!.userId, equals(sessaoGoogle.userId));
      expect(sessaoSalva.provedor, equals(ProvedorOidc.google));

      final sessaoApple = await service.vincularChaveLocalAoProvedorOidc(
        ProvedorOidc.apple,
      );
      expect(sessaoApple.provedor, equals(ProvedorOidc.apple));
      expect(
        sessaoApple.fingerprintChavePublica,
        equals(sessaoGoogle.fingerprintChavePublica),
      );
    });

    test('Rejeita canal nativo ausente, nulo, com idToken vazio ou PlatformException sem cair em fallback sintético', () async {
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              AutenticacaoNuvemService.canalAutenticacaoNativa,
              null,
            );
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
      );

      // 1. Sem handler registrado (MissingPluginException)
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.apple),
        throwsA(isA<ExcecaoAutenticacaoOidc>()),
      );
      expect(await service.obterSessaoAtual(), isNull);

      // 2. Handler nativo retorna null (ex: Android sem suporte nativo a Apple)
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async => null,
          );
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.apple),
        throwsA(isA<ExcecaoAutenticacaoOidc>()),
      );
      expect(await service.obterSessaoAtual(), isNull);

      // 3. Handler nativo retorna idToken em branco
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async => <String, dynamic>{
              'idToken': '   ',
              'cancelado': false,
            },
          );
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(isA<ExcecaoAutenticacaoOidc>()),
      );

      // 4. Handler nativo lança PlatformException
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async {
              throw PlatformException(
                code: 'AUTH_ERR',
                message: 'Falha nativa no CredentialManager',
              );
            },
          );
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having(
            (e) => e.toString(),
            'toString',
            contains('Falha nativa no CredentialManager'),
          ),
        ),
      );

      // 5. PlatformException sem message usa code
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async {
              throw PlatformException(code: 'CODIGO_PURO');
            },
          );
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having(
            (e) => e.mensagem,
            'mensagem',
            contains('CODIGO_PURO'),
          ),
        ),
      );

      // 6. Handler nativo retorna ausência de conta no dispositivo (NoCredentialException)
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async => <String, dynamic>{
              'erroCodigo': 'sem_credencial_dispositivo',
              'erroMensagem': 'No credentials available',
            },
          );
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having(
                (e) => e.semCredencialDispositivo,
                'semCredencialDispositivo',
                isTrue,
              )
              .having(
                (e) => e.codigoErroNativo,
                'codigoErroNativo',
                'sem_credencial_dispositivo',
              ),
        ),
      );

      // 7. Handler nativo retorna outro código estruturado de erro nativo (sem mensagem)
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async => <String, dynamic>{
              'erroCodigo': 'ASAuthorizationErrorDomain:1004',
            },
          );
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.apple),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having(
                (e) => e.semCredencialDispositivo,
                'semCredencialDispositivo',
                isFalse,
              )
              .having(
                (e) => e.codigoErroNativo,
                'codigoErroNativo',
                'ASAuthorizationErrorDomain:1004',
              )
              .having(
                (e) => e.mensagem,
                'mensagem',
                contains('ASAuthorizationErrorDomain:1004'),
              ),
        ),
      );
    });

    test('Lança ExcecaoAutenticacaoCancelada quando usuário cancela modal nativo sem disparar requisição HTTP ao Supabase', () async {
      var requisicoesHttpRecebidas = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        requisicoesHttpRecebidas++;
        req.response.statusCode = 500;
        await req.response.close();
      });

      addTearDown(() async {
        AutenticacaoNuvemService.urlSupabaseAtiva =
            AutenticacaoNuvemService.urlSupabasePadrao;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              AutenticacaoNuvemService.canalAutenticacaoNativa,
              null,
            );
        await server.close(force: true);
      });

      AutenticacaoNuvemService.urlSupabaseAtiva =
          'http://127.0.0.1:${server.port}';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async => <String, dynamic>{'cancelado': true},
          );

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
      );

      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.apple),
        throwsA(
          isA<ExcecaoAutenticacaoCancelada>().having(
            (e) => e.toString(),
            'toString',
            contains('cancelada'),
          ),
        ),
      );
      expect(requisicoesHttpRecebidas, equals(0));
      expect(await service.obterSessaoAtual(), isNull);
    });

    test('Rejeita id_token OIDC cujo nonce não corresponde à chave pública local', () async {
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        autenticadorOidc: (provedor, rawNonce) async {
          final idTokenInvalido =
              AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
                provedor: provedor,
                sub: 'sub_1',
                email: 'a@b.com',
                nomeCompleto: 'Hacker',
                rawNonce: 'nonce_diferente_da_chave_local',
              );
          return CredencialOidcBruta(
            userId: 'u1',
            email: 'a@b.com',
            provedor: provedor,
            nomeCompleto: 'Hacker',
            jwtSupabase: 'jwt',
            idTokenOidc: idTokenInvalido,
          );
        },
      );

      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(isA<FormatException>()),
      );
    });

    test('validarNonceNoIdToken trata tokens malformados, sem nonce ou com rawNonce direto', () {
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: 'token_invalido',
          rawNonceEsperado: 'abc',
        ),
        isFalse,
      );
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: 'a.@@@.c',
          rawNonceEsperado: 'abc',
        ),
        isFalse,
      );
      final payloadLista = base64Url
          .encode(utf8.encode(jsonEncode([1, 2, 3])))
          .replaceAll('=', '');
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: 'a.$payloadLista.c',
          rawNonceEsperado: 'abc',
        ),
        isFalse,
      );
      final payloadSemNonce = base64Url
          .encode(utf8.encode(jsonEncode({'sub': '123'})))
          .replaceAll('=', '');
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: 'a.$payloadSemNonce.c',
          rawNonceEsperado: 'abc',
        ),
        isFalse,
      );
      final payloadNonceDireto = base64Url
          .encode(utf8.encode(jsonEncode({'nonce': 'meu_raw_nonce'})))
          .replaceAll('=', '');
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: 'a.$payloadNonceDireto.c',
          rawNonceEsperado: 'meu_raw_nonce',
        ),
        isTrue,
      );
    });

    test('atualizarPerfilConta sincroniza Nome e Clube e re-emite X.509 sem alterar a chave ECDSA', () async {
      String? nomeSincronizado;
      String? clubeSincronizado;

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        autenticadorOidc: autenticadorTesteValido,
        sincronizadorPerfilRemoto: (nome, clube) async {
          nomeSincronizado = nome;
          clubeSincronizado = clube;
        },
      );

      expect(
        await service.atualizarPerfilConta(
          nomeCompleto: 'Renato Sem Sessão',
          clubeAssociacao: 'FEMERJ',
        ),
        isNull,
      );
      expect(nomeSincronizado, equals('Renato Sem Sessão'));
      expect(clubeSincronizado, equals('FEMERJ'));

      final sessaoInicial = await service.entrarComProvedorOidc(
        ProvedorOidc.google,
      );
      final sessaoAtualizada = await service.atualizarPerfilConta(
        nomeCompleto: 'Renato Novo Nome',
        clubeAssociacao: 'AGUIA',
      );

      expect(sessaoAtualizada, isNotNull);
      expect(sessaoAtualizada!.nomeCompleto, equals('Renato Novo Nome'));
      expect(sessaoAtualizada.clubeAssociacao, equals('AGUIA'));
      expect(
        sessaoAtualizada.fingerprintChavePublica,
        equals(sessaoInicial.fingerprintChavePublica),
      );

      final certPem = await cryptoService.obterCertificadoX509Pem();
      final x509 = X509Utils.x509CertificateFromPem(certPem!);
      expect(
        x509.tbsCertificate?.subject['2.5.4.3'],
        equals('Renato Novo Nome'),
      );
      expect(x509.tbsCertificate?.subject['2.5.4.11'], equals('AGUIA'));
    });

    test('obterTokenAppCheck, encerrarSessao, JSON corrompido e provider Riverpod funcionam corretamente', () async {
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        autenticadorOidc: autenticadorTesteValido,
      );

      expect(await service.obterTokenAppCheck(), isNull);
      expect(
        AutenticacaoNuvemService.possuiTokenAppCheckReal(null),
        isFalse,
      );
      expect(
        AutenticacaoNuvemService.possuiTokenAppCheckReal('   '),
        isFalse,
      );
      expect(
        AutenticacaoNuvemService.possuiTokenAppCheckReal('jwt.appcheck.real'),
        isTrue,
      );

      await secureStorage.write(
        key: 'fixalog_sessao_nuvem_json',
        value: '{json_invalido',
      );
      expect(await service.obterSessaoAtual(), isNull);

      await service.entrarComProvedorOidc(ProvedorOidc.google);
      expect(await service.obterSessaoAtual(), isNotNull);
      AutenticacaoNuvemService.urlSupabaseAtiva = 'http://127.0.0.1:1';
      addTearDown(() {
        AutenticacaoNuvemService.urlSupabaseAtiva =
            AutenticacaoNuvemService.urlSupabasePadrao;
      });
      await service.encerrarSessao();
      expect(await service.obterSessaoAtual(), isNull);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        container.read(autenticacaoNuvemServiceProvider),
        isA<AutenticacaoNuvemService>(),
      );
      expect(AutenticacaoNuvemService(), isA<AutenticacaoNuvemService>());
      expect(ProvedorOidc.deString('desconhecido'), equals(ProvedorOidc.google));
      const sessaoBase = SessaoUsuarioNuvem(
        userId: 'u',
        email: 'e',
        provedor: ProvedorOidc.google,
        nomeCompleto: 'N',
        clubeAssociacao: 'C',
        jwtSupabase: 'j',
        atestadoOidcJwt: 'a',
        fingerprintChavePublica: 'f',
      );
      expect(sessaoBase.copiarCom().nomeCompleto, equals('N'));
    });

    test('canalAutenticacaoNativa lê nomeExibicao/nomeCompleto e trocarIdTokenNoSupabase lança ExcecaoAutenticacaoOidc com statusCode em erros HTTP', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async {
        AutenticacaoNuvemService.urlSupabaseAtiva =
            AutenticacaoNuvemService.urlSupabasePadrao;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              AutenticacaoNuvemService.canalAutenticacaoNativa,
              null,
            );
        await server.close(force: true);
      });

      int statusResposta = 200;
      String corpoErroCustomizado = jsonEncode({
        'code': 400,
        'error_code': 'provider_disabled',
        'msg': 'Provider is not enabled',
      });
      List<Map<String, dynamic>> perfisRetornados = [
        {
          'autor_id_publico': 'r9siJek3FiG3aZ',
          'autor_nome_publico': 'Renato Perfil Aresta',
          'clube_associacao': 'FEMERJ',
          'avatar_url':
              'https://perfil.arestaclimb.com/r9siJek3FiG3aZ/avatar.webp',
        },
      ];
      Map<String, dynamic> ultimoCorpoRecebido = {};
      Map<String, dynamic> ultimoUserUpdate = {};
      Map<String, dynamic>? ultimoPerfilUpsert;
      final historicoPerfilUpserts = <Map<String, dynamic>>[];
      int chamadasPutMidiaR2 = 0;
      int chamadasDeleteMidiaR2 = 0;
      const hashValido =
          'a1b2c3d4e5f60123456789abcdefa1b2c3d4e5f60123456789abcdef01234567';

      server.listen((HttpRequest req) async {
        final caminho = req.uri.path;
        req.response.headers.contentType = ContentType.json;

        if (caminho == '/api/v1/perfil/midia/avatar.webp' &&
            req.method == 'PUT') {
          await req.drain<void>();
          chamadasPutMidiaR2++;
          req.response.statusCode = 200;
          req.response.write(
            jsonEncode({
              'autor_id_publico': 'r9siJek3FiG3aZ',
              'avatar_url':
                  'https://perfil.arestaclimb.com/r9siJek3FiG3aZ/avatar.webp?v=$hashValido',
              'sha256': hashValido,
              'tamanho_bytes': 16,
            }),
          );
          await req.response.close();
          return;
        }

        if (caminho == '/api/v1/perfil/midia' && req.method == 'DELETE') {
          await req.drain<void>();
          chamadasDeleteMidiaR2++;
          req.response.statusCode = 200;
          req.response.write(
            jsonEncode({
              'autor_id_publico': 'r9siJek3FiG3aZ',
              'arquivos_removidos': 1,
            }),
          );
          await req.response.close();
          return;
        }

        final texto = await utf8.decoder.bind(req).join();

        if (caminho.endsWith('/rest/v1/perfis') && req.method == 'GET') {
          req.response.statusCode = 200;
          req.response.write(jsonEncode(perfisRetornados));
          await req.response.close();
          return;
        }

        if (caminho.endsWith('/auth/v1/user') && req.method == 'PUT') {
          ultimoUserUpdate = jsonDecode(texto) as Map<String, dynamic>;
          req.response.statusCode = 200;
          req.response.write(jsonEncode({'id': 'uuid_supabase_999'}));
          await req.response.close();
          return;
        }

        if (caminho.endsWith('/rest/v1/perfis') && req.method == 'POST') {
          ultimoPerfilUpsert = jsonDecode(texto) as Map<String, dynamic>;
          historicoPerfilUpserts.add(ultimoPerfilUpsert!);
          req.response.statusCode = 201;
          req.response.write('[]');
          await req.response.close();
          return;
        }

        ultimoCorpoRecebido = jsonDecode(texto) as Map<String, dynamic>;
        req.response.statusCode = statusResposta;
        if (statusResposta == 200) {
          final usarNomeMeta = ultimoCorpoRecebido['provider'] == 'google';
          req.response.write(
            jsonEncode({
              'access_token': 'jwt_supabase_real_123',
              'user': {
                'id': 'uuid_supabase_999',
                if (usarNomeMeta) 'email': 'renato.supabase@gmail.com',
                'user_metadata': usarNomeMeta
                    ? {
                        'clube_associacao': 'FEMERJ',
                      }
                    : <String, dynamic>{},
              },
            }),
          );
        } else {
          req.response.write(corpoErroCustomizado);
        }
        await req.response.close();
      });

      expect(
        AutenticacaoNuvemService.chaveAnonSupabasePadrao,
        equals('sb_publishable_-pmZpZIRey5ukpGubgzVwg_fT_qKRJN'),
      );
      AutenticacaoNuvemService.urlSupabaseAtiva =
          'http://127.0.0.1:${server.port}';

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (MethodCall call) async {
              final args = Map<String, dynamic>.from(call.arguments as Map);
              final rawNonce = args['rawNonce'] as String;
              final provedor = call.method == 'solicitarIdTokenApple'
                  ? ProvedorOidc.apple
                  : ProvedorOidc.google;
              final idToken =
                  AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
                    provedor: provedor,
                    sub: 'sub_nativo',
                    email: 'nativo@aresta.com',
                    nomeCompleto: 'Renato Nativo',
                    rawNonce: rawNonce,
                  );
              return <String, dynamic>{
                'idToken': idToken,
                if (provedor == ProvedorOidc.apple)
                  'nomeCompleto': 'Renato Apple Nativo'
                else
                  'nomeExibicao': 'Renato Android Exibicao',
                'email': 'fallback.apple@privaterelay.appleid.com',
              };
            },
          );

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
      );

      // Quando perfis está vazio, deve aproveitar nomeExibicao vindo do Android
      perfisRetornados = [];
      final sessaoGoogleAndroid = await service.entrarComProvedorOidc(
        ProvedorOidc.google,
      );
      expect(
        sessaoGoogleAndroid.nomeCompleto,
        equals('Renato Android Exibicao'),
      );

      perfisRetornados = [
        {
          'autor_id_publico': 'r9siJek3FiG3aZ',
          'autor_nome_publico': 'Renato Perfil Aresta',
          'clube_associacao': 'FEMERJ',
          'avatar_url':
              'https://perfil.arestaclimb.com/r9siJek3FiG3aZ/avatar.webp',
        },
      ];
      final sessaoGoogle = await service.entrarComProvedorOidc(
        ProvedorOidc.google,
      );
      expect(sessaoGoogle.userId, equals('uuid_supabase_999'));
      expect(sessaoGoogle.autorIdPublico, equals('r9siJek3FiG3aZ'));
      expect(sessaoGoogle.jwtSupabase, equals('jwt_supabase_real_123'));
      expect(sessaoGoogle.email, equals('renato.supabase@gmail.com'));
      expect(sessaoGoogle.nomeCompleto, equals('Renato Perfil Aresta'));
      expect(sessaoGoogle.clubeAssociacao, equals('FEMERJ'));
      expect(ultimoCorpoRecebido['provider'], equals('google'));
      expect(
        ultimoCorpoRecebido['nonce'],
        equals(sessaoGoogle.fingerprintChavePublica),
      );

      final bytesWebp = Uint8List.fromList([
        0x52, 0x49, 0x46, 0x46, 0x10, 0x00, 0x00, 0x00,
        0x57, 0x45, 0x42, 0x50, 1, 2, 3, 4,
      ]);
      final convertido = await AutenticacaoNuvemService
          .converterImagemParaAvatarWebp(bytesWebp);
      expect(convertido, equals(bytesWebp));

      final jpegConvertido = await AutenticacaoNuvemService
          .converterImagemParaAvatarWebp(
            Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
            compressorCustomizado: (_) async => bytesWebp,
          );
      expect(jpegConvertido, equals(bytesWebp));

      final sessaoComAvatar = await service.atualizarPerfilConta(
        nomeCompleto: 'Renato Unificado',
        clubeAssociacao: 'CEC',
        bytesAvatarWebp: bytesWebp,
      );
      expect(chamadasPutMidiaR2, equals(1));
      expect(
        sessaoComAvatar?.avatarUrl,
        equals(
          'https://perfil.arestaclimb.com/r9siJek3FiG3aZ/avatar.webp?v=$hashValido',
        ),
      );
      expect(
        sessaoComAvatar?.avatarUrl,
        isNot(contains('/perfil/')),
      );

      // Edição de nome/clube preservando avatar já hospedado na origem loopback ativa (0 downloads/PUTs extras)
      final urlAvatarLoopback =
          'http://127.0.0.1:${server.port}/r9siJek3FiG3aZ/avatar.webp?v=$hashValido';
      perfisRetornados = [
        {
          'autor_id_publico': 'r9siJek3FiG3aZ',
          'autor_nome_publico': 'Renato Unificado',
          'clube_associacao': 'CEC',
          'avatar_url': urlAvatarLoopback,
        },
      ];
      await service.entrarComProvedorOidc(ProvedorOidc.google);
      final sessaoPreservada = await service.atualizarPerfilConta(
        nomeCompleto: 'Renato Preservado',
        clubeAssociacao: 'CEC',
      );
      expect(chamadasPutMidiaR2, equals(1));
      expect(sessaoPreservada?.avatarUrl, equals(urlAvatarLoopback));
      expect(ultimoPerfilUpsert?['avatar_url'], equals(urlAvatarLoopback));

      // Restaura nome/clube para validações seguintes
      final sessaoRestaurada = await service.atualizarPerfilConta(
        nomeCompleto: 'Renato Unificado',
        clubeAssociacao: 'CEC',
      );
      expect(sessaoRestaurada?.avatarUrl, equals(urlAvatarLoopback));
      expect(
        (ultimoUserUpdate['data'] as Map<String, dynamic>)['autor_nome_publico'],
        equals('Renato Unificado'),
      );
      expect(
        (ultimoUserUpdate['data'] as Map<String, dynamic>)['clube_associacao'],
        equals('CEC'),
      );
      expect(ultimoPerfilUpsert?['autor_nome_publico'], equals('Renato Unificado'));
      expect(ultimoPerfilUpsert?['clube_associacao'], equals('CEC'));

      // URL legada de serving.arestaclimb.com/perfil/ não é aceita como canônica: primeiro upsert zera avatar_url antes do upload
      perfisRetornados = [
        {
          'autor_id_publico': 'r9siJek3FiG3aZ',
          'autor_nome_publico': 'Renato Perfil Aresta',
          'clube_associacao': 'FEMERJ',
          'avatar_url':
              'https://serving.arestaclimb.com/perfil/r9siJek3FiG3aZ/avatar.webp',
        },
      ];
      await service.entrarComProvedorOidc(ProvedorOidc.google);
      final qtdUpsertsAntesLegado = historicoPerfilUpserts.length;
      await service.atualizarPerfilConta(
        nomeCompleto: 'Renato Unificado',
        clubeAssociacao: 'CEC',
        bytesAvatarWebp: bytesWebp,
      );
      expect(
        historicoPerfilUpserts.length,
        equals(qtdUpsertsAntesLegado + 2),
      );
      expect(
        historicoPerfilUpserts[qtdUpsertsAntesLegado]['avatar_url'],
        isNull,
      );
      expect(chamadasPutMidiaR2, equals(2));
      expect(
        ultimoPerfilUpsert?['avatar_url'],
        equals(
          'https://perfil.arestaclimb.com/r9siJek3FiG3aZ/avatar.webp?v=$hashValido',
        ),
      );

      final sessaoSemAvatar = await service.atualizarPerfilConta(
        nomeCompleto: 'Renato Unificado',
        clubeAssociacao: 'Não sou associado',
        removerAvatar: true,
      );
      expect(chamadasDeleteMidiaR2, equals(1));
      expect(sessaoSemAvatar?.avatarUrl, isNull);
      expect(ultimoPerfilUpsert?['avatar_url'], isNull);
      expect(ultimoPerfilUpsert?['clube_associacao'], isNull);

      final sessaoApple = await service.entrarComProvedorOidc(
        ProvedorOidc.apple,
      );
      expect(sessaoApple.nomeCompleto, equals('Renato Perfil Aresta'));
      expect(
        sessaoApple.email,
        equals('fallback.apple@privaterelay.appleid.com'),
      );
      expect(ultimoCorpoRecebido['provider'], equals('apple'));

      // Erro 400 JSON estruturado do GoTrue (ex: provider_disabled)
      statusResposta = 400;
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.apple),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.codigoErroServidor,
                'codigoErroServidor',
                'provider_disabled',
              )
              .having((e) => e.toString(), 'toString', contains('uri = http')),
        ),
      );

      // Erro 502 texto puro sem JSON
      statusResposta = 502;
      corpoErroCustomizado = 'Bad Gateway';
      await expectLater(
        service.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 502)
              .having((e) => e.codigoErroServidor, 'codigoErroServidor', isNull),
        ),
      );
    });

    test('deMapa gera NanoID 14 para sessões antigas, converterImagemParaAvatarWebp usa canal nativo e sincronização importa avatar OAuth externo', () async {
      // 1. Sessão legada sem autor_id_publico recebe NanoID 14 determinístico válido
      final sessaoLegada = SessaoUsuarioNuvem.deMapa(<String, dynamic>{
        'user_id': 'usr-legado',
        'email': 'legado@arestaclimb.com',
        'provedor': 'google',
        'nome_completo': 'Tonico',
      });
      expect(sessaoLegada.autorIdPublico.length, equals(14));

      // 2. converterImagemParaAvatarWebp exercita FlutterImageCompress (e retorna bytes originais em host desktop sem codec nativo) e aceita compressorCustomizado
      final cabecalhoWebp = Uint8List.fromList(<int>[
        0x52, 0x49, 0x46, 0x46, 0x14, 0x00, 0x00, 0x00,
        0x57, 0x45, 0x42, 0x50, 0x56, 0x50, 0x38, 0x20,
        0x08, 0x00, 0x00, 0x00, 0x01, 0x02, 0x03, 0x04,
      ]);
      addTearDown(() {
        AutenticacaoNuvemService.urlMidiaPerfilOverride = null;
      });

      final pngEntrada = Uint8List.fromList(<int>[0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);
      final resultadoHost =
          await AutenticacaoNuvemService.converterImagemParaAvatarWebp(
            pngEntrada,
          );
      expect(resultadoHost, isNotEmpty);

      // 3. Primeiro login (public.perfis vazio) usa picture do provedor OAuth, baixa a foto externa e envia ao R2
      var statusFotoExterna = 200;
      var uploadsR2 = 0;
      final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => servidor.close(force: true));
      final baseUrl = 'http://localhost:${servidor.port}';

      servidor.listen((HttpRequest req) async {
        if (req.uri.path == '/auth/v1/token') {
          await req.drain<void>();
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'access_token': 'jwt-1login',
                'user': <String, dynamic>{
                  'id': 'usr-1login',
                  'email': 'novo@arestaclimb.com',
                  'user_metadata': <String, dynamic>{
                    'full_name': 'Tonico',
                    'picture': '$baseUrl/oauth-foto.png',
                  },
                },
              }),
            );
          await req.response.close();
          return;
        }
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('[]');
          await req.response.close();
          return;
        }
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          await req.drain<void>();
          req.response
            ..statusCode = 201
            ..headers.contentType = ContentType.json
            ..write('[]');
          await req.response.close();
          return;
        }
        if (req.uri.path == '/oauth-foto.png') {
          req.response.statusCode = statusFotoExterna;
          if (statusFotoExterna == 200) {
            req.response.add(<int>[0x89, 0x50, 0x4E, 0x47, 9, 8, 7]);
          }
          await req.response.close();
          return;
        }
        if (req.uri.path == '/api/v1/perfil/midia/avatar.webp' &&
            req.method == 'PUT') {
          uploadsR2++;
          await req.drain<void>();
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'autor_id_publico': 'TonicoNanoId14',
                'avatar_url':
                    'https://perfil.arestaclimb.com/TonicoNanoId14/avatar.webp?v=${'b' * 64}',
                'sha256': 'b' * 64,
                'tamanho_bytes': cabecalhoWebp.length,
              }),
            );
          await req.response.close();
          return;
        }
        await req.drain<void>();
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write('{}');
        await req.response.close();
      });

      final urlAnterior = AutenticacaoNuvemService.urlSupabaseAtiva;
      addTearDown(() {
        AutenticacaoNuvemService.urlSupabaseAtiva = urlAnterior;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              AutenticacaoNuvemService.canalAutenticacaoNativa,
              null,
            );
      });
      AutenticacaoNuvemService.urlSupabaseAtiva = baseUrl;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            AutenticacaoNuvemService.canalAutenticacaoNativa,
            (call) async {
              final args = Map<String, dynamic>.from(call.arguments as Map);
              final rawNonce = args['rawNonce'] as String;
              final idToken =
                  AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
                    provedor: ProvedorOidc.google,
                    sub: 'sub-1login',
                    email: 'novo@arestaclimb.com',
                    nomeCompleto: 'Tonico',
                    rawNonce: rawNonce,
                  );
              return <String, dynamic>{
                'idToken': idToken,
                'email': 'novo@arestaclimb.com',
              };
            },
          );

      final servicoImportacao = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
      );
      final sessao1Login = await servicoImportacao.entrarComProvedorOidc(
        ProvedorOidc.google,
      );
      expect(sessao1Login.avatarUrl, equals('$baseUrl/oauth-foto.png'));

      AutenticacaoNuvemService.urlMidiaPerfilOverride = '$baseUrl/';
      final resImportado = await servicoImportacao.atualizarPerfilConta(
        nomeCompleto: 'Tonico',
        clubeAssociacao: '',
      );
      expect(uploadsR2, equals(1));
      expect(
        resImportado?.avatarUrl,
        startsWith('https://perfil.arestaclimb.com/'),
      );

      // Quando o download externo retorna 404, drena resposta sem quebrar o salvamento do perfil
      statusFotoExterna = 404;
      AutenticacaoNuvemService.urlMidiaPerfilOverride = null;
      await servicoImportacao.entrarComProvedorOidc(ProvedorOidc.google);
      final resSemFoto = await servicoImportacao.atualizarPerfilConta(
        nomeCompleto: 'Tonico',
        clubeAssociacao: '',
      );
      expect(resSemFoto?.avatarUrl, isNull);
    });
  });

  group('AutenticacaoNuvemService — PEA-0036 carência, reconciliação, cancelamento e idioma', () {
    test('SessaoUsuarioNuvem.deMapa persiste refresh_token e exclusao_agendada_em UTC e rejeita timestamp inválido', () {
      final original = SessaoUsuarioNuvem(
        userId: 'usr-carencia',
        autorIdPublico: 'aB12cD34eF56gH',
        email: 'c@arestaclimb.com',
        provedor: ProvedorOidc.google,
        nomeCompleto: 'Renato',
        clubeAssociacao: 'FEMERJ',
        jwtSupabase: 'jwt-1',
        refreshToken: 'rt-1',
        atestadoOidcJwt: 'oidc-1',
        fingerprintChavePublica: 'fp-1',
        exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
      );
      final restaurada = SessaoUsuarioNuvem.deMapa(original.paraMapa());
      expect(restaurada.estaEmCarenciaExclusao, isTrue);
      expect(restaurada.refreshToken, equals('rt-1'));
      expect(restaurada.exclusaoAgendadaEm, equals(DateTime.utc(2026, 7, 22, 10)));

      expect(
        () => SessaoUsuarioNuvem.deMapa(<String, dynamic>{
          ...original.paraMapa(),
          'exclusao_agendada_em': '2026-07-22T10:00:00',
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => SessaoUsuarioNuvem.deMapa(<String, dynamic>{
          ...original.paraMapa(),
          'exclusao_agendada_em': 12345,
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('trocarIdTokenNoSupabase falha fechado quando GET /rest/v1/perfis retorna HTTP 500', () async {
      final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => servidor.close(force: true));
      servidor.listen((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'access_token': 'jwt-ok',
                'refresh_token': 'rt-ok',
                'user': <String, dynamic>{'id': 'usr-500', 'email': 'a@b.com'},
              }),
            );
        } else {
          req.response
            ..statusCode = 500
            ..headers.contentType = ContentType.json
            ..write(jsonEncode(<String, dynamic>{'code': 'XX000'}));
        }
        await req.response.close();
      });

      await expectLater(
        AutenticacaoNuvemService.trocarIdTokenNoSupabase(
          provedor: ProvedorOidc.google,
          idToken: 'a.b.c',
          rawNonce: 'nonce',
          urlSupabase: 'http://127.0.0.1:${servidor.port}',
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('reconciliarSessaoEPerfil coalescida renova JWT em 401 e atualiza exclusaoAgendadaEm', () async {
      final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final urlAnterior = AutenticacaoNuvemService.urlSupabaseAtiva;
      addTearDown(() async {
        AutenticacaoNuvemService.urlSupabaseAtiva = urlAnterior;
        await servidor.close(force: true);
      });
      AutenticacaoNuvemService.urlSupabaseAtiva = 'http://127.0.0.1:${servidor.port}';

      var chamadasGetPerfis = 0;
      var chamadasRefresh = 0;
      servidor.listen((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token' &&
            req.uri.queryParameters['grant_type'] == 'refresh_token') {
          chamadasRefresh++;
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'access_token': 'jwt-renovado',
                'refresh_token': 'rt-renovado',
              }),
            );
          await req.response.close();
          return;
        }
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          chamadasGetPerfis++;
          final authHeader = req.headers.value('authorization');
          if (authHeader == 'Bearer jwt-expirado') {
            req.response
              ..statusCode = 401
              ..headers.contentType = ContentType.json
              ..write(jsonEncode(<String, dynamic>{'code': 'PGRST301'}));
            await req.response.close();
            return;
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato Atualizado',
                  'clube_associacao': 'CEC',
                  'avatar_url': null,
                  'exclusao_agendada_em': '2026-07-22T10:00:00Z',
                  'idioma_preferido': 'pt',
                },
              ]),
            );
          await req.response.close();
          return;
        }
        req.response.statusCode = 204;
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: (provedor, rawNonce) async {
          final idToken = AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
            provedor: provedor,
            sub: 'sub-1',
            email: 'r@a.com',
            nomeCompleto: 'Renato',
            rawNonce: rawNonce,
          );
          return CredencialOidcBruta(
            userId: 'usr-1',
            autorIdPublico: 'aB12cD34eF56gH',
            email: 'r@a.com',
            provedor: provedor,
            nomeCompleto: 'Renato',
            jwtSupabase: 'jwt-expirado',
            refreshToken: 'rt-inicial',
            idTokenOidc: idToken,
          );
        },
      );

      await service.entrarComProvedorOidc(ProvedorOidc.google);
      final resultados = await Future.wait([
        service.reconciliarSessaoEPerfil(),
        service.reconciliarSessaoEPerfil(),
      ]);

      expect(chamadasRefresh, equals(1));
      expect(chamadasGetPerfis, equals(2));
      expect(resultados[0]?.estaEmCarenciaExclusao, isTrue);
      expect(resultados[0]?.jwtSupabase, equals('jwt-renovado'));
      expect(resultados[1]?.jwtSupabase, equals('jwt-renovado'));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('reconciliarSessaoEPerfil limpa apenas a sessão local com logAviso (sem Sentry) em revogação remota', () async {
      final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final urlAnterior = AutenticacaoNuvemService.urlSupabaseAtiva;
      addTearDown(() async {
        AutenticacaoNuvemService.urlSupabaseAtiva = urlAnterior;
        await servidor.close(force: true);
      });
      AutenticacaoNuvemService.urlSupabaseAtiva = 'http://127.0.0.1:${servidor.port}';

      servidor.listen((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 400
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'error_code': 'refresh_token_not_found',
              }),
            );
        } else {
          req.response
            ..statusCode = 401
            ..headers.contentType = ContentType.json
            ..write(jsonEncode(<String, dynamic>{'code': 'PGRST301'}));
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: (provedor, rawNonce) async {
          final idToken = AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
            provedor: provedor,
            sub: 'sub-rev',
            email: 'rev@a.com',
            nomeCompleto: 'Renato',
            rawNonce: rawNonce,
          );
          return CredencialOidcBruta(
            userId: 'usr-rev',
            autorIdPublico: 'aB12cD34eF56gH',
            email: 'rev@a.com',
            provedor: provedor,
            nomeCompleto: 'Renato',
            jwtSupabase: 'jwt-rev',
            refreshToken: 'rt-rev',
            idTokenOidc: idToken,
          );
        },
      );

      await service.entrarComProvedorOidc(ProvedorOidc.google);
      final chaveAntes = await cryptoService.getPublicKeyPem();

      final resultado = await service.reconciliarSessaoEPerfil(
        forcarRenovacaoToken: true,
      );

      expect(resultado, isNull);
      expect(service.sessaoListenable.value, isNull);
      expect(await service.obterSessaoAtual(), isNull);
      expect(await cryptoService.getPublicKeyPem(), equals(chaveAntes));
      expect(logger.avisosRegistrados, isNotEmpty);
      expect(logger.errosRegistrados, isEmpty);
    });

    Future<HttpServer> iniciarServidorSupabaseLocal(
      Future<void> Function(HttpRequest req) handler,
    ) async {
      final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final urlAnterior = AutenticacaoNuvemService.urlSupabaseAtiva;
      addTearDown(() async {
        AutenticacaoNuvemService.urlSupabaseAtiva = urlAnterior;
        await servidor.close(force: true);
      });
      AutenticacaoNuvemService.urlSupabaseAtiva =
          'http://127.0.0.1:${servidor.port}';
      servidor.listen((req) async {
        await handler(req);
      });
      return servidor;
    }

    Future<CredencialOidcBruta> Function(ProvedorOidc, String)
    criarAutenticadorCom({
      String userId = 'usr-1',
      String nomeCompleto = 'Renato',
      String jwtSupabase = 'jwt-1',
      String? refreshToken = 'rt-1',
      DateTime? exclusaoAgendadaEm,
      bool perfilExisteNoServidor = false,
      String? idiomaPreferido,
    }) {
      return (provedor, rawNonce) async {
        final idToken = AutenticacaoNuvemServiceFake.construirIdTokenOidcComNonce(
          provedor: provedor,
          sub: 'sub-$userId',
          email: '$userId@a.com',
          nomeCompleto: nomeCompleto,
          rawNonce: rawNonce,
        );
        return CredencialOidcBruta(
          userId: userId,
          autorIdPublico: 'aB12cD34eF56gH',
          email: '$userId@a.com',
          provedor: provedor,
          nomeCompleto: nomeCompleto,
          jwtSupabase: jwtSupabase,
          refreshToken: refreshToken,
          idTokenOidc: idToken,
          exclusaoAgendadaEm: exclusaoAgendadaEm,
          perfilExisteNoServidor: perfilExisteNoServidor,
          idiomaPreferido: idiomaPreferido,
        );
      };
    }

    test('reconciliarSessaoEPerfil não marca contaJaExcluida em GET [] fora de carência (onboarding)', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write('[]');
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: criarAutenticadorCom(userId: 'usr-empty'),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.reconciliarSessaoEPerfil();

      expect(service.contaJaExcluidaListenable.value, isFalse);
    });

    test('reconciliarSessaoEPerfil marca contaJaExcluida em GET [] durante carência mantendo o portão', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write('[]');
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: criarAutenticadorCom(
          userId: 'usr-empty',
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.reconciliarSessaoEPerfil();

      expect(service.contaJaExcluidaListenable.value, isTrue);
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
    });

    test('cancelarExclusaoConta renova token em 401, refaz RPC com 204 e desbloqueia a conta', () async {
      var tentativasRpc = 0;
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'access_token': 'jwt-novo',
                'refresh_token': 'rt-novo',
              }),
            );
        } else if (req.uri.path == '/rest/v1/rpc/cancelar_exclusao_minha_conta') {
          tentativasRpc++;
          if (tentativasRpc == 1) {
            req.response
              ..statusCode = 401
              ..headers.contentType = ContentType.json
              ..write(jsonEncode(<String, dynamic>{'code': 'PGRST301'}));
          } else {
            req.response.statusCode = 204;
          }
        } else {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('[]');
        }
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        provedorIdiomaLocal: () => (codigoIdioma: 'pt', explicito: true),
        autenticadorOidc: criarAutenticadorCom(
          userId: 'usr-A',
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.cancelado));
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isFalse);
      expect(service.sessaoListenable.value?.jwtSupabase, equals('jwt-novo'));
      expect(service.sessaoListenable.value?.refreshToken, equals('rt-novo'));
    });

    test('cancelarExclusaoConta persiste imediatamente refresh_token rotacionado mesmo quando retry RPC falha com 503', () async {
      var tentativasRpc = 0;
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('{"access_token":"jwt-rot","refresh_token":"rt-rot"}');
        } else if (req.uri.path == '/rest/v1/rpc/cancelar_exclusao_minha_conta') {
          tentativasRpc++;
          req.response
            ..statusCode = tentativasRpc == 1 ? 401 : 503
            ..headers.contentType = ContentType.json
            ..write('{"code":"ERR"}');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.semConexao));
      expect(service.sessaoListenable.value?.jwtSupabase, equals('jwt-rot'));
      expect(service.sessaoListenable.value?.refreshToken, equals('rt-rot'));
      expect((await service.obterSessaoAtual())?.refreshToken, equals('rt-rot'));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('cancelarExclusaoConta ativa contaJaExcluida sem Sentry quando servidor responde PT404', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 404
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'code': 'PT404'}));
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.contaJaExcluida));
      expect(service.contaJaExcluidaListenable.value, isTrue);
      expect(logger.errosRegistrados, isEmpty);
    });

    test('cancelarExclusaoConta retorna erroTecnico e registra erro no Sentry em PGRST202', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 404
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(<String, dynamic>{'code': 'PGRST202'}));
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.erroTecnico));
      expect(logger.errosRegistrados, hasLength(1));
    });

    test('cancelarExclusaoConta descarta 204 tardio da Conta A após troca para Conta B preservando carência da Conta B', () async {
      final travaRpc = Completer<void>();
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/rest/v1/rpc/cancelar_exclusao_minha_conta') {
          await travaRpc.future;
          req.response.statusCode = 204;
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      var userIdAtual = 'usr-A';
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: (provedor, rawNonce) => criarAutenticadorCom(
          userId: userIdAtual,
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        )(provedor, rawNonce),
      );

      await service.entrarComProvedorOidc(ProvedorOidc.google);
      final futuroCancelamentoA = service.cancelarExclusaoConta();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await service.encerrarSessao();
      userIdAtual = 'usr-B';
      await service.entrarComProvedorOidc(ProvedorOidc.google);
      travaRpc.complete();
      await futuroCancelamentoA;

      expect(service.sessaoListenable.value?.userId, equals('usr-B'));
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
    });

    test('sincronizarIdiomaPreferido preserva idioma remoto não suportado (ko) sem preferência explícita local', () async {
      final upsertsRecebidos = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Nome Fresco Servidor',
                  'clube_associacao': 'FEMESP',
                  'avatar_url': null,
                  'exclusao_agendada_em': null,
                  'idioma_preferido': 'ko',
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upsertsRecebidos.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final adotados = <String>[];
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        aoAdotarIdiomaRemoto: (codigo) async => adotados.add(codigo),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'en',
        possuiPreferenciaExplicitaLocal: false,
      );

      expect(upsertsRecebidos, isEmpty);
      expect(adotados, isEmpty);
    });

    test('sincronizarIdiomaPreferido adota subtag regional BCP-47 suportada (pt-BR) sem sobrescrever servidor', () async {
      final upsertsRecebidos = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato',
                  'clube_associacao': 'FEMESP',
                  'avatar_url': null,
                  'exclusao_agendada_em': null,
                  'idioma_preferido': 'pt-BR',
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upsertsRecebidos.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final adotados = <String>[];
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        aoAdotarIdiomaRemoto: (codigo) async => adotados.add(codigo),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'en',
        possuiPreferenciaExplicitaLocal: false,
      );

      expect(upsertsRecebidos, isEmpty);
      expect(adotados, equals(<String>['pt-BR']));
    });

    test('sincronizarIdiomaPreferido escreve seleção explícita preservando nome e clube frescos do servidor', () async {
      final upsertsRecebidos = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Nome Fresco Servidor',
                  'clube_associacao': 'FEMESP',
                  'avatar_url': null,
                  'exclusao_agendada_em': null,
                  'idioma_preferido': 'es',
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upsertsRecebidos.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'de',
        possuiPreferenciaExplicitaLocal: true,
      );

      expect(upsertsRecebidos, hasLength(1));
      expect(upsertsRecebidos.single['idioma_preferido'], equals('de'));
      expect(
        upsertsRecebidos.single['autor_nome_publico'],
        equals('Nome Fresco Servidor'),
      );
      expect(upsertsRecebidos.single['clube_associacao'], equals('FEMESP'));
    });

    test('sincronizarIdiomaPreferido aborta upsert e ativa portão ao detectar carência na leitura fresca', () async {
      final upsertsRecebidos = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato',
                  'clube_associacao': 'FEMESP',
                  'avatar_url': null,
                  'exclusao_agendada_em': '2026-07-22T10:00:00Z',
                  'idioma_preferido': 'es',
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upsertsRecebidos.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response.statusCode = 201;
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'ja',
        possuiPreferenciaExplicitaLocal: true,
      );

      expect(upsertsRecebidos, isEmpty);
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
    });

    test('sincronizarIdiomaPreferido persiste refresh_token rotacionado após 401 mesmo sem alterar servidor', () async {
      var getCount = 0;
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('{"access_token":"jwt-rot-lang","refresh_token":"rt-rot-lang"}');
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          getCount++;
          if (getCount == 1) {
            req.response
              ..statusCode = 401
              ..write('{"code":"PGRST301"}');
          } else {
            req.response
              ..statusCode = 200
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode(<Map<String, dynamic>>[
                  <String, dynamic>{
                    'autor_id_publico': 'aB12cD34eF56gH',
                    'autor_nome_publico': 'Renato',
                    'exclusao_agendada_em': null,
                    'idioma_preferido': 'fr',
                  },
                ]),
              );
          }
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          jwtSupabase: 'jwt-antigo',
          refreshToken: 'rt-antigo',
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'fr',
        possuiPreferenciaExplicitaLocal: true,
      );

      expect(service.sessaoListenable.value?.jwtSupabase, equals('jwt-rot-lang'));
      expect(service.sessaoListenable.value?.refreshToken, equals('rt-rot-lang'));
      expect(
        (await service.obterSessaoAtual())?.refreshToken,
        equals('rt-rot-lang'),
      );
      expect(logger.errosRegistrados, isEmpty);
    });

    test('sincronizarIdiomaPreferido limpa sessão local com logAviso (zero Sentry) quando refresh está revogado', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 400
            ..headers.contentType = ContentType.json
            ..write('{"error_code":"refresh_token_not_found"}');
        } else {
          req.response
            ..statusCode = 401
            ..headers.contentType = ContentType.json
            ..write('{"code":"PGRST301"}');
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(refreshToken: 'rt-revogado'),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'de',
        possuiPreferenciaExplicitaLocal: true,
      );

      expect(service.sessaoListenable.value, isNull);
      expect(logger.avisosRegistrados, isNotEmpty);
      expect(logger.errosRegistrados, isEmpty);
    });

    test('atualizarPerfilConta lança contaEmCarencia e dispara reconciliação em POST /rest/v1/perfis HTTP 403', () async {
      var reconciliouPor403 = false;
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          reconciliouPor403 = true;
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato',
                  'exclusao_agendada_em': '2026-07-22T10:00:00Z',
                },
              ]),
            );
        } else {
          req.response
            ..statusCode = 403
            ..headers.contentType = ContentType.json
            ..write('{"code":"42501","message":"CONTA_EXCLUSAO_AGENDADA"}');
        }
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await expectLater(
        service.atualizarPerfilConta(nomeCompleto: 'Renato', clubeAssociacao: ''),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having((e) => e.contaEmCarencia, 'contaEmCarencia', isTrue),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(reconciliouPor403, isTrue);
    });

    test('sincronizarPerfilNoSupabase falha explicitamente com Sentry quando DELETE R2 retorna 500', () async {
      final servidor = await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          req.response
            ..statusCode = 201
            ..write('[]');
        } else if (req.uri.path == '/api/v1/perfil/midia' &&
            req.method == 'DELETE') {
          req.response
            ..statusCode = 500
            ..write('erro del');
        } else {
          req.response.statusCode = 200;
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: autenticadorTesteValido,
      );
      final sessao = await service.entrarComProvedorOidc(ProvedorOidc.google);

      await expectLater(
        AutenticacaoNuvemService.sincronizarPerfilNoSupabase(
          sessao: sessao,
          nomeCompleto: 'Renato',
          clubeAssociacao: null,
          removerAvatar: true,
          urlSupabase: 'http://127.0.0.1:${servidor.port}',
          logger: logger,
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
      expect(logger.errosRegistrados, hasLength(1));
    });

    test('sincronizarPerfilNoSupabase falha explicitamente com Sentry quando PUT R2 retorna 500', () async {
      final servidor = await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          req.response
            ..statusCode = 201
            ..write('[]');
        } else if (req.uri.path == '/api/v1/perfil/midia/avatar.webp' &&
            req.method == 'PUT') {
          req.response
            ..statusCode = 500
            ..write('erro put');
        } else {
          req.response.statusCode = 200;
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: autenticadorTesteValido,
      );
      final sessao = await service.entrarComProvedorOidc(ProvedorOidc.google);
      final webpValido = Uint8List.fromList(<int>[
        0x52, 0x49, 0x46, 0x46, 0x10, 0x00, 0x00, 0x00,
        0x57, 0x45, 0x42, 0x50, 1, 2, 3, 4,
      ]);

      await expectLater(
        AutenticacaoNuvemService.sincronizarPerfilNoSupabase(
          sessao: sessao,
          nomeCompleto: 'Renato',
          clubeAssociacao: null,
          bytesAvatarWebp: webpValido,
          urlSupabase: 'http://127.0.0.1:${servidor.port}',
          logger: logger,
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
      expect(logger.errosRegistrados, hasLength(1));
    });

    test('sincronizarPerfilNoSupabase falha explicitamente com RegistroLogger padrão quando PUT /auth/v1/user retorna 500', () async {
      final servidor = await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          req.response
            ..statusCode = 201
            ..write('[]');
        } else if (req.uri.path == '/auth/v1/user' && req.method == 'PUT') {
          req.response
            ..statusCode = 500
            ..write('erro user');
        } else {
          req.response.statusCode = 200;
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      RegistroLogger.instancia = logger;
      addTearDown(RegistroLogger.resetarParaTestes);
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: autenticadorTesteValido,
      );
      final sessao = await service.entrarComProvedorOidc(ProvedorOidc.google);

      await expectLater(
        AutenticacaoNuvemService.sincronizarPerfilNoSupabase(
          sessao: sessao,
          nomeCompleto: 'Renato',
          clubeAssociacao: null,
          urlSupabase: 'http://127.0.0.1:${servidor.port}',
        ),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
      expect(logger.errosRegistrados, hasLength(1));
    });

    test('carregarSessaoInicial publica sessão persistida no sessaoListenable', () async {
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final novoServico = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
      );
      expect(novoServico.sessaoListenable.value, isNull);
      final carregada = await novoServico.carregarSessaoInicial();
      expect(carregada, isNotNull);
      expect(novoServico.sessaoListenable.value?.userId, equals(carregada!.userId));
    });

    test('reconciliarSessaoEPerfil limpa sessão local com logAviso (zero Sentry) em 401 sem refresh_token', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 401
          ..headers.contentType = ContentType.json
          ..write('{"code":"PGRST301"}');
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      expect(await service.reconciliarSessaoEPerfil(), isNull);
      expect(service.sessaoListenable.value, isNull);
      expect(logger.avisosRegistrados, isNotEmpty);
      expect(logger.errosRegistrados, isEmpty);
    });

    test('reconciliarSessaoEPerfil descarta resposta tardia após encerrarSessao pelo contador de geração', () async {
      final travaPerfis = Completer<void>();
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/logout') {
          req.response.statusCode = 204;
          await req.response.close();
          return;
        }
        await travaPerfis.future;
        req.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'autor_id_publico': 'aB12cD34eF56gH',
                'autor_nome_publico': 'Renato',
                'exclusao_agendada_em': null,
                'idioma_preferido': 'es',
              },
            ]),
          );
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final futuroReconciliacao = service.reconciliarSessaoEPerfil();
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await service.encerrarSessao();
      travaPerfis.complete();

      expect(await futuroReconciliacao, isNull);
      expect(service.sessaoListenable.value, isNull);
    });

    test('reconciliarSessaoEPerfil preserva sessão em cache com logAviso (zero Sentry) quando offline', () async {
      final urlAnterior = AutenticacaoNuvemService.urlSupabaseAtiva;
      addTearDown(() => AutenticacaoNuvemService.urlSupabaseAtiva = urlAnterior);
      AutenticacaoNuvemService.urlSupabaseAtiva = 'http://127.0.0.1:1';

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final preservada = await service.reconciliarSessaoEPerfil();

      expect(preservada, isNotNull);
      expect(logger.errosRegistrados, isEmpty);
    });

    Future<void> persistirSessaoProviderPadrao() async {
      final sessaoPersistida = SessaoUsuarioNuvem(
        userId: 'usr-prov',
        autorIdPublico: 'aB12cD34eF56gH',
        email: 'p@a.com',
        provedor: ProvedorOidc.google,
        nomeCompleto: 'Renato',
        clubeAssociacao: 'FEMERJ',
        jwtSupabase: 'jwt-prov',
        refreshToken: 'rt-prov',
        atestadoOidcJwt: 'oidc',
        fingerprintChavePublica: 'fp',
      );
      await secureStorage.write(
        key: 'fixalog_sessao_nuvem_json',
        value: jsonEncode(sessaoPersistida.paraMapa()),
      );
    }

    test('reconciliarSessaoEPerfil adota idioma remoto BCP-47 (pt-BR) localmente via autenticacaoNuvemServiceProvider sem escrever', () async {
      final upserts = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato',
                  'clube_associacao': 'FEMERJ',
                  'avatar_url': null,
                  'exclusao_agendada_em': null,
                  'idioma_preferido': 'pt-BR',
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upserts.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final container = ProviderContainer(
        overrides: [
          cryptoServiceProvider.overrideWithValue(CryptoServiceFake()),
          localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
        ],
      );
      addTearDown(container.dispose);
      await persistirSessaoProviderPadrao();

      await container.read(autenticacaoNuvemServiceProvider).reconciliarSessaoEPerfil();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(container.read(idiomaAtivoProvider), equals(const Locale('pt')));
      expect(upserts, isEmpty);
    });

    test('reconciliarSessaoEPerfil grava idioma resolvido local quando remoto é null via autenticacaoNuvemServiceProvider', () async {
      final upserts = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato',
                  'clube_associacao': 'FEMERJ',
                  'avatar_url': null,
                  'exclusao_agendada_em': null,
                  'idioma_preferido': null,
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upserts.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final container = ProviderContainer(
        overrides: [
          cryptoServiceProvider.overrideWithValue(CryptoServiceFake()),
          localesSistemaProvider.overrideWithValue(const [Locale('es', 'ES')]),
        ],
      );
      addTearDown(container.dispose);
      await persistirSessaoProviderPadrao();

      await container.read(autenticacaoNuvemServiceProvider).reconciliarSessaoEPerfil();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(upserts, hasLength(1));
      expect(upserts.single['idioma_preferido'], equals('es'));
    });

    test('reconciliarSessaoEPerfil grava preferência explícita local diferente do remoto via autenticacaoNuvemServiceProvider', () async {
      final upserts = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<Map<String, dynamic>>[
                <String, dynamic>{
                  'autor_id_publico': 'aB12cD34eF56gH',
                  'autor_nome_publico': 'Renato',
                  'clube_associacao': 'FEMERJ',
                  'avatar_url': null,
                  'exclusao_agendada_em': null,
                  'idioma_preferido': 'es',
                },
              ]),
            );
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upserts.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final container = ProviderContainer(
        overrides: [
          cryptoServiceProvider.overrideWithValue(CryptoServiceFake()),
          localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
        ],
      );
      addTearDown(container.dispose);
      await persistirSessaoProviderPadrao();
      await container.read(idiomaAtivoProvider.notifier).selecionarIdioma('fr');

      await container.read(autenticacaoNuvemServiceProvider).reconciliarSessaoEPerfil();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(upserts.last['idioma_preferido'], equals('fr'));
    });

    test('cancelarExclusaoConta mantém sessão em carência no portão (zero Sentry) em 401 sem refresh_token', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 401
          ..headers.contentType = ContentType.json
          ..write('{"code":"PGRST301"}');
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          refreshToken: null,
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.sessaoRevogada));
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
      expect(logger.avisosRegistrados, isNotEmpty);
      expect(logger.errosRegistrados, isEmpty);
    });

    test('cancelarExclusaoConta mantém sessão em carência no portão (zero Sentry) quando refresh está revogado', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 400
            ..headers.contentType = ContentType.json
            ..write('{"error_code":"refresh_token_not_found"}');
        } else {
          req.response
            ..statusCode = 401
            ..headers.contentType = ContentType.json
            ..write('{"code":"PGRST301"}');
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          refreshToken: 'rt-rev',
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.sessaoRevogada));
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
      expect(logger.avisosRegistrados, isNotEmpty);
      expect(logger.errosRegistrados, isEmpty);
    });

    test('cancelarExclusaoConta mantém sessão em carência no portão (zero Sentry) quando retry ainda responde 401', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('{"access_token":"jwt-2","refresh_token":"rt-2"}');
        } else {
          req.response
            ..statusCode = 401
            ..headers.contentType = ContentType.json
            ..write('{"code":"PGRST301"}');
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          refreshToken: 'rt-1',
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.sessaoRevogada));
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
      expect(service.sessaoListenable.value?.refreshToken, equals('rt-2'));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('cancelarExclusaoConta retorna erroTecnico com Sentry quando refresh retorna access_token vazio', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('{"access_token":""}');
        } else {
          req.response
            ..statusCode = 401
            ..headers.contentType = ContentType.json
            ..write('{"code":"PGRST301"}');
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          refreshToken: 'rt-1',
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.erroTecnico));
      expect(logger.errosRegistrados, hasLength(1));
    });

    test('cancelarExclusaoConta retorna semConexao sem Sentry em HTTP 503 transitório', () async {
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        req.response
          ..statusCode = 503
          ..headers.contentType = ContentType.json
          ..write('{"code":"OVERLOADED"}');
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.semConexao));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('cancelarExclusaoConta retorna semConexao sem Sentry quando offline (SocketException)', () async {
      final urlAnterior = AutenticacaoNuvemService.urlSupabaseAtiva;
      addTearDown(() => AutenticacaoNuvemService.urlSupabaseAtiva = urlAnterior);
      AutenticacaoNuvemService.urlSupabaseAtiva = 'http://127.0.0.1:1';

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      final resultado = await service.cancelarExclusaoConta();

      expect(resultado, equals(ResultadoCancelamentoExclusao.semConexao));
      expect(logger.errosRegistrados, isEmpty);
    });

    test('sincronizarIdiomaPreferido renova token em 401 e reconcilia em HTTP 403 de carência', () async {
      var getCount = 0;
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/auth/v1/token') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write('{"access_token":"jwt-renovado","refresh_token":"rt-renovado"}');
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'GET') {
          getCount++;
          if (getCount == 1) {
            req.response
              ..statusCode = 401
              ..write('{"code":"PGRST301"}');
          } else {
            req.response
              ..statusCode = 200
              ..headers.contentType = ContentType.json
              ..write(
                jsonEncode(<Map<String, dynamic>>[
                  <String, dynamic>{
                    'autor_id_publico': 'aB12cD34eF56gH',
                    'autor_nome_publico': 'Renato',
                    'clube_associacao': null,
                    'avatar_url': null,
                    'exclusao_agendada_em': getCount >= 3 ? '2026-07-22T10:00:00Z' : null,
                    'idioma_preferido': 'en',
                  },
                ]),
              );
          }
        } else if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          req.response
            ..statusCode = 403
            ..headers.contentType = ContentType.json
            ..write('{"code":"42501","message":"CONTA_EXCLUSAO_AGENDADA"}');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      final logger = RegistroLoggerFake();
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: logger,
        autenticadorOidc: criarAutenticadorCom(
          userId: 'usr-lang',
          jwtSupabase: 'jwt-expirado',
          refreshToken: 'rt-valido',
        ),
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.sincronizarIdiomaPreferido(
        'fr',
        possuiPreferenciaExplicitaLocal: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(getCount, greaterThanOrEqualTo(3));
      expect(service.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
      expect(logger.errosRegistrados, hasLength(1));
    });

    test('atualizarPerfilConta envia idioma_preferido apenas na criação inicial e omite em edições posteriores', () async {
      final upserts = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upserts.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response
            ..statusCode = 200
            ..write('{}');
        }
        await req.response.close();
      });

      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        provedorIdiomaLocal: () => (codigoIdioma: 'pt', explicito: true),
        autenticadorOidc: autenticadorTesteValido,
      );
      await service.entrarComProvedorOidc(ProvedorOidc.google);

      await service.atualizarPerfilConta(
        nomeCompleto: 'Primeiro Nome',
        clubeAssociacao: '',
      );
      await service.atualizarPerfilConta(
        nomeCompleto: 'Nome Editado',
        clubeAssociacao: '',
      );

      expect(upserts, hasLength(2));
      expect(upserts[0]['idioma_preferido'], equals('pt'));
      expect(upserts[1].containsKey('idioma_preferido'), isFalse);
    });

    test('atualizarPerfilConta preserva idioma_preferido remoto (it) após cold boot offline persistindo perfilExisteNoServidor', () async {
      final upserts = <Map<String, dynamic>>[];
      await iniciarServidorSupabaseLocal((req) async {
        final texto = await utf8.decoder.bind(req).join();
        if (req.uri.path == '/rest/v1/perfis' && req.method == 'POST') {
          upserts.add(jsonDecode(texto) as Map<String, dynamic>);
          req.response
            ..statusCode = 201
            ..write('[]');
        } else {
          req.response
            ..statusCode = 200
            ..write('{}');
        }
        await req.response.close();
      });

      // Sessão persistida de conta já existente no servidor (inclusive formato legado sem chave explícita)
      final servicoLogin = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: criarAutenticadorCom(
          perfilExisteNoServidor: true,
          idiomaPreferido: 'it',
        ),
      );
      await servicoLogin.entrarComProvedorOidc(ProvedorOidc.google);

      // Cold boot em nova instância sem reconciliação prévia (offline no boot)
      final servicoAposColdBoot = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        provedorIdiomaLocal: () => (codigoIdioma: 'en', explicito: false),
      );
      final carregada = await servicoAposColdBoot.carregarSessaoInicial();
      expect(carregada?.perfilExisteNoServidor, isTrue);

      await servicoAposColdBoot.atualizarPerfilConta(
        nomeCompleto: 'Renato Editado',
        clubeAssociacao: 'FEMERJ',
      );

      expect(upserts, hasLength(1));
      expect(upserts.single.containsKey('idioma_preferido'), isFalse);
    });

    test('SessaoUsuarioNuvem.deMapa infere perfilExisteNoServidor de sessões legadas sem a chave usando nomeCompleto', () {
      final mapaLegadoComPerfil = <String, dynamic>{
        'user_id': 'usr-legado',
        'autor_id_publico': 'aB12cD34eF56gH',
        'email': 'l@a.com',
        'provedor': 'google',
        'nome_completo': 'Renato',
        'clube_associacao': '',
        'jwt_supabase': 'jwt',
        'atestado_oidc_jwt': 'oidc',
        'fingerprint_chave_publica': 'fp',
      };
      final mapaLegadoSemPerfil = <String, dynamic>{
        ...mapaLegadoComPerfil,
        'nome_completo': '   ',
      };

      expect(
        SessaoUsuarioNuvem.deMapa(mapaLegadoComPerfil).perfilExisteNoServidor,
        isTrue,
      );
      expect(
        SessaoUsuarioNuvem.deMapa(mapaLegadoSemPerfil).perfilExisteNoServidor,
        isFalse,
      );
    });

    test('cancelarExclusaoConta descarta PT404 tardio da Conta A após troca para Conta B preservando contaJaExcluida false', () async {
      final trava = Completer<void>();
      await iniciarServidorSupabaseLocal((req) async {
        await req.drain<void>();
        if (req.uri.path == '/rest/v1/rpc/cancelar_exclusao_minha_conta') {
          await trava.future;
          req.response
            ..statusCode = 404
            ..headers.contentType = ContentType.json
            ..write('{"code":"PT404"}');
        } else {
          req.response.statusCode = 204;
        }
        await req.response.close();
      });

      var userIdAtual = 'usr-A';
      final service = AutenticacaoNuvemService(
        cryptoService: cryptoService,
        secureStorage: secureStorage,
        logger: RegistroLoggerFake(),
        autenticadorOidc: (provedor, rawNonce) => criarAutenticadorCom(
          userId: userIdAtual,
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        )(provedor, rawNonce),
      );

      await service.entrarComProvedorOidc(ProvedorOidc.google);
      final futuroPt404A = service.cancelarExclusaoConta();
      await Future<void>.delayed(const Duration(milliseconds: 15));
      await service.encerrarSessao();
      userIdAtual = 'usr-B';
      await service.entrarComProvedorOidc(ProvedorOidc.google);
      trava.complete();
      await futuroPt404A;

      expect(service.sessaoListenable.value?.userId, equals('usr-B'));
      expect(service.contaJaExcluidaListenable.value, isFalse);
    });
  });
}
