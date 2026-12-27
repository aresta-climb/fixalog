// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'motor_ffmpeg_fake.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('motor_ffmpeg_fake_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('MotorFfmpegFake', () {
    test('registra comandos executados, cria saída quando habilitado e respeita falhas', () async {
      final saida = '${tempDir.path}/saida.mp4';
      final fake = MotorFfmpegFake(
        criarArquivoSaida: true,
        avaliadorComando: (cmd) => !cmd.contains('FAIL'),
      );

      expect(await fake.executarComando('-i "in.mp4" -y "$saida"'), isTrue);
      expect(File(saida).existsSync(), isTrue);
      expect(fake.comandosExecutados, hasLength(1));

      expect(await fake.executarComando('-i "in.mp4" -y "FAIL.mp4"'), isFalse);

      fake.falharComandos = true;
      expect(await fake.executarComando('-version'), isFalse);
    });

    test('retorna duração simulada apenas quando arquivo existe', () async {
      final video = File('${tempDir.path}/video.mp4')..writeAsBytesSync([1, 2]);
      final fake = MotorFfmpegFake(duracaoSimuladaSegundos: 75.4);

      expect(await fake.inspecionarDuracaoSegundos(video), equals(75.4));
      expect(
        await fake.inspecionarDuracaoSegundos(
          File('${tempDir.path}/inexistente.mp4'),
        ),
        isNull,
      );
    });
  });
}
