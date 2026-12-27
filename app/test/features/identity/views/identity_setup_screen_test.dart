// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/crypto_service.dart';
import 'package:fixalog/core/services/providers.dart';
import 'package:fixalog/features/home/views/home_screen.dart';
import 'package:fixalog/features/identity/viewmodels/identity_form_view_model.dart';
import 'package:fixalog/features/identity/views/identity_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../core/services/autenticacao_nuvem_service_fake.dart';
import '../../../fakes/crypto_service_fake.dart';
import '../../../helpers/ambiente_teste_l10n.dart';

void main() {
  const canalPermissoes = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermissoes, (call) async {
          if (call.method == 'requestPermissions') {
            final permissoes = (call.arguments as List).cast<int>();
            return <int, int>{for (final p in permissoes) p: 1};
          }
          return 1;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canalPermissoes, null);
  });

  Widget createWidgetUnderTest({
    BancoDadosLocal? banco,
    Locale? locale,
    TargetPlatform plataforma = TargetPlatform.iOS,
    CryptoService? cryptoService,
    AutenticacaoNuvemService? autenticacaoService,
    Future<void> Function()? solicitadorPermissoes,
  }) {
    return ProviderScope(
      overrides: [
        if (banco != null) bancoDadosLocalProvider.overrideWithValue(banco),
        localesSistemaProvider.overrideWithValue([
          locale ?? const Locale('pt', 'BR'),
        ]),
        if (cryptoService != null)
          cryptoServiceProvider.overrideWithValue(cryptoService),
        if (autenticacaoService != null)
          autenticacaoNuvemServiceProvider.overrideWithValue(
            autenticacaoService,
          ),
      ],
      child: MaterialApp(
        theme: ThemeData.dark().copyWith(platform: plataforma),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: ResolvedorIdioma.localesSuportados,
        home: IdentitySetupScreen(
          solicitadorPermissoes: solicitadorPermissoes,
        ),
      ),
    );
  }

  group('IdentitySetupScreen Widget Tests', () {
    testWidgets('Etapa 1 no iOS renderiza cabeçalho FIXA LOG e botões Google e Apple', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidgetUnderTest(plataforma: TargetPlatform.iOS),
      );
      await tester.pump();

      expect(find.text('FIXA'), findsOneWidget);
      expect(find.text('LOG'), findsOneWidget);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, const Color(0xFF2D3328));
      expect(find.byKey(const Key('botao_voltar_identidade')), findsNothing);
      expect(find.byKey(const Key('botao_login_google')), findsOneWidget);
      expect(find.byKey(const Key('botao_login_apple')), findsOneWidget);
      expect(find.text('Continuar com o Google'), findsOneWidget);
      expect(find.text('Continuar com a Apple'), findsOneWidget);
      expect(find.text('NOME COMPLETO'), findsNothing);
      expect(find.text('GERAR CHAVES E ENTRAR'), findsNothing);
    });

    testWidgets('Etapa 1 no Android renderiza exclusivamente botão do Google e oculta botão da Apple (PT e EN)', (
      tester,
    ) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          plataforma: TargetPlatform.android,
          locale: const Locale('pt'),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('botao_login_google')), findsOneWidget);
      expect(find.byKey(const Key('botao_login_apple')), findsNothing);
      expect(find.text('Continuar com o Google'), findsOneWidget);
      expect(find.text('Continuar com a Apple'), findsNothing);

      await tester.pumpWidget(
        createWidgetUnderTest(
          plataforma: TargetPlatform.android,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.byKey(const Key('botao_login_apple')), findsNothing);
    });

    testWidgets('Cancelamento do login na Etapa 1 não exibe SnackBar e erro OIDC exibe mensagem amigável localizada', (
      tester,
    ) async {
      final crypto = CryptoServiceFake();
      final auth = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        deveCancelarLogin: true,
      );
      await tester.pumpWidget(
        createWidgetUnderTest(
          plataforma: TargetPlatform.iOS,
          locale: const Locale('en'),
          cryptoService: crypto,
          autenticacaoService: auth,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('botao_login_apple')));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);

      auth.deveCancelarLogin = false;
      auth.deveFalharLogin = true;
      await tester.tap(find.byKey(const Key('botao_login_apple')));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.text('Could not complete sign-in. Please try again.'),
        findsOneWidget,
      );
      expect(find.textContaining('provider_disabled'), findsNothing);
    });

    testWidgets('Etapa 2 exibe aviso de nome público unificado (sem checkbox legado), permite selecionar clube pesquisável, usar avatar padrão e trocar conta', (
      tester,
    ) async {
      final crypto = CryptoServiceFake();
      final auth = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        nomeRetornadoOidc: 'Renato Aresta',
        clubeRetornadoOidc: 'FEMERJ',
        avatarUrlRetornadaOidc: 'https://serving.arestaclimb.com/perfil/x8siJek3FiG3aB/avatar.webp',
      );
      await tester.pumpWidget(
        createWidgetUnderTest(
          plataforma: TargetPlatform.iOS,
          cryptoService: crypto,
          autenticacaoService: auth,
        ),
      );
      await tester.pump();

      // Autentica com Apple na Etapa 1 para avançar à Etapa 2
      await tester.tap(find.byKey(const Key('botao_login_apple')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('badge_sessao_oidc')), findsOneWidget);
      expect(find.byKey(const Key('aviso_nome_publico_aresta')), findsOneWidget);
      expect(find.byKey(const Key('secao_avatar_perfil_fixalog')), findsOneWidget);
      expect(find.byKey(const Key('checkbox_atualizar_nome_aresta')), findsNothing);
      expect(find.byKey(const Key('card_seguranca_hardware')), findsOneWidget);
      expect(find.byKey(const Key('card_permissoes_dispositivo')), findsOneWidget);
      expect(find.text('ACESSO À CÂMERA'), findsOneWidget);
      expect(find.text('LOCALIZAÇÃO (GPS)'), findsOneWidget);

      // Reverte para avatar padrão Aresta
      await tester.tap(find.byKey(const Key('botao_avatar_padrao_fixalog')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('botao_avatar_padrao_fixalog')), findsNothing);

      // Abre seletor pesquisável de clubes e escolhe FEMERJ do catálogo oficial
      final seletorClube = find.byKey(const Key('botao_selecionar_clube_fixalog'));
      await tester.ensureVisible(seletorClube);
      await tester.pumpAndSettle();
      await tester.tap(seletorClube);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('campo_pesquisar_clube_fixalog')),
        'FEMERJ',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(
          ListTile,
          'FEMERJ — Federação de Esportes de Montanha do Estado do Rio de Janeiro',
        ),
      );
      await tester.pumpAndSettle();

      // Reabre seletor pesquisável e escolhe "Outro" para informar clube personalizado
      await tester.ensureVisible(seletorClube);
      await tester.pumpAndSettle();
      await tester.tap(seletorClube);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('campo_pesquisar_clube_fixalog')),
        'zzzzzz',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Outro'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campo_clube_outro_fixalog')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('campo_clube_outro_fixalog')),
        'Clube Local de Escalada',
      );
      await tester.pump();

      // Limpa o nome e tenta confirmar
      final textFields = find.byType(TextFormField);
      await tester.enterText(textFields.first, '');
      await tester.pumpAndSettle();

      final botao = find.byKey(const Key('botao_gerar_chaves_entrar'));
      await tester.ensureVisible(botao);
      await tester.pumpAndSettle();
      await tester.tap(botao);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.text('Atenção. O nome não pode estar vazio.'),
        findsOneWidget,
      );
      ScaffoldMessenger.of(tester.element(botao)).clearSnackBars();
      await tester.pumpAndSettle();

      // Troca de conta e retorna para a Etapa 1
      final botaoTrocar = find.byKey(const Key('botao_trocar_conta_oidc'));
      await tester.ensureVisible(botaoTrocar);
      await tester.pumpAndSettle();
      await tester.tap(botaoTrocar);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('botao_login_google')), findsOneWidget);
      expect(find.byKey(const Key('badge_sessao_oidc')), findsNothing);
    });

    testWidgets('autentica com Google, pré-preenche Nome/Clube, solicita permissões e navega para HomeScreen ao concluir', (
      tester,
    ) async {
      late BancoDadosLocal banco;
      await tester.runAsync(() async {
        banco = await BancoDadosLocal.abrirEmMemoria();
      });
      addTearDown(() async {
        await tester.runAsync(() async {
          await banco.fechar();
        });
      });

      var permissoesSolicitadas = false;
      final crypto = CryptoServiceFake();
      final auth = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        nomeRetornadoOidc: 'Renato Ferreira',
        clubeRetornadoOidc:
            'FEMERJ — Federação de Esportes de Montanha do Estado do Rio de Janeiro',
        emailRetornadoOidc: 'renato@arestaclimb.com',
      );

      // 1x1 PNG transparente válido para renderizar MemoryImage sem erro de codec
      final png1x1Valido = <int>[
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82,
      ];
      const canalCompress = MethodChannel('flutter_image_compress');
      const canalPicker = MethodChannel('plugins.flutter.io/image_picker');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            canalCompress,
            (call) async => Uint8List.fromList(png1x1Valido),
          );
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(canalCompress, null);
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(canalPicker, null);
      });

      await tester.pumpWidget(
        createWidgetUnderTest(
          banco: banco,
          plataforma: TargetPlatform.android,
          cryptoService: crypto,
          autenticacaoService: auth,
          solicitadorPermissoes: () async {
            permissoesSolicitadas = true;
          },
        ),
      );
      await tester.pump();

      final botaoGoogle = find.byKey(const Key('botao_login_google'));
      await tester.ensureVisible(botaoGoogle);
      await tester.pumpAndSettle();
      await tester.tap(botaoGoogle);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('badge_sessao_oidc')), findsOneWidget);
      expect(find.text('Renato Ferreira'), findsOneWidget);
      expect(
        find.text(
          'FEMERJ — Federação de Esportes de Montanha do Estado do Rio de Janeiro',
        ),
        findsOneWidget,
      );

      // Seleciona "Não sou associado" e depois volta a escolher FEMERJ do catálogo
      final seletorClube = find.byKey(const Key('botao_selecionar_clube_fixalog'));
      await tester.ensureVisible(seletorClube);
      await tester.pumpAndSettle();
      await tester.tap(seletorClube);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Não sou associado'));
      await tester.pumpAndSettle();

      await tester.tap(seletorClube);
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(
          ListTile,
          'FEMERJ — Federação de Esportes de Montanha do Estado do Rio de Janeiro',
        ),
      );
      await tester.pumpAndSettle();

      // Aciona botão Escolher foto e renderiza preview MemoryImage
      await tester.runAsync(() async {
        final arqTemp = File(
          '${Directory.systemTemp.path}/fixalog_widget_avatar_${DateTime.now().microsecondsSinceEpoch}.png',
        );
        await arqTemp.writeAsBytes(png1x1Valido);
        addTearDown(() async {
          if (arqTemp.existsSync()) await arqTemp.delete();
        });
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(canalPicker, (call) async => arqTemp.path);
      });
      final btnFoto = find.byKey(const Key('botao_alterar_avatar_fixalog'));
      await tester.ensureVisible(btnFoto);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(btnFoto);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      final botaoConfirmar = find.byKey(const Key('botao_gerar_chaves_entrar'));
      await tester.ensureVisible(botaoConfirmar);
      await tester.runAsync(() async {
        await tester.tap(botaoConfirmar);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      expect(permissoesSolicitadas, isTrue);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets(
      'renderiza textos localizados em Inglês, Árabe e Japonês sem overflow visual nas Etapas 1 e 2',
      (tester) async {
        final crypto = CryptoServiceFake();
        final auth = AutenticacaoNuvemServiceFake(
          crypto: crypto,
          clubeRetornadoOidc: '',
        );
        await auth.entrarComProvedorOidc(ProvedorOidc.google);

        late WidgetRef refCapturado;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              localesSistemaProvider.overrideWithValue(const [Locale('en')]),
              cryptoServiceProvider.overrideWithValue(crypto),
              autenticacaoNuvemServiceProvider.overrideWithValue(auth),
            ],
            child: MaterialApp(
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: ResolvedorIdioma.localesSuportados,
              home: Consumer(
                builder: (context, ref, _) {
                  refCapturado = ref;
                  return const IdentitySetupScreen();
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.text('PUBLIC DISPLAY NAME (ARESTA CLIMB & FIXALOG)'),
          findsOneWidget,
        );
        expect(find.text('GENERATE KEYS AND SIGN IN'), findsOneWidget);
        expect(find.text('Not affiliated'), findsOneWidget);

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('ar');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text('الاسم العام للعرض (Aresta Climb و Fixalog)'),
          findsOneWidget,
        );

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('ja');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text('公開表示名（Aresta Climb & Fixalog）'),
          findsOneWidget,
        );
        expect(find.text('鍵を生成して開始'), findsOneWidget);

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('it');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('GENERA CHIAVI E ACCEDI'), findsOneWidget);
        expect(find.text('Non sono iscritto'), findsOneWidget);

        await refCapturado
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('nl');
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('SLEUTELS GENEREREN EN INLOGGEN'), findsOneWidget);
        expect(find.text('Geen lid'), findsOneWidget);
      },
    );

    testWidgets(
      'mantém tela aberta ao abrir via Navigator.push após isSuccess=true prévio e executa Navigator.pop atualizando currentIdentityProvider ao salvar edição',
      (tester) async {
        late BancoDadosLocal banco;
        await tester.runAsync(() async {
          banco = await BancoDadosLocal.abrirEmMemoria();
        });
        addTearDown(() async {
          await tester.runAsync(() async {
            await banco.fechar();
          });
        });

        final crypto = CryptoServiceFake();
        final auth = AutenticacaoNuvemServiceFake(
          crypto: crypto,
          nomeRetornadoOidc: 'Renato Inicial',
          clubeRetornadoOidc: 'FEMERJ',
        );
        await auth.entrarComProvedorOidc(ProvedorOidc.google);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              overrideLocalePtBr,
              bancoDadosLocalProvider.overrideWithValue(banco),
              cryptoServiceProvider.overrideWithValue(crypto),
              autenticacaoNuvemServiceProvider.overrideWithValue(auth),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  final identidadeAsync = ref.watch(currentIdentityProvider);
                  return Scaffold(
                    key: const Key('tela_origem_config'),
                    body: Column(
                      children: [
                        Text(
                          'Identidade atual: ${identidadeAsync.valueOrNull?.nome ?? "nenhuma"}',
                        ),
                        ElevatedButton(
                          key: const Key('botao_abrir_edicao_identidade'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => IdentitySetupScreen(
                                  solicitadorPermissoes: () async {},
                                ),
                              ),
                            );
                          },
                          child: const Text('Editar Identidade'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Simula conclusão prévia do onboarding deixando isSuccess=true no provider compartilhado
        final container = ProviderScope.containerOf(
          tester.element(find.byKey(const Key('tela_origem_config'))),
        );
        await tester.runAsync(() async {
          await container
              .read(identityFormViewModelProvider.notifier)
              .submitIdentity(
                'Renato Inicial',
                'FEMERJ',
                exigirAutenticacaoOidc: true,
              );
        });
        container.invalidate(currentIdentityProvider);
        await tester.pumpAndSettle();
        expect(
          container.read(identityFormViewModelProvider).isSuccess,
          isTrue,
        );
        expect(find.text('Identidade atual: Renato Inicial'), findsOneWidget);

        // Abre a IdentitySetupScreen empilhada (como na TelaConfiguracoes)
        await tester.tap(find.byKey(const Key('botao_abrir_edicao_identidade')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // Já durante a transição (antes de concluir postFrameCallback assíncrono),
        // os campos devem estar pré-preenchidos sincronamente e o botão voltar visível
        expect(find.byType(IdentitySetupScreen), findsOneWidget);
        expect(find.text('Renato Inicial'), findsOneWidget);
        expect(find.text('FEMERJ'), findsOneWidget);
        expect(find.byKey(const Key('botao_voltar_identidade')), findsOneWidget);

        await tester.pumpAndSettle();

        // Testa cancelar a edição pelo botão voltar no topo da tela
        await tester.tap(find.byKey(const Key('botao_voltar_identidade')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tela_origem_config')), findsOneWidget);
        expect(find.byType(IdentitySetupScreen), findsNothing);

        // Abre novamente a IdentitySetupScreen empilhada para editar e salvar
        await tester.tap(find.byKey(const Key('botao_abrir_edicao_identidade')));
        await tester.pumpAndSettle();

        // A tela DEVE permanecer aberta para edição (sem auto-navegar imediatamente)
        expect(find.byType(IdentitySetupScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
        expect(find.text('Renato Inicial'), findsOneWidget);

        // Edita o nome e confirma
        final textFields = find.byType(TextFormField);
        await tester.enterText(textFields.first, 'Renato Editado');
        await tester.pump();

        final botaoConfirmar = find.byKey(const Key('botao_gerar_chaves_entrar'));
        await tester.ensureVisible(botaoConfirmar);
        await tester.runAsync(() async {
          await tester.tap(botaoConfirmar);
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pumpAndSettle();

        // Deve ter executado Navigator.pop de volta para a tela_origem_config sem empilhar HomeScreen
        expect(find.byKey(const Key('tela_origem_config')), findsOneWidget);
        expect(find.byType(IdentitySetupScreen), findsNothing);
        expect(find.byType(HomeScreen), findsNothing);
        expect(find.text('Identidade atual: Renato Editado'), findsOneWidget);
      },
    );
  });
}
