// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../tool/release_tools/orquestrador_captura_screenshots.dart';

final Uint8List _pngValido1x1 = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

void main() {
  late Directory dirTemp;

  setUp(() {
    dirTemp = Directory.systemTemp.createTempSync('fixalog_orq_captura_');
  });

  tearDown(() {
    if (dirTemp.existsSync()) {
      dirTemp.deleteSync(recursive: true);
    }
  });

  group('Orquestrador de Captura KVM (Fixalog — 9 Idiomas x 5 Telas)', () {
    test('captura os 45 PNGs reais via loopback autenticado e adb exec-out screencap -p', () async {
      final dirMetadados = Directory('../lojas/metadados');
      final dirBrutos = Directory('${dirTemp.path}/brutos');
      final apk = File('${dirTemp.path}/app-release.apk')
        ..writeAsBytesSync(<int>[0x50, 0x4B, 0x03, 0x04]);

      final comandos = <String>[];
      final orquestrador = OrquestradorCapturaScreenshots(
        executorComando: (String executavel, List<String> args) async {
          comandos.add('$executavel ${args.join(' ')}');
          if (executavel == 'adb' &&
              args.length >= 3 &&
              args[0] == 'exec-out' &&
              args[1] == 'screencap' &&
              args[2] == '-p') {
            return ResultadoComandoCaptura(
              exitCode: 0,
              stdoutBytes: _pngValido1x1,
              stderr: '',
            );
          }
          if (executavel == 'adb' && args.contains('am') && args.contains('start')) {
            final uriEmulador = Uri.parse(args[args.indexOf('smoke_server') + 1]);
            final token = args[args.indexOf('smoke_token') + 1];
            final baseLocal = uriEmulador.replace(host: '127.0.0.1');

            Future<void>(() async {
              final cliente = http.Client();
              try {
                final semAuth = await cliente.get(
                  baseLocal.replace(path: '/__captura__/roteiro.json'),
                );
                expect(semAuth.statusCode, equals(401));

                final respRoteiro = await cliente.get(
                  baseLocal.replace(path: '/__captura__/roteiro.json'),
                  headers: <String, String>{'X-Captura-Token': token},
                );
                expect(respRoteiro.statusCode, equals(200));
                final roteiro = jsonDecode(respRoteiro.body) as Map<String, dynamic>;
                final idiomas = (roteiro['idiomas'] as List<dynamic>).cast<String>();
                final telas = (roteiro['telas'] as List<dynamic>).cast<String>();

                for (final locale in idiomas) {
                  for (final tela in telas) {
                    final r = await cliente.post(
                      baseLocal.replace(
                        path: '/__captura__/tela-pronta',
                        queryParameters: <String, String>{
                          'locale': locale,
                          'tela': tela,
                        },
                      ),
                      headers: <String, String>{'X-Captura-Token': token},
                    );
                    expect(r.statusCode, equals(200));
                  }
                }
                await cliente.post(
                  baseLocal.replace(path: '/__captura__/concluido'),
                  headers: <String, String>{
                    'X-Captura-Token': token,
                    'Content-Type': 'application/json',
                  },
                  body: jsonEncode(<String, Object>{'sucesso': true}),
                );
              } finally {
                cliente.close();
              }
            });
          }
          return ResultadoComandoCaptura(
            exitCode: 0,
            stdoutBytes: Uint8List(0),
            stderr: '',
          );
        },
        timeoutSessao: const Duration(seconds: 15),
      );

      final res = await orquestrador.executarAndroid(
        arquivoApkCaptura: apk,
        dirMetadados: dirMetadados,
        dirSaidaBrutos: dirBrutos,
        pacote: 'com.arestaclimb.fixalog',
      );
      expect(res.totalCapturados, equals(45));
      expect(
        comandos.where((c) => c.startsWith('adb exec-out screencap -p')).length,
        equals(45),
      );
      for (final idioma in catalogoIdiomasOficiaisAresta) {
        final dir = Directory('${dirBrutos.path}/${idioma.codigoBcp47}');
        expect(dir.listSync().whereType<File>().length, equals(5));
      }
    });

    test('falha em Fail-Fast quando faltam capturas ou CLI recebe argumentos inválidos', () async {
      final dirMetadados = Directory('../lojas/metadados');
      final dirBrutos = Directory('${dirTemp.path}/brutos_incompletos');
      final apk = File('${dirTemp.path}/app-release.apk')
        ..writeAsBytesSync(<int>[0x50, 0x4B, 0x03, 0x04]);

      final orq = OrquestradorCapturaScreenshots(
        executorComando: (String executavel, List<String> args) async {
          if (executavel == 'adb' && args.contains('am') && args.contains('start')) {
            final uriEmulador = Uri.parse(args[args.indexOf('smoke_server') + 1]);
            final token = args[args.indexOf('smoke_token') + 1];
            final baseLocal = uriEmulador.replace(host: '127.0.0.1');
            Future<void>(() async {
              final c = http.Client();
              try {
                await c.post(
                  baseLocal.replace(path: '/__captura__/concluido'),
                  headers: <String, String>{
                    'X-Captura-Token': token,
                    'Content-Type': 'application/json',
                  },
                  body: jsonEncode(<String, Object>{'sucesso': true}),
                );
              } finally {
                c.close();
              }
            });
          }
          return ResultadoComandoCaptura(
            exitCode: 0,
            stdoutBytes: Uint8List(0),
            stderr: '',
          );
        },
        timeoutSessao: const Duration(seconds: 10),
      );

      await expectLater(
        () => orq.executarAndroid(
          arquivoApkCaptura: apk,
          dirMetadados: dirMetadados,
          dirSaidaBrutos: dirBrutos,
          pacote: 'com.arestaclimb.fixalog',
        ),
        throwsA(isA<StateError>()),
      );

      expect(
        await executarCliCapturaScreenshots(const <String>[], erro: StringBuffer()),
        equals(2),
      );

      // Validação de ehPngValido e cenários de erro de APK/metadados/HTTP/comando/CLI.
      expect(ehPngValido(Uint8List(10)), isFalse);
      expect(ehPngValido(Uint8List(30)), isFalse);
      final pngZeroDim = Uint8List.fromList(_pngValido1x1);
      pngZeroDim[19] = 0;
      expect(ehPngValido(pngZeroDim), isFalse);

      await expectLater(
        () => orq.executarAndroid(
          arquivoApkCaptura: File('${dirTemp.path}/nao_existe.apk'),
          dirMetadados: dirMetadados,
          dirSaidaBrutos: dirBrutos,
          pacote: 'com.arestaclimb.fixalog',
        ),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        () => orq.executarAndroid(
          arquivoApkCaptura: apk,
          dirMetadados: Directory('${dirTemp.path}/meta_invalida'),
          dirSaidaBrutos: dirBrutos,
          pacote: 'com.arestaclimb.fixalog',
        ),
        throwsA(isA<StateError>()),
      );

      // Falha de processo externo (_exigirSucesso)
      final orqFalhaAdb = OrquestradorCapturaScreenshots(
        executorComando: (String exec, List<String> args) async =>
            ResultadoComandoCaptura(
              exitCode: args.contains('install') ? 1 : 0,
              stdoutBytes: Uint8List(0),
              stderr: 'falha install simulada',
            ),
      );
      await expectLater(
        () => orqFalhaAdb.executarAndroid(
          arquivoApkCaptura: apk,
          dirMetadados: dirMetadados,
          dirSaidaBrutos: dirBrutos,
          pacote: 'com.arestaclimb.fixalog',
        ),
        throwsA(isA<StateError>()),
      );

      // HTTP 400 (locale inválido), 404 (rota desconhecida), 500 (screencap inválido) e sucesso: false
      final orqErrosHttp = OrquestradorCapturaScreenshots(
        executorComando: (String exec, List<String> args) async {
          if (exec == 'adb' && args.contains('screencap')) {
            return ResultadoComandoCaptura(
              exitCode: 0,
              stdoutBytes: Uint8List.fromList(const <int>[1, 2, 3]),
              stderr: '',
            );
          }
          if (exec == 'adb' && args.contains('am') && args.contains('start')) {
            final uriEmulador = Uri.parse(args[args.indexOf('smoke_server') + 1]);
            final token = args[args.indexOf('smoke_token') + 1];
            final baseLocal = uriEmulador.replace(host: '127.0.0.1');
            Future<void>(() async {
              final c = http.Client();
              try {
                final r404 = await c.get(
                  baseLocal.replace(path: '/__captura__/desconhecida'),
                  headers: <String, String>{'X-Captura-Token': token},
                );
                expect(r404.statusCode, equals(404));
                final r400 = await c.post(
                  baseLocal.replace(
                    path: '/__captura__/tela-pronta',
                    queryParameters: const <String, String>{'locale': 'xx', 'tela': 'yy'},
                  ),
                  headers: <String, String>{'X-Captura-Token': token},
                );
                expect(r400.statusCode, equals(400));
                final r500 = await c.post(
                  baseLocal.replace(
                    path: '/__captura__/tela-pronta',
                    queryParameters: const <String, String>{
                      'locale': 'pt-BR',
                      'tela': 'selecao_protocolo',
                    },
                  ),
                  headers: <String, String>{'X-Captura-Token': token},
                );
                expect(r500.statusCode, equals(500));
              } finally {
                c.close();
              }
            });
          }
          return ResultadoComandoCaptura(exitCode: 0, stdoutBytes: Uint8List(0), stderr: '');
        },
        timeoutSessao: const Duration(seconds: 10),
      );
      await expectLater(
        () => orqErrosHttp.executarAndroid(
          arquivoApkCaptura: apk,
          dirMetadados: dirMetadados,
          dirSaidaBrutos: dirBrutos,
          pacote: 'com.arestaclimb.fixalog',
        ),
        throwsA(isA<StateError>()),
      );

      // CLI retornando 1 (sucesso: false) e 0 (sucesso completo)
      final rcErroCli = await executarCliCapturaScreenshots(
        <String>[
          '--apk-captura',
          apk.path,
          '--dir-metadados',
          dirMetadados.path,
          '--dir-saida-brutos',
          '${dirTemp.path}/cli_erro',
        ],
        executorComando: (String exec, List<String> args) async {
          if (exec == 'adb' && args.contains('am') && args.contains('start')) {
            final uriEmulador = Uri.parse(args[args.indexOf('smoke_server') + 1]);
            final token = args[args.indexOf('smoke_token') + 1];
            final baseLocal = uriEmulador.replace(host: '127.0.0.1');
            Future<void>(() async {
              final c = http.Client();
              try {
                await c.post(
                  baseLocal.replace(path: '/__captura__/concluido'),
                  headers: <String, String>{'X-Captura-Token': token},
                  body: jsonEncode(<String, Object>{'sucesso': false, 'erro': 'simulado'}),
                );
              } finally {
                c.close();
              }
            });
          }
          return ResultadoComandoCaptura(exitCode: 0, stdoutBytes: Uint8List(0), stderr: '');
        },
        erro: StringBuffer(),
      );
      expect(rcErroCli, equals(1));

      final rcOkCli = await executarCliCapturaScreenshots(
        <String>[
          '--apk-captura',
          apk.path,
          '--dir-metadados',
          dirMetadados.path,
          '--dir-saida-brutos',
          '${dirTemp.path}/cli_ok',
        ],
        executorComando: (String exec, List<String> args) async {
          if (exec == 'adb' && args.contains('screencap')) {
            return ResultadoComandoCaptura(exitCode: 0, stdoutBytes: _pngValido1x1, stderr: '');
          }
          if (exec == 'adb' && args.contains('am') && args.contains('start')) {
            final uriEmulador = Uri.parse(args[args.indexOf('smoke_server') + 1]);
            final token = args[args.indexOf('smoke_token') + 1];
            final baseLocal = uriEmulador.replace(host: '127.0.0.1');
            Future<void>(() async {
              final c = http.Client();
              try {
                final r = await c.get(
                  baseLocal.replace(path: '/__captura__/roteiro.json'),
                  headers: <String, String>{'X-Captura-Token': token},
                );
                final rot = jsonDecode(r.body) as Map<String, dynamic>;
                for (final l in (rot['idiomas'] as List<dynamic>).cast<String>()) {
                  for (final t in (rot['telas'] as List<dynamic>).cast<String>()) {
                    await c.post(
                      baseLocal.replace(
                        path: '/__captura__/tela-pronta',
                        queryParameters: <String, String>{'locale': l, 'tela': t},
                      ),
                      headers: <String, String>{'X-Captura-Token': token},
                    );
                  }
                }
                await c.post(
                  baseLocal.replace(path: '/__captura__/concluido'),
                  headers: <String, String>{'X-Captura-Token': token},
                  body: jsonEncode(<String, Object>{'sucesso': true}),
                );
              } finally {
                c.close();
              }
            });
          }
          return ResultadoComandoCaptura(exitCode: 0, stdoutBytes: Uint8List(0), stderr: '');
        },
        saida: StringBuffer(),
        erro: StringBuffer(),
      );
      expect(rcOkCli, equals(0));
    });

    test('orquestrador_captura_screenshots.dart compila na Dart VM pura', () async {
      final saidaDill = '${dirTemp.path}/orq_fixalog.dill';
      final res = await Process.run(
        'dart',
        <String>[
          'compile',
          'kernel',
          'tool/release_tools/orquestrador_captura_screenshots.dart',
          '-o',
          saidaDill,
        ],
        runInShell: Platform.isWindows,
      );
      expect(res.exitCode, equals(0), reason: '${res.stdout}\n${res.stderr}');
    });
  });
}
