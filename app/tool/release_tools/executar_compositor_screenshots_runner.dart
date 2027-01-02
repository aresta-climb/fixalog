// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'compositor_screenshots_loja.dart';

/// Valida os parâmetros recebidos do ambiente e executa a composição do lote de 90 PNGs
/// oficiais das lojas do Fixalog via `dart:ui` (`flutter_tester` headless).
Future<int> executarCompositorScreenshots({
  required String dirMetadados,
  required String dirBrutos,
  required String dirSaida,
  required String dirFontesApp,
  bool escalasReduzidasTeste = false,
}) {
  if (dirBrutos.isEmpty || dirSaida.isEmpty) {
    throw ArgumentError(
      'Defina --dart-define=DIR_BRUTOS=<dir> e --dart-define=DIR_SAIDA=<dir>.',
    );
  }
  return comporLoteScreenshotsLojas(
    dirMetadados: Directory(dirMetadados),
    dirBrutos: Directory(dirBrutos),
    dirSaida: Directory(dirSaida),
    dirFontesApp: Directory(dirFontesApp),
    escalasReduzidasTeste: escalasReduzidasTeste,
  );
}

/// Runner de CI invocável via `flutter test tool/release_tools/executar_compositor_screenshots_runner.dart`
/// em `flutter_tester` headless (sem exigir dispositivo acoplado) para compor os 90 PNGs
/// oficiais das lojas do Fixalog usando `NotoSans`, `NotoSansArabic` e `NotoSansJP`.
void main() {
  testWidgets(
    'compõe todos os screenshots oficiais das lojas do Fixalog via dart:ui',
    (WidgetTester tester) async {
      const dirMetadados = String.fromEnvironment(
        'DIR_METADADOS',
        defaultValue: '../lojas/metadados',
      );
      const dirBrutos = String.fromEnvironment('DIR_BRUTOS');
      const dirSaida = String.fromEnvironment('DIR_SAIDA');
      const dirFontesApp = String.fromEnvironment(
        'DIR_FONTES_APP',
        defaultValue: 'assets/fonts',
      );

      final total = await tester.runAsync(
        () => executarCompositorScreenshots(
          dirMetadados: dirMetadados,
          dirBrutos: dirBrutos,
          dirSaida: dirSaida,
          dirFontesApp: dirFontesApp,
        ),
      );
      expect(total, equals(90));
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
