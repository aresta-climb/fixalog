// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:fixalog/features/media/services/media_compressor_service.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Fake determinístico em memória/disco temporário de [CompressorImagemNativo]
/// para testes de compressão WebP/JPEG sem `extends Fake` nem `FlutterImageCompressPlatform`.
class CompressorImagemNativoFake implements CompressorImagemNativo {
  /// Quando `true`, retorna `null` simulando falha silenciosa do codec nativo.
  bool deveFalhar;

  /// Quando `true`, lança [Exception] simulando erro nativo inesperado.
  bool deveLancarErro;

  /// Último formato solicitado na chamada a [comprimirArquivo].
  CompressFormat? ultimoFormato;

  /// Última qualidade solicitada na chamada a [comprimirArquivo].
  int? ultimaQualidade;

  /// Última largura mínima solicitada.
  int? ultimaLarguraMinima;

  /// Última altura mínima solicitada.
  int? ultimaAlturaMinima;

  /// Quantidade total de invocações recebidas.
  int chamadas = 0;

  /// Bytes gravados no arquivo de saída em caso de sucesso.
  final List<int> bytesSaida;

  /// Cria uma instância determinística de [CompressorImagemNativoFake].
  CompressorImagemNativoFake({
    this.deveFalhar = false,
    this.deveLancarErro = false,
    this.bytesSaida = const <int>[1, 2, 3, 4],
  });

  @override
  Future<String?> comprimirArquivo({
    required String caminhoEntrada,
    required String caminhoSaida,
    required int quality,
    required int minWidth,
    required int minHeight,
    required CompressFormat format,
  }) async {
    chamadas++;
    ultimoFormato = format;
    ultimaQualidade = quality;
    ultimaLarguraMinima = minWidth;
    ultimaAlturaMinima = minHeight;

    if (deveLancarErro) {
      throw Exception('Falha simulada no compressor nativo de imagem');
    }
    if (deveFalhar) {
      return null;
    }

    final arquivo = File(caminhoSaida);
    await arquivo.parent.create(recursive: true);
    await arquivo.writeAsBytes(bytesSaida);
    return arquivo.path;
  }
}
