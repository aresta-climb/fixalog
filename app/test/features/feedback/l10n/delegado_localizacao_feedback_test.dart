// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';
import 'package:fixalog/features/feedback/l10n/delegado_localizacao_feedback.dart';

void main() {
  group('DelegadoLocalizacaoFeedback', () {
    const delegado = DelegadoLocalizacaoFeedback.instancia;

    test('suporta todos os 9 idiomas oficiais e carrega strings traduzidas incluindo it e nl', () async {
      for (final codigo in idiomasOficiaisAresta) {
        final locale = Locale(codigo);
        expect(delegado.isSupported(locale), isTrue);

        final loc = await delegado.load(locale);
        expect(loc.submitButtonText.trim(), isNotEmpty);
        expect(loc.feedbackDescriptionText.trim(), isNotEmpty);
        expect(loc.navigate.trim(), isNotEmpty);
        expect(loc.draw.trim(), isNotEmpty);
      }

      final locIt = await delegado.load(const Locale('it'));
      final locNl = await delegado.load(const Locale('nl'));
      final locEn = await delegado.load(const Locale('en'));

      expect(locIt.draw, isNot(equals(locEn.draw)));
      expect(locNl.draw, isNot(equals(locEn.draw)));
      expect(locIt.navigate, isNot(equals(locEn.navigate)));
      expect(locNl.navigate, isNot(equals(locEn.navigate)));
    });

    test('faz fallback para Inglês em locales desconhecidos e não recarrega desnecessariamente', () async {
      expect(delegado.isSupported(const Locale('ko')), isTrue);
      final locFallback = await delegado.load(const Locale('ko'));
      final locEn = await delegado.load(const Locale('en'));
      expect(locFallback.draw, equals(locEn.draw));
      expect(locFallback.navigate, equals(locEn.navigate));
      expect(delegado.shouldReload(delegado), isFalse);
    });
  });
}
