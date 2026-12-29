// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';

import 'validador_lojas_e_release_notes.dart';

/// Dimensões lidas do cabeçalho IHDR de um PNG válido.
class DimensoesPng {
  final int largura;
  final int altura;

  const DimensoesPng({required this.largura, required this.altura});
}

/// Lê largura e altura diretamente do cabeçalho IHDR de [bytesPng].
DimensoesPng lerDimensoesPng(Uint8List bytesPng) {
  const assinatura = <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  if (bytesPng.length < 24) {
    throw const FormatException('Bytes insuficientes para cabeçalho PNG.');
  }
  for (var i = 0; i < assinatura.length; i++) {
    if (bytesPng[i] != assinatura[i]) {
      throw const FormatException('Assinatura PNG inválida.');
    }
  }
  final view = ByteData.sublistView(bytesPng, 16, 24);
  return DimensoesPng(
    largura: view.getUint32(0, Endian.big),
    altura: view.getUint32(4, Endian.big),
  );
}

/// Seleciona a família tipográfica conforme o idioma oficial do Fixalog.
String selecionarFamiliaFontePorIdioma(MetadadosIdiomaAresta idioma) {
  if (idioma.codigoBase == 'ar') return 'NotoSansArabic';
  if (idioma.codigoBase == 'ja') return 'NotoSansJP';
  return 'NotoSans';
}

Future<void> _carregarFonte(String caminho, String familia) async {
  final arq = File(caminho);
  if (!arq.existsSync()) {
    throw StateError('Arquivo de fonte obrigatório ausente: $caminho');
  }
  await ui.loadFontFromList(await arq.readAsBytes(), fontFamily: familia);
}

/// Carrega via `ui.loadFontFromList` as 3 famílias `.ttf` embarcadas em `app/assets/fonts/`
/// (`NotoSans`, `NotoSansArabic` e `NotoSansJP`), garantindo renderização fiel sem `Ahem`/`□□□`.
Future<List<String>> carregarFontesCompositor({
  required Directory dirFontesApp,
}) async {
  const especificacoes = <({String familia, String arquivo})>[
    (familia: 'NotoSans', arquivo: 'NotoSans-Regular.ttf'),
    (familia: 'NotoSans', arquivo: 'NotoSans-Bold.ttf'),
    (familia: 'NotoSansArabic', arquivo: 'NotoSansArabic-Regular.ttf'),
    (familia: 'NotoSansArabic', arquivo: 'NotoSansArabic-Bold.ttf'),
    (familia: 'NotoSansJP', arquivo: 'NotoSansJP-Regular.ttf'),
    (familia: 'NotoSansJP', arquivo: 'NotoSansJP-Bold.ttf'),
  ];
  for (final item in especificacoes) {
    await _carregarFonte('${dirFontesApp.path}/${item.arquivo}', item.familia);
  }
  return const <String>['NotoSans', 'NotoSansArabic', 'NotoSansJP'];
}

/// Compõe um screenshot final de loja do Fixalog em resolução oficial (`1080x1920` ou `1320x2868`)
/// com suporte nativo a RTL em árabe e zero espaçamento extra entre caracteres.
Future<Uint8List> comporScreenshotLoja({
  required Uint8List bytesCapturaBruta,
  required LegendaScreenshotIdioma legenda,
  required MetadadosIdiomaAresta idioma,
  required int larguraAlvo,
  required int alturaAlvo,
}) async {
  final codec = await ui.instantiateImageCodec(bytesCapturaBruta);
  final frame = await codec.getNextFrame();
  final imagemBruta = frame.image;

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(
    recorder,
    ui.Rect.fromLTWH(0, 0, larguraAlvo.toDouble(), alturaAlvo.toDouble()),
  );
  final w = larguraAlvo.toDouble();
  final h = alturaAlvo.toDouble();

  final fundoPaint = ui.Paint()
    ..shader = ui.Gradient.linear(
      ui.Offset.zero,
      ui.Offset(0, h),
      const <ui.Color>[
        ui.Color(0xFF121416),
        ui.Color(0xFF1B232B),
        ui.Color(0xFF0E1012),
      ],
      const <double>[0.0, 0.55, 1.0],
    );
  canvas.drawRect(ui.Rect.fromLTWH(0, 0, w, h), fundoPaint);

  canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromCenter(
        center: ui.Offset(w / 2, h * 0.045),
        width: w * 0.14,
        height: h * 0.005,
      ),
      const ui.Radius.circular(8),
    ),
    ui.Paint()..color = const ui.Color(0xFF2EA043),
  );

  final familia = selecionarFamiliaFontePorIdioma(idioma);
  final direcao = idioma.ehRtl ? ui.TextDirection.rtl : ui.TextDirection.ltr;
  final margemX = w * 0.08;
  final larguraTexto = w - (margemX * 2);

  final pTitulo = (ui.ParagraphBuilder(
    ui.ParagraphStyle(
      textAlign: ui.TextAlign.center,
      textDirection: direcao,
      maxLines: 2,
      fontFamily: familia,
      fontSize: w * 0.056,
      fontWeight: ui.FontWeight.w700,
    ),
  )
        ..pushStyle(
          ui.TextStyle(
            color: const ui.Color(0xFFF6F8FA),
            fontFamily: familia,
            fontFamilyFallback: const <String>[
              'NotoSans',
              'NotoSansArabic',
              'NotoSansJP',
            ],
            fontSize: w * 0.056,
            fontWeight: ui.FontWeight.w700,
            height: 1.2,
          ),
        )
        ..addText(legenda.titulo))
      .build()
    ..layout(ui.ParagraphConstraints(width: larguraTexto));

  final topoTitulo = h * 0.075;
  canvas.drawParagraph(pTitulo, ui.Offset(margemX, topoTitulo));

  final pSub = (ui.ParagraphBuilder(
    ui.ParagraphStyle(
      textAlign: ui.TextAlign.center,
      textDirection: direcao,
      maxLines: 3,
      fontFamily: familia,
      fontSize: w * 0.033,
      fontWeight: ui.FontWeight.w400,
    ),
  )
        ..pushStyle(
          ui.TextStyle(
            color: const ui.Color(0xFFB8C4D0),
            fontFamily: familia,
            fontFamilyFallback: const <String>[
              'NotoSans',
              'NotoSansArabic',
              'NotoSansJP',
            ],
            fontSize: w * 0.033,
            fontWeight: ui.FontWeight.w400,
            height: 1.35,
          ),
        )
        ..addText(legenda.subtitulo))
      .build()
    ..layout(ui.ParagraphConstraints(width: larguraTexto));

  final topoSub = topoTitulo + pTitulo.height + (h * 0.015);
  canvas.drawParagraph(pSub, ui.Offset(margemX, topoSub));

  final topoMoldura = topoSub + pSub.height + (h * 0.035);
  final alturaDisponivel = (h - topoMoldura - (h * 0.045)).clamp(100.0, h);
  final larguraMoldura = w * 0.80;
  final retExterno = ui.Rect.fromLTWH(
    (w - larguraMoldura) / 2,
    topoMoldura,
    larguraMoldura,
    alturaDisponivel,
  );
  final rrectExterno = ui.RRect.fromRectAndRadius(
    retExterno,
    ui.Radius.circular(w * 0.055),
  );
  canvas.drawRRect(rrectExterno, ui.Paint()..color = const ui.Color(0xFF05080B));
  canvas.drawRRect(
    rrectExterno,
    ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = w * 0.008
      ..color = const ui.Color(0xFF334150),
  );

  final retTela = retExterno.deflate(w * 0.014);
  canvas.save();
  canvas.clipRRect(
    ui.RRect.fromRectAndRadius(retTela, ui.Radius.circular(w * 0.042)),
  );
  canvas.drawImageRect(
    imagemBruta,
    ui.Rect.fromLTWH(
      0,
      0,
      imagemBruta.width.toDouble(),
      imagemBruta.height.toDouble(),
    ),
    retTela,
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );
  canvas.restore();

  final picture = recorder.endRecording();
  final imagemFinal = await picture.toImage(larguraAlvo, alturaAlvo);
  final byteData = await imagemFinal.toByteData(format: ui.ImageByteFormat.png);

  imagemBruta.dispose();
  imagemFinal.dispose();
  picture.dispose();

  if (byteData == null) {
    throw StateError('Falha ao codificar imagem composta em PNG.');
  }
  return byteData.buffer.asUint8List();
}

/// Compõe os 90 PNGs finais (9 idiomas x 5 telas x 2 lojas) do Fixalog.
Future<int> comporLoteScreenshotsLojas({
  required Directory dirMetadados,
  required Directory dirBrutos,
  required Directory dirSaida,
  required Directory dirFontesApp,
  bool escalasReduzidasTeste = false,
}) async {
  final validacao = validarFichasLojas(dirMetadados);
  if (!validacao.valido || validacao.roteiro == null) {
    throw StateError('Metadados inválidos:\n${validacao.erros.join('\n')}');
  }
  await carregarFontesCompositor(dirFontesApp: dirFontesApp);

  final roteiro = validacao.roteiro!;
  final larguraPlay = escalasReduzidasTeste ? 108 : roteiro.larguraGooglePlay;
  final alturaPlay = escalasReduzidasTeste ? 192 : roteiro.alturaGooglePlay;
  final larguraIos = escalasReduzidasTeste ? 132 : roteiro.larguraAppStore69;
  final alturaIos = escalasReduzidasTeste ? 286 : roteiro.alturaAppStore69;

  var total = 0;
  for (final idioma in catalogoIdiomasOficiaisAresta) {
    final dirPlay = Directory(
      '${dirSaida.path}/google_play/screenshots/${idioma.localeGooglePlay}',
    )..createSync(recursive: true);
    final dirIos = Directory(
      '${dirSaida.path}/app_store/screenshots/${idioma.localeAppStore}',
    )..createSync(recursive: true);

    for (var i = 0; i < roteiro.telas.length; i++) {
      final tela = roteiro.telas[i];
      final ordem = (i + 1).toString().padLeft(2, '0');
      final arqBruto = File('${dirBrutos.path}/${idioma.codigoBcp47}/${tela.id}.png');
      if (!arqBruto.existsSync()) {
        throw StateError('Captura bruta ausente: ${arqBruto.path}');
      }
      final bytesBrutos = await arqBruto.readAsBytes();
      final legenda = tela.legendasPorBcp47[idioma.codigoBcp47]!;

      final pngPlay = await comporScreenshotLoja(
        bytesCapturaBruta: bytesBrutos,
        legenda: legenda,
        idioma: idioma,
        larguraAlvo: larguraPlay,
        alturaAlvo: alturaPlay,
      );
      await File('${dirPlay.path}/${ordem}_${tela.id}.png').writeAsBytes(pngPlay);
      total++;

      final pngIos = await comporScreenshotLoja(
        bytesCapturaBruta: bytesBrutos,
        legenda: legenda,
        idioma: idioma,
        larguraAlvo: larguraIos,
        alturaAlvo: alturaIos,
      );
      await File('${dirIos.path}/${ordem}_APP_IPHONE_67_${tela.id}.png')
          .writeAsBytes(pngIos);
      total++;
    }
  }
  return total;
}
