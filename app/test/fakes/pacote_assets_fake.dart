// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Implementação oficial e 100% tipada de [AssetBundle] sobre [CachingAssetBundle]
/// (sem `extends Fake`) para simular ativos textuais, binários ou falhas determinísticas.
class PacoteAssetsFake extends CachingAssetBundle {
  /// Mapa de ativos textuais (chave -> conteúdo UTF-8).
  final Map<String, String> textos;

  /// Mapa de ativos binários (chave -> bytes).
  final Map<String, Uint8List> binarios;

  /// Texto padrão retornado quando uma chave não está nos mapas (se não nulo).
  final String? textoPadraoFallback;

  /// Futuros determinísticos por chave textual (ex.: `Completer.future`) para testar
  /// corridas assíncronas sem esperas de relógio real.
  final Map<String, Future<String>> bloqueiosTexto;

  /// Quando `true`, toda tentativa de leitura lança [FlutterError].
  final bool sempreFalhar;

  /// Cria uma instância determinística de [PacoteAssetsFake].
  PacoteAssetsFake({
    this.textos = const <String, String>{},
    this.binarios = const <String, Uint8List>{},
    this.textoPadraoFallback,
    this.bloqueiosTexto = const <String, Future<String>>{},
    this.sempreFalhar = false,
  });

  @override
  Future<ByteData> load(String key) async {
    if (sempreFalhar) {
      throw FlutterError('Falha simulada ao carregar ativo: $key');
    }
    final bytesBinarios = binarios[key];
    if (bytesBinarios != null) {
      return ByteData.sublistView(bytesBinarios);
    }
    final conteudoTexto = textos[key] ?? textoPadraoFallback;
    if (conteudoTexto != null) {
      final bytes = Uint8List.fromList(utf8.encode(conteudoTexto));
      return ByteData.sublistView(bytes);
    }
    throw FlutterError('Ativo não encontrado no PacoteAssetsFake: $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (sempreFalhar) {
      throw FlutterError('Falha simulada ao carregar ativo textual: $key');
    }
    final futuroBloqueado = bloqueiosTexto[key];
    if (futuroBloqueado != null) {
      return futuroBloqueado;
    }
    if (textos.containsKey(key)) {
      return textos[key]!;
    }
    if (binarios.containsKey(key)) {
      return utf8.decode(binarios[key]!);
    }
    if (textoPadraoFallback != null) {
      return textoPadraoFallback!;
    }
    throw FlutterError('Ativo textual não encontrado no PacoteAssetsFake: $key');
  }
}
