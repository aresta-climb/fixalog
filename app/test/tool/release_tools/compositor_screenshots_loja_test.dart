// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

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

Future<int> _lerPixelRgba(Uint8List bytesPng, int x, int y) async {
  final codec = await ui.instantiateImageCodec(bytesPng);
  final frame = await codec.getNextFrame();
  final imagem = frame.image;
  final dados = await imagem.toByteData(format: ui.ImageByteFormat.rawRgba);
  final largura = imagem.width;
  imagem.dispose();
  final offset = (y * largura + x) * 4;
  final r = dados!.getUint8(offset);
  final g = dados.getUint8(offset + 1);
  final b = dados.getUint8(offset + 2);
  final a = dados.getUint8(offset + 3);
  return (a << 24) | (r << 16) | (g << 8) | b;
}

Future<Uint8List> _gerarPngRetangularSolido(
  int largura,
  int altura,
  ui.Color cor,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(
    recorder,
    ui.Rect.fromLTWH(0, 0, largura.toDouble(), altura.toDouble()),
  );
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, largura.toDouble(), altura.toDouble()),
    ui.Paint()..color = cor,
  );
  final picture = recorder.endRecording();
  final img = await picture.toImage(largura, altura);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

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
    test('carrega as 3 famílias embarcadas via ui.loadFontFromList e compõe estilo referência (fundo branco + mockup sangrando) em Latim, RTL e CJK', () async {
      final familias = await carregarFontesCompositor(
        dirFontesApp: Directory('assets/fonts'),
      );
      expect(
        familias,
        containsAll(<String>['NotoSans', 'NotoSansArabic', 'NotoSansJP']),
      );

      final capturaVertical = await _gerarPngRetangularSolido(
        108,
        240,
        const ui.Color(0xFF14181C),
      );

      final casos = <({String bcp, String titulo})>[
        (bcp: 'pt-BR', titulo: 'Protocolos técnicos prontos'),
        (bcp: 'de', titulo: 'Detaillierte technische Protokolle offline!'),
        (bcp: 'ar', titulo: 'فحص نقاط التثبيت دون إنترنت'),
        (bcp: 'ja', titulo: '完全オフライン点検履歴'),
      ];

      for (final caso in casos) {
        final idioma = catalogoIdiomasOficiaisAresta.firstWhere(
          (i) => i.codigoBcp47 == caso.bcp,
        );
        final legenda = LegendaScreenshotIdioma(titulo: caso.titulo);

        final pngPlay = await comporScreenshotLoja(
          bytesCapturaBruta: capturaVertical,
          legenda: legenda,
          idioma: idioma,
          larguraAlvo: larguraGooglePlayOficial,
          alturaAlvo: alturaGooglePlayOficial,
        );
        final dimPlay = lerDimensoesPng(pngPlay);
        expect(dimPlay.largura, equals(1080));
        expect(dimPlay.altura, equals(1920));
        expect(await _lerPixelRgba(pngPlay, 8, 8), equals(0xFFFFFFFF));
        expect(await _lerPixelRgba(pngPlay, 540, 1915), isNot(equals(0xFFFFFFFF)));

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
        expect(await _lerPixelRgba(pngIos, 8, 8), equals(0xFFFFFFFF));
        expect(await _lerPixelRgba(pngIos, 660, 2860), isNot(equals(0xFFFFFFFF)));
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
