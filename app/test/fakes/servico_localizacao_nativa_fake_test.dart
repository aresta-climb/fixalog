// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:fixalog/core/services/servico_localizacao_nativa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart' show LocationPermission;

import 'servico_localizacao_nativa_fake.dart';

void main() {
  group('ServicoLocalizacaoNativaFake', () {
    test('retorna estado de GPS, permissões e coordenadas determinísticas', () async {
      final fake = ServicoLocalizacaoNativaFake(
        gpsAtivado: true,
        permissaoAtual: LocationPermission.denied,
        permissaoAposSolicitacao: LocationPermission.whileInUse,
        coordenadasRetornadas: const CoordenadasLocalizacao(
          latitude: -22.5,
          longitude: -43.1,
        ),
      );

      expect(await fake.servicoHabilitado(), isTrue);
      expect(await fake.verificarPermissao(), equals(LocationPermission.denied));
      expect(
        await fake.solicitarPermissao(),
        equals(LocationPermission.whileInUse),
      );
      expect(fake.chamadasSolicitarPermissao, equals(1));
      expect(
        await fake.verificarPermissao(),
        equals(LocationPermission.whileInUse),
      );

      final pos = await fake.obterPosicaoAtual();
      expect(pos.latitude, equals(-22.5));
      expect(pos.longitude, equals(-43.1));

      fake.gpsAtivado = false;
      expect(await fake.servicoHabilitado(), isFalse);
    });
  });
}
