// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pacote_assets_fake.dart';

void main() {
  group('PacoteAssetsFake', () {
    test('carrega textos, binários e texto padrão de fallback corretamente', () async {
      final fake = PacoteAssetsFake(
        textos: const {'docs/termo.md': '# Termos'},
        binarios: {
          'fonts/noto.ttf': Uint8List.fromList([65, 66, 67]),
        },
        textoPadraoFallback: 'padrao',
      );

      expect(await fake.loadString('docs/termo.md'), equals('# Termos'));
      expect(await fake.loadString('fonts/noto.ttf'), equals('ABC'));
      expect(await fake.loadString('qualquer/outro.md'), equals('padrao'));

      final bytesBin = await fake.load('fonts/noto.ttf');
      expect(bytesBin.buffer.asUint8List(), equals([65, 66, 67]));

      final bytesTexto = await fake.load('docs/termo.md');
      expect(bytesTexto.lengthInBytes, equals(8));
    });

    test('lança FlutterError quando ativo não existe ou sempreFalhar é verdadeiro', () async {
      final vazio = PacoteAssetsFake();
      await expectLater(vazio.loadString('inexistente'), throwsFlutterError);
      await expectLater(vazio.load('inexistente'), throwsFlutterError);

      final falhando = PacoteAssetsFake(
        textos: const {'a': 'b'},
        sempreFalhar: true,
      );
      await expectLater(falhando.loadString('a'), throwsFlutterError);
      await expectLater(falhando.load('a'), throwsFlutterError);
    });

    test('suporta bloqueiosTexto determinísticos para testar corridas assíncronas', () async {
      final bloqueio = Completer<String>();
      final fake = PacoteAssetsFake(
        textos: const {'rapido.md': 'ok'},
        bloqueiosTexto: {'lento.md': bloqueio.future},
      );

      var concluiu = false;
      final futuroLento = fake.loadString('lento.md').then((valor) {
        concluiu = true;
        return valor;
      });
      expect(await fake.loadString('rapido.md'), equals('ok'));
      expect(concluiu, isFalse);

      bloqueio.complete('conteudo-lento');
      expect(await futuroLento, equals('conteudo-lento'));
    });
  });
}
