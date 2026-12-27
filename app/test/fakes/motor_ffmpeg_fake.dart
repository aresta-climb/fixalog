// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:fixalog/features/media/services/video_transcoder_service.dart';

/// Fake determinístico em memória de [MotorFfmpeg] para testes de transcodificação
/// de vídeo e áudio sem invocar binários nativos do FFmpegKit.
class MotorFfmpegFake implements MotorFfmpeg {
  /// Comandos FFmpeg recebidos na ordem de execução.
  final List<String> comandosExecutados = <String>[];

  /// Duração simulada retornada por [inspecionarDuracaoSegundos].
  double? duracaoSimuladaSegundos;

  /// Quando `true`, [executarComando] retorna `false` para simular erro de execução.
  bool falharComandos;

  /// Quando `true`, cria automaticamente o arquivo de saída citado no final do comando.
  bool criarArquivoSaida;

  /// Predicado opcional para decidir sucesso/falha por comando individual.
  bool Function(String comando)? avaliadorComando;

  /// Cria uma instância configurável de [MotorFfmpegFake].
  MotorFfmpegFake({
    this.duracaoSimuladaSegundos = 30.0,
    this.falharComandos = false,
    this.criarArquivoSaida = false,
    this.avaliadorComando,
  });

  @override
  Future<bool> executarComando(String comando) async {
    comandosExecutados.add(comando);
    final sucesso =
        !falharComandos && (avaliadorComando?.call(comando) ?? true);
    if (sucesso && criarArquivoSaida) {
      final match = RegExp(r'"([^"]+)"$').firstMatch(comando.trim());
      if (match != null) {
        final arquivo = File(match.group(1)!);
        await arquivo.parent.create(recursive: true);
        await arquivo.writeAsBytes(const <int>[1, 2, 3, 4]);
      }
    }
    return sucesso;
  }

  @override
  Future<double?> inspecionarDuracaoSegundos(File arquivoVideo) async {
    if (!arquivoVideo.existsSync()) {
      return null;
    }
    return duracaoSimuladaSegundos;
  }
}
