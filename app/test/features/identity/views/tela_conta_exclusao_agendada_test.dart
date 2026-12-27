// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:fixalog/features/identity/views/tela_conta_exclusao_agendada.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../core/services/autenticacao_nuvem_service_fake.dart';
import '../../../fakes/crypto_service_fake.dart';

void main() {
  final dataExclusaoUtc = DateTime.utc(2026, 7, 22, 14, 30);

  Widget montarTela({
    required AutenticacaoNuvemServiceFake authFake,
    required Locale locale,
    double textScale = 1.0,
  }) {
    return ProviderScope(
      overrides: [
        autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
        localesSistemaProvider.overrideWithValue([locale]),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: ResolvedorIdioma.localesSuportados,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(textScale * 1.25),
            ),
            child: child!,
          );
        },
        home: TelaContaExclusaoAgendada(exclusaoAgendadaEm: dataExclusaoUtc),
      ),
    );
  }

  AutenticacaoNuvemServiceFake criarAuthEmCarencia() {
    return AutenticacaoNuvemServiceFake(
      crypto: CryptoServiceFake(),
      sessaoArmazenada: SessaoUsuarioNuvem(
        userId: 'usr-1',
        autorIdPublico: 'aB12cD34eF56gH',
        email: 'renato@arestaclimb.com',
        provedor: ProvedorOidc.google,
        nomeCompleto: 'Renato',
        clubeAssociacao: 'FEMERJ',
        jwtSupabase: 'jwt-1',
        refreshToken: 'rt-1',
        atestadoOidcJwt: 'oidc-1',
        fingerprintChavePublica: 'fp-1',
        exclusaoAgendadaEm: dataExclusaoUtc,
      ),
    );
  }

  group('TelaContaExclusaoAgendada', () {
    testWidgets('exibe data com fraseamento "a partir de", botão cancelar e botão sair', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authFake = criarAuthEmCarencia();
      await tester.pumpWidget(
        montarTela(authFake: authFake, locale: const Locale('pt')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Conta agendada para exclusão'), findsOneWidget);
      expect(find.textContaining('a partir de'), findsOneWidget);
      expect(find.byKey(const Key('botao_cancelar_exclusao_conta')), findsOneWidget);
      expect(find.byKey(const Key('botao_sair_conta_carencia')), findsOneWidget);
    });

    testWidgets('acionar cancelar exclusão exibe progresso e limpa exclusaoAgendadaEm da sessão', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final completer = Completer<ResultadoCancelamentoExclusao>();
      final authFake = criarAuthEmCarencia()
        ..cancelamentoEmVooOverride = () => completer.future;

      await tester.pumpWidget(
        montarTela(authFake: authFake, locale: const Locale('pt')),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const Key('botao_cancelar_exclusao_conta')),
      );
      await tester.tap(find.byKey(const Key('botao_cancelar_exclusao_conta')));
      await tester.pump();
      expect(find.text('CANCELANDO EXCLUSÃO...'), findsOneWidget);

      completer.complete(ResultadoCancelamentoExclusao.cancelado);
      await tester.pumpAndSettle();

      expect(authFake.sessaoArmazenada?.estaEmCarenciaExclusao, isFalse);
    });

    testWidgets('exibe banner localizado de erro sem conexão quando cancelamento falha por rede', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authFake = criarAuthEmCarencia()
        ..resultadoCancelamentoConfigurado =
            ResultadoCancelamentoExclusao.semConexao;

      await tester.pumpWidget(
        montarTela(authFake: authFake, locale: const Locale('pt')),
      );
      await tester.pumpAndSettle();

      final botaoCancelar = find.byKey(const Key('botao_cancelar_exclusao_conta'));
      await tester.ensureVisible(botaoCancelar);
      await tester.tap(botaoCancelar);
      await tester.pumpAndSettle();

      expect(find.textContaining('Sem conexão'), findsOneWidget);
    });

    testWidgets('exibe banner localizado de sessão expirada quando cancelamento retorna sessaoRevogada', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authFake = criarAuthEmCarencia()
        ..resultadoCancelamentoConfigurado =
            ResultadoCancelamentoExclusao.sessaoRevogada;

      await tester.pumpWidget(
        montarTela(authFake: authFake, locale: const Locale('pt')),
      );
      await tester.pumpAndSettle();

      final botaoCancelar = find.byKey(const Key('botao_cancelar_exclusao_conta'));
      await tester.ensureVisible(botaoCancelar);
      await tester.tap(botaoCancelar);
      await tester.pumpAndSettle();

      expect(find.textContaining('sessão expirou'), findsOneWidget);
    });

    testWidgets('exibe banner localizado de erro genérico quando cancelamento retorna erroTecnico', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authFake = criarAuthEmCarencia()
        ..resultadoCancelamentoConfigurado =
            ResultadoCancelamentoExclusao.erroTecnico;

      await tester.pumpWidget(
        montarTela(authFake: authFake, locale: const Locale('pt')),
      );
      await tester.pumpAndSettle();

      final botaoCancelar = find.byKey(const Key('botao_cancelar_exclusao_conta'));
      await tester.ensureVisible(botaoCancelar);
      await tester.tap(botaoCancelar);
      await tester.pumpAndSettle();

      expect(find.textContaining('Não foi possível cancelar'), findsOneWidget);
    });

    testWidgets('desabilita cancelar e exibe aviso quando conta já foi excluída (PT404), mantendo sair ativo', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authFake = criarAuthEmCarencia()
        ..resultadoCancelamentoConfigurado =
            ResultadoCancelamentoExclusao.contaJaExcluida;

      await tester.pumpWidget(
        montarTela(authFake: authFake, locale: const Locale('pt')),
      );
      await tester.pumpAndSettle();

      final botaoCancelarFinder = find.byKey(
        const Key('botao_cancelar_exclusao_conta'),
      );
      await tester.ensureVisible(botaoCancelarFinder);
      await tester.tap(botaoCancelarFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('aviso_conta_ja_excluida')), findsOneWidget);
      final botaoCancelar = tester.widget<ElevatedButton>(botaoCancelarFinder);
      expect(botaoCancelar.onPressed, isNull);

      final botaoSairFinder = find.byKey(const Key('botao_sair_conta_carencia'));
      await tester.ensureVisible(botaoSairFinder);
      await tester.tap(botaoSairFinder);
      await tester.pumpAndSettle();
      expect(await authFake.obterSessaoAtual(), isNull);
    });

    for (final locale in const <Locale>[
      Locale('pt'),
      Locale('de'),
      Locale('it'),
      Locale('nl'),
      Locale('ar'),
    ]) {
      testWidgets(
        'renderiza sem overflow em 320x568 com fonte 1.5x (1.875x efetivo) no idioma ${locale.languageCode}',
        (tester) async {
          tester.view.physicalSize = const Size(320, 568);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          final authFake = criarAuthEmCarencia();

          await tester.pumpWidget(
            montarTela(
              authFake: authFake,
              locale: locale,
              textScale: 1.5,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          if (locale.languageCode == 'ar') {
            final ctx = tester.element(
              find.byKey(const Key('tela_conta_exclusao_agendada')),
            );
            expect(Directionality.of(ctx), equals(TextDirection.rtl));
          }
        },
      );
    }
  });
}
