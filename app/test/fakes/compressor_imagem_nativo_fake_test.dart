// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_test/flutter_test.dart';

import 'compressor_imagem_nativo_fake.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('compressor_img_fake_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('CompressorImagemNativoFake', () {
    test('grava bytes determinísticos e registra parâmetros da compressão', () async {
      final fake = CompressorImagemNativoFake();
      final destino = '${tempDir.path}/out.webp';

      final caminho = await fake.comprimirArquivo(
        caminhoEntrada: '${tempDir.path}/in.jpg',
        caminhoSaida: destino,
        quality: 85,
        minWidth: 2048,
        minHeight: 2048,
        format: CompressFormat.webp,
      );

      expect(caminho, equals(destino));
      expect(File(destino).existsSync(), isTrue);
      expect(fake.chamadas, equals(1));
      expect(fake.ultimoFormato, equals(CompressFormat.webp));
      expect(fake.ultimaQualidade, equals(85));
      expect(fake.ultimaLarguraMinima, equals(2048));
      expect(fake.ultimaAlturaMinima, equals(2048));
    });

    test('simula falha silenciosa (null) e exceção nativa', () async {
      final fake = CompressorImagemNativoFake(deveFalhar: true);
      final resNulo = await fake.comprimirArquivo(
        caminhoEntrada: 'a.jpg',
        caminhoSaida: '${tempDir.path}/b.webp',
        quality: 80,
        minWidth: 1440,
        minHeight: 1440,
        format: CompressFormat.jpeg,
      );
      expect(resNulo, isNull);

      fake.deveLancarErro = true;
      await expectLater(
        fake.comprimirArquivo(
          caminhoEntrada: 'a.jpg',
          caminhoSaida: '${tempDir.path}/c.webp',
          quality: 80,
          minWidth: 1440,
          minHeight: 1440,
          format: CompressFormat.jpeg,
        ),
        throwsException,
      );
    });
  });
}
