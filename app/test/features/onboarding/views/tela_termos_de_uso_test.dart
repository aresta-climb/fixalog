// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixalog/features/onboarding/views/tela_termos_de_uso.dart';
import 'package:fixalog/core/constantes/versao_legal.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/identity_record.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import '../../../fakes/autenticacao_nuvem_service_fake.dart';
import '../../../fakes/crypto_service_fake.dart';
import '../../../fakes/pacote_assets_fake.dart';
import '../../../fakes/registro_logger_fake.dart';
import 'package:fixalog/features/home/views/home_screen.dart';
import 'package:fixalog/features/identity/views/identity_setup_screen.dart';

void main() {
  late PacoteAssetsFake assetsTeste;
  late BancoDadosLocal banco;
  late AutenticacaoNuvemServiceFake authFake;

  setUp(() async {
    banco = await BancoDadosLocal.abrirEmMemoria();
    authFake = AutenticacaoNuvemServiceFake(crypto: CryptoServiceFake());
    assetsTeste = PacoteAssetsFake(textos: {
      'legal/repo/public/docs/termos-de-uso-fixalog.md':
          '# Termos Fixalog\n\nTexto dos termos.\n\n[Privacidade Inline](/politica-de-privacidade-fixalog)',
      'legal/repo/public/docs/politica-de-privacidade-fixalog.md':
          '# Politica Fixalog\n\nConteudo de privacidade.',
      'legal/repo/public/docs/en/termos-de-uso-fixalog.md':
          '# Fixalog Terms EN\n\nEnglish terms text.\n\n[Privacy Policy Link](#privacy-policy)',
      'legal/repo/public/docs/en/politica-de-privacidade-fixalog.md':
          '# Fixalog Privacy EN\n\nEnglish privacy content.',
      'legal/repo/public/docs/it/termos-de-uso-fixalog.md':
          '# Termini Fixalog IT\n\nTesto in italiano.',
      'legal/repo/public/docs/it/politica-de-privacidade-fixalog.md':
          '# Privacy Fixalog IT\n\nContenuto privacy italiano.',
      'legal/repo/public/docs/nl/termos-de-uso-fixalog.md':
          '# Voorwaarden Fixalog NL\n\nNederlandse tekst.',
      'legal/repo/public/docs/nl/politica-de-privacidade-fixalog.md':
          '# Privacy Fixalog NL\n\nNederlandse privacytekst.',
    });
  });

  tearDown(() async {
    await banco.fechar();
  });

  Widget criarWidgetDeTeste({
    AssetBundle? bundle,
    VoidCallback? aoAceitar,
    List<Override> overrides = const [],
  }) {
    return ProviderScope(
      overrides: [
        bancoDadosLocalProvider.overrideWithValue(banco),
        autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
        localesSistemaProvider.overrideWithValue(const [Locale('pt', 'BR')]),
        ...overrides,
      ],
      child: MaterialApp(
        home: TelaTermosDeUso(
          assetBundle: bundle ?? assetsTeste,
          aoAceitar: aoAceitar,
        ),
      ),
    );
  }

  testWidgets('Renderiza markdown dos termos e mantem botao desabilitado sem checkbox', (tester) async {
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    expect(find.text('Termos de Uso e Auditoria Técnica'), findsOneWidget);
    expect(find.textContaining('Termos Fixalog'), findsOneWidget);
    expect(find.textContaining('Li e concordo com os Termos de Uso e a Política de Privacidade.'), findsOneWidget);

    final botao = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Aceitar Termos e Continuar'));
    expect(botao.onPressed, isNull);
  });

  testWidgets('Marcar o checkbox habilita o botao de aceite', (tester) async {
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    final checkbox = find.byType(Checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    final botao = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Aceitar Termos e Continuar'));
    expect(botao.onPressed, isNotNull);
  });

  testWidgets('Abre e fecha modal inferior de politica de privacidade via botao de apoio', (tester) async {
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    final btnPolitica = find.text('Ler Política de Privacidade');
    expect(btnPolitica, findsOneWidget);
    await tester.tap(btnPolitica);
    await tester.pumpAndSettle();

    expect(find.text('Política de Privacidade - Fixalog'), findsOneWidget);
    expect(find.textContaining('Politica Fixalog'), findsOneWidget);

    // Fecha o modal
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.close), findsNothing);

    // Também abre o modal clicando em link de privacidade dentro do Markdown
    await tester.tap(find.text('Privacidade Inline', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Política de Privacidade - Fixalog'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
  });

  testWidgets('Exibe mensagem amigavel, registra logError com StackTrace e permite tentar novamente em caso de erro no asset', (tester) async {
    final loggerFake = RegistroLoggerFake();
    RegistroLogger.instancia = loggerFake;
    addTearDown(RegistroLogger.resetarParaTestes);

    final assetsComErro = PacoteAssetsFake();
    await tester.pumpWidget(criarWidgetDeTeste(bundle: assetsComErro));
    await tester.pumpAndSettle();

    expect(find.textContaining('Não foi possível carregar os termos de uso locais'), findsOneWidget);
    expect(loggerFake.errosRegistrados, hasLength(1));
    expect(loggerFake.errosRegistrados.first.stackTrace, isNotNull);
    final btnTentarNovamente = find.text('Tentar Novamente');
    expect(btnTentarNovamente, findsOneWidget);
    await tester.tap(btnTentarNovamente);
    await tester.pumpAndSettle();
    expect(loggerFake.errosRegistrados, hasLength(2));
  });

  testWidgets('Clicar no botao habilitado grava dados no banco SQLite em memoria e chama aoAceitar', (tester) async {
    var foiAceito = false;

    await tester.pumpWidget(criarWidgetDeTeste(
      aoAceitar: () {
        foiAceito = true;
      },
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Aceitar Termos e Continuar'));
    await tester.pumpAndSettle();

    expect(foiAceito, isTrue);
    final configSalva = await banco.obterConfiguracao(1);
    expect(configSalva, isNotNull);
    expect(configSalva!.versaoTermosAceita, equals(kVersaoLegal));
    expect(configSalva.dataHoraAceiteTermos, isNotNull);
  });

  testWidgets('Navega para HomeScreen quando aoAceitar for nulo e o usuario tiver identidade', (tester) async {
    await tester.runAsync(() async {
      await banco.salvarIdentidade(
        IdentityRecord()
          ..nome = 'Escalador Cadastrado'
          ..clubeAssociacao = 'FEMERJ',
      );
      await authFake.entrarComProvedorOidc(ProvedorOidc.google);
    });
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Aceitar Termos e Continuar'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Navega para IdentitySetupScreen quando aoAceitar for nulo e o usuario nao tiver identidade', (tester) async {
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Aceitar Termos e Continuar'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(IdentitySetupScreen), findsOneWidget);
  });

  testWidgets('Permite trocar o idioma pelo seletor na AppBar, atualizando textos, documentos legais e SQLite imediatamente', (tester) async {
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    expect(find.text('Termos de Uso e Auditoria Técnica'), findsOneWidget);
    expect(find.textContaining('Termos Fixalog'), findsOneWidget);

    final seletor = find.byKey(const Key('seletor_idioma_termos'));
    expect(seletor, findsOneWidget);
    expect(find.descendant(of: seletor, matching: find.text('PT')), findsOneWidget);
    await tester.tap(seletor);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.descendant(of: seletor, matching: find.text('EN')), findsOneWidget);
    expect(find.text('Terms of Use and Technical Audit'), findsOneWidget);
    expect(find.textContaining('Fixalog Terms EN'), findsOneWidget);
    expect(find.text('Accept Terms and Continue'), findsOneWidget);
    expect(banco.obterConfiguracaoSync()?.idiomaPreferido, equals('en'));

    // Abre modal de privacidade em inglês pelo link canônico #privacy-policy
    await tester.tap(find.text('Privacy Policy Link', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('Privacy Policy - Fixalog'), findsOneWidget);
    expect(find.textContaining('Fixalog Privacy EN'), findsOneWidget);
  });

  testWidgets('Faz fallback para en ou caminho legado quando o arquivo do idioma selecionado nao existe no bundle', (tester) async {
    final bundleLegado = PacoteAssetsFake(textos: {
      'legal/repo/public/docs/termos-de-uso-fixalog.md': '# Termos Legado Raiz',
      'legal/repo/public/docs/politica-de-privacidade-fixalog.md': '# Politica Legada Raiz',
    });

    await tester.pumpWidget(criarWidgetDeTeste(
      bundle: bundleLegado,
      overrides: [
        localesSistemaProvider.overrideWithValue(const [Locale('ja', 'JP')]),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('Termos Legado Raiz'), findsOneWidget);
  });

  testWidgets('Carrega documentos legais e UI nos novos idiomas Italiano (it) e Neerlandês (nl)', (tester) async {
    await tester.pumpWidget(criarWidgetDeTeste());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('seletor_idioma_termos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Termini Fixalog IT'), findsOneWidget);
    expect(banco.obterConfiguracaoSync()?.idiomaPreferido, equals('it'));

    await tester.tap(find.byKey(const Key('seletor_idioma_termos')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nederlands'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Voorwaarden Fixalog NL'), findsOneWidget);
    expect(banco.obterConfiguracaoSync()?.idiomaPreferido, equals('nl'));
  });

  testWidgets(
    'Recarrega Termos e Política Markdown quando idiomaAtivoProvider muda externamente (didChangeLocales) com guarda contra corrida assíncrona',
    (tester) async {
      final bloqueioEn = Completer<String>();
      final bundleCorrida = PacoteAssetsFake(
        textos: assetsTeste.textos,
        bloqueiosTexto: {
          'legal/repo/public/docs/en/termos-de-uso-fixalog.md': bloqueioEn.future,
        },
      );

      final container = ProviderContainer(
        overrides: [
          bancoDadosLocalProvider.overrideWithValue(banco),
          autenticacaoNuvemServiceProvider.overrideWithValue(authFake),
          localesSistemaProvider.overrideWithValue(const [Locale('pt', 'BR')]),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: TelaTermosDeUso(assetBundle: bundleCorrida),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Termos Fixalog'), findsOneWidget);

      // Troca rápida 1: pt -> en (lento, aguardando bloqueioEn)
      container
          .read(idiomaAtivoProvider.notifier)
          .sincronizarComLocalesSistema(const [Locale('en', 'US')]);
      await tester.pump();

      // Troca rápida 2: en -> it (rápido, resolve imediatamente)
      container
          .read(idiomaAtivoProvider.notifier)
          .sincronizarComLocalesSistema(const [Locale('it', 'IT')]);
      await tester.pumpAndSettle();
      expect(find.textContaining('Termini Fixalog IT'), findsOneWidget);

      // Resposta atrasada de 'en' chega depois -> guarda de geração impede sobrescrever 'it'
      bloqueioEn.complete('# Fixalog Terms EN ATRASADO');
      await tester.pumpAndSettle();
      expect(find.textContaining('Termini Fixalog IT'), findsOneWidget);
      expect(find.textContaining('Fixalog Terms EN ATRASADO'), findsNothing);
    },
  );
}
