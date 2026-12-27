// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import 'plugin_notificacoes_locais_fake.dart';

void main() {
  group('PluginNotificacoesLocaisFake', () {
    test(
      'inicializa, dispara callback de toque e delega operações Android e iOS por padrão',
      () async {
        final fake = PluginNotificacoesLocaisFake();
        const settings = InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        );

        String? payloadRecebido;
        String? actionIdRecebido;
        final resultado = await fake.inicializar(
          settings: settings,
          onDidReceiveNotificationResponse: (resp) {
            payloadRecebido = resp.payload;
            actionIdRecebido = resp.actionId;
          },
        );

        expect(resultado, isTrue);
        expect(fake.configuracoesInicializadas, same(settings));
        fake.simularToqueNotificacao(id: 42, payload: 'sessao_123');
        expect(payloadRecebido, 'sessao_123');
        expect(actionIdRecebido, isNull);

        fake.simularToqueNotificacao(
          id: 42,
          payload: 'sessao_123',
          actionId: 'cancelar_upload',
        );
        expect(actionIdRecebido, 'cancelar_upload');
      },
    );

    test(
      'permite desabilitar implementações de plataforma e injetar instâncias customizadas',
      () async {
        final fakeSemPlataformas = PluginNotificacoesLocaisFake(
          habilitarAndroidPorPadrao: false,
          habilitarIOSPorPadrao: false,
        );
        expect(fakeSemPlataformas.androidFake, isNull);
        expect(fakeSemPlataformas.iosFake, isNull);
        expect(
          await fakeSemPlataformas.iniciarServicoPrimeiroPlanoAndroid(id: 1),
          isFalse,
        );
        expect(await fakeSemPlataformas.solicitarPermissaoAndroid(), isNull);
        expect(await fakeSemPlataformas.solicitarPermissaoIOS(), isNull);

        final androidCustom = ImplementacaoAndroidNotificacoesFake();
        final iosCustom = ImplementacaoIOSNotificacoesFake();
        final fakeCustom = PluginNotificacoesLocaisFake(
          android: androidCustom,
          ios: iosCustom,
        );
        expect(fakeCustom.androidFake, same(androidCustom));
        expect(fakeCustom.iosFake, same(iosCustom));
      },
    );

    test(
      'registra canais, permissões, ForegroundService, exibições e cancelamentos em memória',
      () async {
        final fake = PluginNotificacoesLocaisFake();
        const canal = AndroidNotificationChannel('id_canal', 'Nome Canal');
        const detalhesAndroid = AndroidNotificationDetails(
          'id_canal',
          'Nome Canal',
        );
        const detalhes = NotificationDetails(android: detalhesAndroid);

        await fake.criarCanalAndroid(canal);
        expect(fake.androidFake!.canaisCriados, [canal]);

        expect(await fake.solicitarPermissaoAndroid(), isTrue);
        expect(fake.androidFake!.chamadasSolicitarPermissao, 1);

        expect(
          await fake.solicitarPermissaoIOS(
            alert: true,
            badge: true,
            sound: false,
          ),
          isTrue,
        );
        expect(fake.iosFake!.chamadasSolicitarPermissao, 1);
        expect(fake.iosFake!.ultimoAlertaSolicitado, isTrue);
        expect(fake.iosFake!.ultimoBadgeSolicitado, isTrue);
        expect(fake.iosFake!.ultimoSomSolicitado, isFalse);

        final iniciouFg = await fake.iniciarServicoPrimeiroPlanoAndroid(
          id: 10,
          title: 'Laudo',
          body: 'Enviando',
          payload: 'sessao_1',
          notificationDetails: detalhesAndroid,
          foregroundServiceTypes: {
            AndroidServiceForegroundType.foregroundServiceTypeDataSync,
          },
        );
        expect(iniciouFg, isTrue);
        expect(fake.androidFake!.servicosIniciados.length, 1);
        expect(fake.androidFake!.servicosIniciados.first.id, 10);
        expect(fake.androidFake!.servicosIniciados.first.titulo, 'Laudo');
        expect(fake.androidFake!.servicosIniciados.first.corpo, 'Enviando');
        expect(fake.androidFake!.servicosIniciados.first.payload, 'sessao_1');
        expect(
          fake.androidFake!.servicosIniciados.first.detalhesAndroid,
          same(detalhesAndroid),
        );
        expect(
          fake.androidFake!.servicosIniciados.first.tiposServicoPrimeiroPlano,
          {AndroidServiceForegroundType.foregroundServiceTypeDataSync},
        );

        await fake.pararServicoPrimeiroPlanoAndroid();
        expect(fake.androidFake!.chamadasPararServicoPrimeiroPlano, 1);

        await fake.exibir(
          id: 10,
          title: 'Laudo',
          body: 'Concluído',
          payload: 'sessao_1',
          notificationDetails: detalhes,
        );
        expect(fake.notificacoesExibidas.length, 1);
        expect(fake.notificacoesExibidas.first.id, 10);
        expect(fake.notificacoesExibidas.first.titulo, 'Laudo');
        expect(fake.notificacoesExibidas.first.corpo, 'Concluído');
        expect(fake.notificacoesExibidas.first.payload, 'sessao_1');
        expect(fake.notificacoesExibidas.first.detalhes, same(detalhes));

        await fake.cancelar(id: 10);
        expect(fake.idsCancelados, [10]);
      },
    );

    test(
      'simula falhas determinísticas em todas as operações configuradas',
      () async {
        final fake = PluginNotificacoesLocaisFake();
        fake.erroAoInicializar = StateError('erro init');
        fake.erroAoExibir = StateError('erro show');
        fake.erroAoCancelar = StateError('erro cancel');
        fake.androidFake!.erroAoCriarCanal = StateError('erro canal');
        fake.androidFake!.erroAoSolicitarPermissao = StateError(
          'erro perm android',
        );
        fake.androidFake!.erroAoIniciarServicoPrimeiroPlano = StateError(
          'erro start fg',
        );
        fake.androidFake!.erroAoPararServicoPrimeiroPlano = StateError(
          'erro stop fg',
        );
        fake.iosFake!.erroAoSolicitarPermissao = StateError('erro perm ios');

        await expectLater(
          fake.inicializar(settings: const InitializationSettings()),
          throwsStateError,
        );
        await expectLater(fake.exibir(id: 1), throwsStateError);
        await expectLater(fake.cancelar(id: 1), throwsStateError);
        await expectLater(
          fake.criarCanalAndroid(
            const AndroidNotificationChannel('id', 'nome'),
          ),
          throwsStateError,
        );
        await expectLater(fake.solicitarPermissaoAndroid(), throwsStateError);
        await expectLater(
          fake.iniciarServicoPrimeiroPlanoAndroid(id: 1),
          throwsStateError,
        );
        await expectLater(
          fake.pararServicoPrimeiroPlanoAndroid(),
          throwsStateError,
        );
        await expectLater(fake.solicitarPermissaoIOS(), throwsStateError);
      },
    );
  });
}
