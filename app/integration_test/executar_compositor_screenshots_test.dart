// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/release_tools/compositor_screenshots_loja.dart';

/// Runner de CI invocável exclusivamente via `flutter test` para compor os 90 PNGs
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

      if (dirBrutos.isEmpty || dirSaida.isEmpty) {
        fail(
          'Defina --dart-define=DIR_BRUTOS=<dir> e --dart-define=DIR_SAIDA=<dir>.',
        );
      }

      final total = await tester.runAsync(
        () => comporLoteScreenshotsLojas(
          dirMetadados: Directory(dirMetadados),
          dirBrutos: Directory(dirBrutos),
          dirSaida: Directory(dirSaida),
          dirFontesApp: Directory(dirFontesApp),
        ),
      );
      expect(total, equals(90));
    },
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
