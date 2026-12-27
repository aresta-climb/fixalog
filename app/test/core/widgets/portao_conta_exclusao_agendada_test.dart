// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:feedback/feedback.dart';
import 'package:fixalog/features/feedback/l10n/delegado_localizacao_feedback.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:fixalog/core/widgets/portao_conta_exclusao_agendada.dart';
import 'package:fixalog/features/feedback/views/construtor_feedback_usuario.dart';
import 'package:fixalog/features/identity/views/tela_conta_exclusao_agendada.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../fakes/crypto_service_fake.dart';
import '../../fakes/autenticacao_nuvem_service_fake.dart';

void main() {
  SessaoUsuarioNuvem criarSessao({DateTime? exclusaoAgendadaEm}) {
    return SessaoUsuarioNuvem(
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
      exclusaoAgendadaEm: exclusaoAgendadaEm,
    );
  }

  group('PortaoContaExclusaoAgendada', () {
    testWidgets('exibe TelaContaExclusaoAgendada mantendo filho preservado sob Offstage e bloqueando retorno', (tester) async {
      final authFake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        sessaoArmazenada: criarSessao(
          exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
        ),
      );
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
          ],
          child: MaterialApp(
            navigatorKey: navKey,
            locale: const Locale('pt'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: ResolvedorIdioma.localesSuportados,
            home: PortaoContaExclusaoAgendada(
              navigatorKey: navKey,
              reconciliarAutomaticamente: false,
              child: const Scaffold(body: Text('Conteudo Principal')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TelaContaExclusaoAgendada), findsOneWidget);
      expect(find.text('Conteudo Principal'), findsNothing);
      expect(
        find.text('Conteudo Principal', skipOffstage: false),
        findsOneWidget,
      );

      // Botão voltar do sistema fica bloqueado sob PopScope(canPop: false)
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TelaContaExclusaoAgendada), findsOneWidget);
    });

    testWidgets('fecha modais raiz via popUntil e oculta overlay de feedback ao entrar em carência', (tester) async {
      final authFake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        sessaoArmazenada: criarSessao(),
      );
      final navKey = GlobalKey<NavigatorState>();
      var feedbackOcultado = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
          ],
          child: MaterialApp(
            navigatorKey: navKey,
            locale: const Locale('pt'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: ResolvedorIdioma.localesSuportados,
            home: PortaoContaExclusaoAgendada(
              navigatorKey: navKey,
              reconciliarAutomaticamente: false,
              aoFecharOverlayFeedback: (_) => feedbackOcultado++,
              child: Scaffold(
                body: Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        builder: (_) => const AlertDialog(
                          content: Text('Modal Aberto'),
                        ),
                      );
                    },
                    child: const Text('Abrir Modal'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abrir Modal'));
      await tester.pumpAndSettle();
      expect(find.text('Modal Aberto'), findsOneWidget);

      authFake.atualizarSessaoParaTeste(
        criarSessao(exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Modal Aberto'), findsNothing);
      expect(feedbackOcultado, equals(1));
      expect(find.byType(TelaContaExclusaoAgendada), findsOneWidget);
    });

    testWidgets('reconcilia ao retomar aplicativo (resumed) respeitando rate-limit de 15 segundos', (tester) async {
      var agora = DateTime.utc(2026, 7, 15, 12, 0, 0);
      final authFake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        sessaoArmazenada: criarSessao(),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
          ],
          child: MaterialApp(
            locale: const Locale('pt'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: ResolvedorIdioma.localesSuportados,
            home: PortaoContaExclusaoAgendada(
              relogio: () => agora,
              child: const Scaffold(body: Text('Conteudo Principal')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(authFake.chamadasReconciliacao, equals(1));

      // Retorno em 5s (< 15s) -> bloqueado pelo rate-limit
      agora = agora.add(const Duration(seconds: 5));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(authFake.chamadasReconciliacao, equals(1));

      // Retorno em +16s (>= 15s) -> reconcilia novamente
      agora = agora.add(const Duration(seconds: 16));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(authFake.chamadasReconciliacao, equals(2));
    });

    testWidgets('oculta overlay real do BetterFeedback acima do MaterialApp ao entrar em carência', (tester) async {
      final authFake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        sessaoArmazenada: criarSessao(),
      );
      final navKey = GlobalKey<NavigatorState>();
      late BuildContext contextoInterno;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
          ],
          child: BetterFeedback(
            feedbackBuilder: construtorFeedbackUsuario,
            localizationsDelegates: const [
              ...GlobalMaterialLocalizations.delegates,
              DelegadoLocalizacaoFeedback.instancia,
            ],
            child: MaterialApp(
              navigatorKey: navKey,
              locale: const Locale('pt'),
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: ResolvedorIdioma.localesSuportados,
              home: PortaoContaExclusaoAgendada(
                navigatorKey: navKey,
                reconciliarAutomaticamente: false,
                child: Builder(
                  builder: (context) {
                    contextoInterno = context;
                    return const Scaffold(body: Text('Conteudo Principal'));
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      BetterFeedback.of(contextoInterno).show((_) async {});
      await tester.pumpAndSettle();
      expect(BetterFeedback.of(contextoInterno).isVisible, isTrue);

      authFake.atualizarSessaoParaTeste(
        criarSessao(exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10)),
      );
      await tester.pumpAndSettle();

      expect(BetterFeedback.of(contextoInterno).isVisible, isFalse);
      expect(find.byType(TelaContaExclusaoAgendada), findsOneWidget);
    });

    testWidgets(
      'mantém TelaContaExclusaoAgendada montada exibindo erro de sessão expirada em sessaoRevogada até tocar em Sair',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final authFake = AutenticacaoNuvemServiceFake(
          crypto: CryptoServiceFake(),
          sessaoArmazenada: criarSessao(
            exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
          ),
          resultadoCancelamentoConfigurado:
              ResultadoCancelamentoExclusao.sessaoRevogada,
        );
        final navKey = GlobalKey<NavigatorState>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
              localesSistemaProvider.overrideWithValue(const [Locale('pt')]),
            ],
            child: MaterialApp(
              navigatorKey: navKey,
              locale: const Locale('pt'),
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: ResolvedorIdioma.localesSuportados,
              home: PortaoContaExclusaoAgendada(
                navigatorKey: navKey,
                reconciliarAutomaticamente: false,
                child: const Scaffold(body: Text('Conteudo Principal')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final botaoCancelar = find.byKey(
          const Key('botao_cancelar_exclusao_conta'),
        );
        await tester.ensureVisible(botaoCancelar);
        await tester.tap(botaoCancelar);
        await tester.pumpAndSettle();

        expect(find.byType(TelaContaExclusaoAgendada), findsOneWidget);
        expect(find.textContaining('sessão expirou'), findsOneWidget);
        expect(find.text('Conteudo Principal'), findsNothing);

        final botaoSair = find.byKey(const Key('botao_sair_conta_carencia'));
        await tester.ensureVisible(botaoSair);
        await tester.tap(botaoSair);
        await tester.pumpAndSettle();

        expect(find.byType(TelaContaExclusaoAgendada), findsNothing);
        expect(find.text('Conteudo Principal'), findsOneWidget);
        expect(await authFake.obterSessaoAtual(), isNull);
      },
    );
  });
}
