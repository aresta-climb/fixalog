// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:fixalog/core/services/sincronizador_idioma_perfil.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../fakes/registro_logger_fake.dart';

void main() {
  group('SincronizadorIdiomaPerfil', () {
    test('aplica debounce e envia apenas o último idioma selecionado (última escrita vence)', () async {
      final enviados = <({String codigo, bool explicito})>[];
      final sincronizador = SincronizadorIdiomaPerfil(
        atrasoDebounce: const Duration(milliseconds: 30),
        aoSincronizar: (codigo, {required bool possuiPreferenciaExplicitaLocal}) async {
          enviados.add((codigo: codigo, explicito: possuiPreferenciaExplicitaLocal));
        },
        logger: RegistroLoggerFake(),
      );
      addTearDown(sincronizador.descartar);

      sincronizador.agendarSincronizacao('es', possuiPreferenciaExplicitaLocal: true);
      sincronizador.agendarSincronizacao('fr', possuiPreferenciaExplicitaLocal: true);
      sincronizador.agendarSincronizacao('de', possuiPreferenciaExplicitaLocal: true);

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(enviados, hasLength(1));
      expect(enviados.single.codigo, equals('de'));
      expect(enviados.single.explicito, isTrue);
    });

    test('encadeia nova sincronização se outro idioma chegar enquanto o envio anterior estiver em voo', () async {
      final enviados = <String>[];
      final primeiroEmVoo = Completer<void>();
      final segundoConcluido = Completer<void>();

      final sincronizador = SincronizadorIdiomaPerfil(
        atrasoDebounce: const Duration(milliseconds: 10),
        aoSincronizar: (codigo, {required bool possuiPreferenciaExplicitaLocal}) async {
          enviados.add(codigo);
          if (codigo == 'en') {
            await primeiroEmVoo.future;
          } else if (codigo == 'ja' && !segundoConcluido.isCompleted) {
            segundoConcluido.complete();
          }
        },
        logger: RegistroLoggerFake(),
      );
      addTearDown(sincronizador.descartar);

      sincronizador.agendarSincronizacao('en', possuiPreferenciaExplicitaLocal: true);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(enviados, equals(<String>['en']));

      sincronizador.agendarSincronizacao('ar', possuiPreferenciaExplicitaLocal: true);
      sincronizador.agendarSincronizacao('ja', possuiPreferenciaExplicitaLocal: true);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      primeiroEmVoo.complete();
      await segundoConcluido.future.timeout(const Duration(seconds: 2));

      expect(enviados, equals(<String>['en', 'ja']));
    });

    test('cancela temporizador pendente ao descartar sem disparar envio', () async {
      final enviados = <String>[];
      final sincronizador = SincronizadorIdiomaPerfil(
        atrasoDebounce: const Duration(milliseconds: 40),
        aoSincronizar: (codigo, {required bool possuiPreferenciaExplicitaLocal}) async {
          enviados.add(codigo);
        },
        logger: RegistroLoggerFake(),
      );

      sincronizador.agendarSincronizacao('pt', possuiPreferenciaExplicitaLocal: true);
      sincronizador.descartar();
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(enviados, isEmpty);
    });

    test('registra erro inesperado no RegistroLogger sem propagar exceção não tratada', () async {
      final logger = RegistroLoggerFake();
      final sincronizador = SincronizadorIdiomaPerfil(
        atrasoDebounce: const Duration(milliseconds: 10),
        aoSincronizar: (codigo, {required bool possuiPreferenciaExplicitaLocal}) async {
          throw StateError('falha inesperada ao sincronizar idioma');
        },
        logger: logger,
      );
      addTearDown(sincronizador.descartar);

      sincronizador.agendarSincronizacao('es', possuiPreferenciaExplicitaLocal: true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(logger.errosRegistrados, hasLength(1));
    });
  });
}
