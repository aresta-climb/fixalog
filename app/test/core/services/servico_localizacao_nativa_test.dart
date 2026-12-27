// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:fixalog/core/services/servico_localizacao_nativa.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServicoLocalizacaoNativa', () {
    test('CoordenadasLocalizacao preserva latitude e longitude imutáveis', () {
      const coords = CoordenadasLocalizacao(
        latitude: -22.9519,
        longitude: -43.2105,
      );

      expect(coords.latitude, equals(-22.9519));
      expect(coords.longitude, equals(-43.2105));
    });

    test('servicoLocalizacaoNativaProvider provê ServicoLocalizacaoGeolocator padrão', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final servico = container.read(servicoLocalizacaoNativaProvider);
      expect(servico, isA<ServicoLocalizacaoGeolocator>());
    });
  });
}
