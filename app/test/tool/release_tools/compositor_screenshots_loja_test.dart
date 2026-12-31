// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'dart:typed_data';

import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/release_tools/compositor_screenshots_loja.dart';
import '../../../tool/release_tools/validador_lojas_e_release_notes.dart';

final Uint8List _pngBrutoMinimo = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dirTemp;

  setUp(() {
    dirTemp = Directory.systemTemp.createTempSync('fixalog_compositor_');
  });

  tearDown(() {
    if (dirTemp.existsSync()) {
      dirTemp.deleteSync(recursive: true);
    }
  });

  group('Compositor de Screenshots das Lojas (Fixalog — NotoSans / NotoSansArabic / NotoSansJP)', () {
    test('carrega as 3 famílias embarcadas via ui.loadFontFromList e compõe 1080x1920 e 1320x2868 em Latim, RTL e CJK', () async {
      final familias = await carregarFontesCompositor(
        dirFontesApp: Directory('assets/fonts'),
      );
      expect(
        familias,
        containsAll(<String>['NotoSans', 'NotoSansArabic', 'NotoSansJP']),
      );

      for (final bcp in const <String>['pt-BR', 'ar', 'ja']) {
        final idioma = catalogoIdiomasOficiaisAresta.firstWhere(
          (i) => i.codigoBcp47 == bcp,
        );
        final legenda = LegendaScreenshotIdioma(
          titulo: bcp == 'ar'
              ? 'فحص نقاط التثبيت دون إنترنت'
              : (bcp == 'ja' ? 'オフラインで支点点検を記録' : 'Vistoria técnica offline'),
          subtitulo: bcp == 'ar'
              ? 'تقارير EPUB 3 موقعة رقمياً.'
              : (bcp == 'ja' ? '電子署名付き EPUB 3 レポートを生成。' : 'Laudos EPUB 3 assinados digitalmente.'),
        );

        final pngPlay = await comporScreenshotLoja(
          bytesCapturaBruta: _pngBrutoMinimo,
          legenda: legenda,
          idioma: idioma,
          larguraAlvo: larguraGooglePlayOficial,
          alturaAlvo: alturaGooglePlayOficial,
        );
        final dimPlay = lerDimensoesPng(pngPlay);
        expect(dimPlay.largura, equals(1080));
        expect(dimPlay.altura, equals(1920));

        final pngIos = await comporScreenshotLoja(
          bytesCapturaBruta: _pngBrutoMinimo,
          legenda: legenda,
          idioma: idioma,
          larguraAlvo: larguraAppStore69Oficial,
          alturaAlvo: alturaAppStore69Oficial,
        );
        final dimIos = lerDimensoesPng(pngIos);
        expect(dimIos.largura, equals(1320));
        expect(dimIos.altura, equals(2868));
      }

      final codigoCompositor = File(
        'tool/release_tools/compositor_screenshots_loja.dart',
      ).readAsStringSync();
      expect(codigoCompositor.contains('letterSpacing'), isFalse);
    });

    test('comporLoteScreenshotsLojas gera 90 PNGs (9 idiomas x 5 telas x 2 lojas) e falha sem capturas brutas', () async {
      final dirMetadados = Directory('../lojas/metadados');
      final validacao = validarFichasLojas(dirMetadados);
      expect(validacao.valido, isTrue, reason: validacao.erros.join('\n'));

      final dirBrutos = Directory('${dirTemp.path}/brutos');
      final dirSaida = Directory('${dirTemp.path}/saida');

      await expectLater(
        () => comporLoteScreenshotsLojas(
          dirMetadados: dirMetadados,
          dirBrutos: dirBrutos,
          dirSaida: dirSaida,
          dirFontesApp: Directory('assets/fonts'),
          escalasReduzidasTeste: true,
        ),
        throwsA(isA<StateError>()),
      );

      for (final idioma in catalogoIdiomasOficiaisAresta) {
        final pasta = Directory('${dirBrutos.path}/${idioma.codigoBcp47}')
          ..createSync(recursive: true);
        for (final tela in validacao.roteiro!.telas) {
          File('${pasta.path}/${tela.id}.png').writeAsBytesSync(_pngBrutoMinimo);
        }
      }

      final total = await comporLoteScreenshotsLojas(
        dirMetadados: dirMetadados,
        dirBrutos: dirBrutos,
        dirSaida: dirSaida,
        dirFontesApp: Directory('assets/fonts'),
        escalasReduzidasTeste: true,
      );
      expect(total, equals(90));

      // Casos negativos: PNG curto/assinatura inválida, fonte ausente e metadados inválidos.
      expect(() => lerDimensoesPng(Uint8List(8)), throwsA(isA<FormatException>()));
      expect(() => lerDimensoesPng(Uint8List(32)), throwsA(isA<FormatException>()));
      await expectLater(
        () => carregarFontesCompositor(dirFontesApp: Directory('${dirTemp.path}/sem_fontes')),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        () => comporLoteScreenshotsLojas(
          dirMetadados: Directory('${dirTemp.path}/meta_invalida'),
          dirBrutos: dirBrutos,
          dirSaida: dirSaida,
          dirFontesApp: Directory('assets/fonts'),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
