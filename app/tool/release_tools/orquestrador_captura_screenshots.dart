// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';

import 'validador_lojas_e_release_notes.dart';

const List<int> _assinaturaPng = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
];

/// Resultado binário de um comando externo (`adb`) executado no host do runner.
class ResultadoComandoCaptura {
  final int exitCode;
  final Uint8List stdoutBytes;
  final String stderr;

  const ResultadoComandoCaptura({
    required this.exitCode,
    required this.stdoutBytes,
    required this.stderr,
  });
}

/// Função injetável para executar comandos `adb`.
typedef ExecutorComandoCaptura = Future<ResultadoComandoCaptura> Function(
  String executavel,
  List<String> argumentos,
);

/// Resumo determinístico da sessão de captura no emulador Android KVM.
class ResultadoCapturaScreenshots {
  final int totalCapturados;

  const ResultadoCapturaScreenshots({required this.totalCapturados});
}

/// Verifica assinatura PNG e dimensões IHDR positivas.
bool ehPngValido(Uint8List bytes) {
  if (bytes.length < 24) return false;
  for (var i = 0; i < _assinaturaPng.length; i++) {
    if (bytes[i] != _assinaturaPng[i]) return false;
  }
  final view = ByteData.sublistView(bytes, 16, 24);
  return view.getUint32(0, Endian.big) > 0 && view.getUint32(4, Endian.big) > 0;
}

/// Orquestra a captura dos 45 screenshots do Fixalog (9 idiomas x 5 telas) no emulador Android KVM
/// usando servidor HTTP loopback autenticado (`10.0.2.2`) e `adb exec-out screencap -p` no host.
class OrquestradorCapturaScreenshots {
  final ExecutorComandoCaptura _executor;
  final Duration timeoutSessao;

  OrquestradorCapturaScreenshots({
    ExecutorComandoCaptura? executorComando,
    this.timeoutSessao = const Duration(minutes: 10),
  }) : _executor = executorComando ?? _executarPadrao;

  static Future<ResultadoComandoCaptura> _executarPadrao(
    String executavel,
    List<String> argumentos,
  ) async {
    final res = await Process.run(
      executavel,
      argumentos,
      stdoutEncoding: null,
      stderrEncoding: utf8,
    );
    final raw = res.stdout;
    final bytes = raw is Uint8List
        ? raw
        : (raw is List<int> ? Uint8List.fromList(raw) : Uint8List(0));
    return ResultadoComandoCaptura(
      exitCode: res.exitCode,
      stdoutBytes: bytes,
      stderr: res.stderr?.toString() ?? '',
    );
  }

  static String _gerarToken() {
    final rng = Random.secure();
    return List<int>.generate(16, (_) => rng.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  Future<ResultadoComandoCaptura> _exigirSucesso(
    String executavel,
    List<String> argumentos,
  ) async {
    final res = await _executor(executavel, argumentos);
    if (res.exitCode != 0) {
      throw StateError(
        'Comando falhou (${res.exitCode}): $executavel ${argumentos.join(' ')}\n'
        'STDERR: ${res.stderr}',
      );
    }
    return res;
  }

  /// Executa a captura dos 45 PNGs brutos no emulador KVM para o pacote informado.
  Future<ResultadoCapturaScreenshots> executarAndroid({
    required File arquivoApkCaptura,
    required Directory dirMetadados,
    required Directory dirSaidaBrutos,
    required String pacote,
  }) async {
    if (!arquivoApkCaptura.existsSync()) {
      throw StateError('APK de captura não encontrado: ${arquivoApkCaptura.path}');
    }
    final validacao = validarFichasLojas(dirMetadados);
    if (!validacao.valido || validacao.roteiro == null) {
      throw StateError('Metadados inválidos:\n${validacao.erros.join('\n')}');
    }
    final roteiro = validacao.roteiro!;
    final idiomasPermitidos = <String>{
      for (final i in catalogoIdiomasOficiaisAresta) i.codigoBcp47,
    };
    final telasPermitidas = <String>{for (final t in roteiro.telas) t.id};
    final totalEsperado = idiomasPermitidos.length * telasPermitidas.length;

    dirSaidaBrutos.createSync(recursive: true);
    final token = _gerarToken();
    final capturados = <String, String>{};
    final completerFim = Completer<Map<String, dynamic>>();

    final servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final uriEmulador = Uri(scheme: 'http', host: '10.0.2.2', port: servidor.port);

    servidor.listen((HttpRequest req) async {
      final caminho = req.uri.path;
      try {
        final tokenRecebido = req.headers.value('X-Captura-Token')?.trim();
        if (tokenRecebido != token) {
          await req.drain<void>();
          req.response.statusCode = HttpStatus.unauthorized;
          req.response.write('Token inválido');
          await req.response.close();
          return;
        }

        if (req.method == 'GET' && caminho == '/__captura__/roteiro.json') {
          await req.drain<void>();
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.contentType = ContentType.json;
          req.response.write(
            jsonEncode(<String, Object>{
              'idiomas': <String>[
                for (final i in catalogoIdiomasOficiaisAresta) i.codigoBcp47,
              ],
              'telas': <String>[for (final t in roteiro.telas) t.id],
            }),
          );
          await req.response.close();
          return;
        }

        if (req.method == 'POST' && caminho == '/__captura__/tela-pronta') {
          await req.drain<void>();
          final locale = req.uri.queryParameters['locale'] ?? '';
          final tela = req.uri.queryParameters['tela'] ?? '';
          if (!idiomasPermitidos.contains(locale) || !telasPermitidas.contains(tela)) {
            req.response.statusCode = HttpStatus.badRequest;
            req.response.write('Locale ou tela inválidos: $locale / $tela');
            await req.response.close();
            return;
          }

          final captura = await _exigirSucesso('adb', const <String>[
            'exec-out',
            'screencap',
            '-p',
          ]);
          if (!ehPngValido(captura.stdoutBytes)) {
            throw StateError('PNG inválido retornado pelo screencap para $locale/$tela.');
          }
          final dirLocale = Directory('${dirSaidaBrutos.path}/$locale')
            ..createSync(recursive: true);
          final destino = File('${dirLocale.path}/$tela.png')
            ..writeAsBytesSync(captura.stdoutBytes);
          capturados['$locale/$tela'] = destino.path;

          req.response.statusCode = HttpStatus.ok;
          req.response.headers.contentType = ContentType.json;
          req.response.write(jsonEncode(<String, Object>{'capturado': true}));
          await req.response.close();
          return;
        }

        if (req.method == 'POST' && caminho == '/__captura__/concluido') {
          final corpo = await utf8.decoder.bind(req).join();
          final payload = corpo.trim().isEmpty
              ? <String, dynamic>{'sucesso': true}
              : (jsonDecode(corpo) as Map<String, dynamic>);
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.contentType = ContentType.json;
          req.response.write(jsonEncode(<String, Object>{'recebido': true}));
          await req.response.close();
          if (!completerFim.isCompleted) {
            completerFim.complete(payload);
          }
          return;
        }

        await req.drain<void>();
        req.response.statusCode = HttpStatus.notFound;
        await req.response.close();
      } catch (e) {
        req.response.statusCode = HttpStatus.internalServerError;
        req.response.write('Erro interno: $e');
        await req.response.close();
        if (!completerFim.isCompleted) {
          completerFim.completeError(e);
        }
      }
    });

    try {
      await _executor('adb', <String>['uninstall', pacote]);
      await _exigirSucesso('adb', <String>['install', '-r', '-g', arquivoApkCaptura.path]);
      await _exigirSucesso('adb', <String>[
        'shell',
        'am',
        'start',
        '-W',
        '-n',
        '$pacote/.MainActivity',
        '--es',
        'smoke_server',
        uriEmulador.toString(),
        '--es',
        'smoke_token',
        token,
      ]);

      final payload = await completerFim.future.timeout(timeoutSessao);
      if (payload['sucesso'] != true) {
        throw StateError('Captura falhou no aplicativo: ${payload['erro'] ?? payload}');
      }
      if (capturados.length != totalEsperado) {
        throw StateError(
          'Captura incompleta: esperado $totalEsperado PNGs, capturados ${capturados.length}.',
        );
      }
      return ResultadoCapturaScreenshots(totalCapturados: capturados.length);
    } finally {
      await _executor('adb', <String>['uninstall', pacote]);
      await servidor.close(force: true);
    }
  }
}

String? _lerArg(List<String> args, String flag) {
  final idx = args.indexOf(flag);
  if (idx < 0 || idx + 1 >= args.length) return null;
  return args[idx + 1];
}

/// Ponto de entrada CLI testável do orquestrador de captura de screenshots do Fixalog.
Future<int> executarCliCapturaScreenshots(
  List<String> args, {
  ExecutorComandoCaptura? executorComando,
  StringSink? saida,
  StringSink? erro,
}) async {
  final out = saida ?? stdout;
  final err = erro ?? stderr;

  final apk = _lerArg(args, '--apk-captura');
  final dirMetadados = _lerArg(args, '--dir-metadados');
  final dirSaida = _lerArg(args, '--dir-saida-brutos');
  final pacote = _lerArg(args, '--pacote') ?? 'com.arestaclimb.fixalog';

  if (apk == null || dirMetadados == null || dirSaida == null) {
    err.writeln(
      'Uso: orquestrador_captura_screenshots.dart '
      '--apk-captura <apk> --dir-metadados <dir> --dir-saida-brutos <dir> [--pacote <id>]',
    );
    return 2;
  }

  try {
    final orq = OrquestradorCapturaScreenshots(executorComando: executorComando);
    final res = await orq.executarAndroid(
      arquivoApkCaptura: File(apk),
      dirMetadados: Directory(dirMetadados),
      dirSaidaBrutos: Directory(dirSaida),
      pacote: pacote,
    );
    out.writeln('Captura concluída: ${res.totalCapturados} PNGs gravados em $dirSaida.');
    return 0;
  } catch (e) {
    err.writeln('ERRO na captura: $e');
    return 1;
  }
}

Future<void> main(List<String> args) async {
  exitCode = await executarCliCapturaScreenshots(args);
}
