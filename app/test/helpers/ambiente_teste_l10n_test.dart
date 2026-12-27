// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'ambiente_teste_l10n.dart';

void main() {
  group('ambiente_teste_l10n', () {
    test('overrideLocalePtBr configura localesSistemaProvider e idiomaAtivoProvider para pt', () {
      final container = ProviderContainer(overrides: [overrideLocalePtBr]);
      addTearDown(container.dispose);

      expect(
        container.read(localesSistemaProvider),
        equals(const <Locale>[Locale('pt', 'BR')]),
      );
      expect(container.read(idiomaAtivoProvider), equals(const Locale('pt')));
    });

    test('criarOverrideLocaleSistema configura qualquer locale arbitrário', () {
      final container = ProviderContainer(
        overrides: [criarOverrideLocaleSistema(const Locale('nl', 'NL'))],
      );
      addTearDown(container.dispose);

      expect(
        container.read(localesSistemaProvider),
        equals(const <Locale>[Locale('nl', 'NL')]),
      );
      expect(container.read(idiomaAtivoProvider), equals(const Locale('nl')));
    });

    test('criarOverrideLocalesSistema configura lista ordenada de locales do SO', () {
      final container = ProviderContainer(
        overrides: [
          criarOverrideLocalesSistema(const [
            Locale('ko', 'KR'),
            Locale('it', 'IT'),
          ]),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(localesSistemaProvider),
        equals(const <Locale>[Locale('ko', 'KR'), Locale('it', 'IT')]),
      );
      expect(container.read(idiomaAtivoProvider), equals(const Locale('it')));
    });
  });
}
