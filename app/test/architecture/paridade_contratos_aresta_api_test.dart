// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Paridade de Contratos Canônicos aresta_api', () {
    const contratosSincronizados = <String>[
      'identidade_perfil',
      'idiomas_oficiais',
      'midia_perfil',
      'perfil',
    ];

    for (final nome in contratosSincronizados) {
      test(
        'lib/core/contratos/$nome.g.dart deve ser idêntico byte a byte ao artefato compilado em ../aresta_api',
        () {
          final arquivoLocal = File('lib/core/contratos/$nome.g.dart');
          final arquivoCanonico = File(
            '../aresta_api/openapi/generated/dart/$nome.dart',
          );

          expect(
            arquivoLocal.existsSync(),
            isTrue,
            reason: 'Artefato local lib/core/contratos/$nome.g.dart ausente.',
          );
          expect(
            arquivoCanonico.existsSync(),
            isTrue,
            reason:
                'Artefato canônico ../aresta_api/openapi/generated/dart/$nome.dart ausente.',
          );
          expect(
            arquivoLocal.readAsBytesSync(),
            equals(arquivoCanonico.readAsBytesSync()),
            reason:
                'Divergência detectada entre lib/core/contratos/$nome.g.dart e ../aresta_api/openapi/generated/dart/$nome.dart.',
          );
        },
      );
    }
  });
}
