// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:fixalog/core/utils/formatador_data_exclusao.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt');
    await initializeDateFormatting('en');
    await initializeDateFormatting('it');
    await initializeDateFormatting('nl');
    await initializeDateFormatting('ar');
    await initializeDateFormatting('ja');
  });

  group('formatarDataHoraExclusaoLocal', () {
    test('formata data UTC no fuso local em português contendo dia, ano e hora', () {
      final dataUtc = DateTime.utc(2026, 7, 15, 14, 30);
      final local = dataUtc.toLocal();
      final formatada = formatarDataHoraExclusaoLocal(
        dataUtc,
        const Locale('pt'),
      );

      expect(formatada, contains('${local.year}'));
      expect(formatada, contains(local.minute.toString().padLeft(2, '0')));
    });

    test('formata data UTC no fuso local em inglês', () {
      final dataUtc = DateTime.utc(2026, 7, 15, 14, 30);
      final formatada = formatarDataHoraExclusaoLocal(
        dataUtc,
        const Locale('en'),
      );

      expect(formatada, contains('2026'));
      expect(formatada, contains('July'));
    });

    test('formata data UTC no fuso local em árabe e japonês sem exceções', () {
      final dataUtc = DateTime.utc(2026, 7, 15, 14, 30);
      final emArabe = formatarDataHoraExclusaoLocal(
        dataUtc,
        const Locale('ar'),
      );
      final emJapones = formatarDataHoraExclusaoLocal(
        dataUtc,
        const Locale('ja'),
      );

      expect(emArabe, isNotEmpty);
      expect(emJapones, contains('2026'));
    });

    test('formata data UTC no fuso local em italiano (it) e holandês (nl)', () {
      final dataUtc = DateTime.utc(2026, 7, 15, 14, 30);
      final emItaliano = formatarDataHoraExclusaoLocal(
        dataUtc,
        const Locale('it'),
      );
      final emHolandes = formatarDataHoraExclusaoLocal(
        dataUtc,
        const Locale('nl'),
      );

      expect(emItaliano, contains('2026'));
      expect(emItaliano.toLowerCase(), contains('lug'));
      expect(emHolandes, contains('2026'));
      expect(emHolandes.toLowerCase(), contains('jul'));
    });
  });
}
