// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/gerenciador_notificacao_upload_laudo.dart';
import 'package:fixalog/core/services/gravador_breadcrumbs.dart';
import 'package:fixalog/features/home/views/home_screen.dart';
import '../../../fakes/plugin_notificacoes_locais_fake.dart';
import '../../../helpers/ambiente_teste_l10n.dart';

// Helper que envolve o widget numa árvore mínima sobre SQLite real em memória.
Widget _buildTestApp({required BancoDadosLocal banco}) {
  return ProviderScope(
    overrides: [
      overrideLocalePtBr,
      bancoDadosLocalProvider.overrideWithValue(banco),
    ],
    child: const MaterialApp(home: HomeScreen()),
  );
}

void main() {
  group('HomeScreen — Navegação entre Abas e Notificações', () {
    late BancoDadosLocal banco;

    setUp(() async {
      banco = await BancoDadosLocal.abrirEmMemoria();
    });

    tearDown(() async {
      await banco.fechar();
    });

    testWidgets('Exibe o bottom navigation bar com os três itens', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(banco: banco));
      await tester.pump();

      expect(find.text('Novo Protocolo'), findsOneWidget);
      expect(find.text('Histórico'), findsOneWidget);
      expect(find.text('Configurações'), findsOneWidget);
    });

    testWidgets('Navegar para aba Configurações exibe o conteúdo correto', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(banco: banco));
      await tester.pump();

      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();

      expect(find.text('Configurações'), findsWidgets);
    });

    testWidgets('Inicia na aba "Novo Protocolo" por padrão', (tester) async {
      await tester.pumpWidget(_buildTestApp(banco: banco));
      await tester.pump();

      expect(find.text('NOVO REGISTRO DE MANUTENÇÃO'), findsOneWidget);
      expect(find.text('HISTÓRICO RECENTE'), findsNothing);
    });

    testWidgets('Trocar para aba Histórico exibe o conteúdo correto', (
      tester,
    ) async {
      await tester.pumpWidget(_buildTestApp(banco: banco));
      await tester.pump();

      await tester.tap(find.text('Histórico'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Histórico'), findsWidgets);
      expect(find.text('LOGS TOTAIS'), findsOneWidget);
    });

    testWidgets('Voltar para aba Novo Protocolo após navegar', (tester) async {
      GravadorBreadcrumbs.resetarParaTestes();
      await tester.pumpWidget(_buildTestApp(banco: banco));
      await tester.pump();

      await tester.tap(find.text('Histórico'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Novo Protocolo'));
      await tester.pumpAndSettle();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      expect(find.text('NOVO REGISTRO DE MANUTENÇÃO'), findsOneWidget);
      final breadcrumbs = GravadorBreadcrumbs.instancia.obterBreadcrumbs();
      expect(
        breadcrumbs.map((b) => b['parametros']),
        containsAll([
          {'aba': 'historico'},
          {'aba': 'novo_protocolo'},
        ]),
      );
    });

    testWidgets(
      'Aba Configurações exibe dropdown de seleção de idioma (sem botões soltos), persiste no SQLite e atualiza os rótulos da UI sem overflow',
      (tester) async {
        late BancoDadosLocal banco;
        await tester.runAsync(() async {
          banco = await BancoDadosLocal.abrirEmMemoria();
        });
        addTearDown(() async {
          await tester.runAsync(() async => await banco.fechar());
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
            ],
            child: MaterialApp(
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: ResolvedorIdioma.localesSuportados,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Navega para a aba de Configurações (índice 2)
        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('seletor_idioma_config')), findsOneWidget);
        expect(find.byType(ChoiceChip), findsNothing);

        final dropdown = find.byKey(const Key('dropdown_idioma_config'));
        expect(dropdown, findsOneWidget);

        // Abre o menu dropdown e seleciona Alemão ('de')
        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('opcao_idioma_de')).last);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(banco.obterConfiguracaoSync(1)?.idiomaPreferido, equals('de'));
        expect(find.text('App-Sprache'), findsOneWidget);
        expect(find.text('Neues Protokoll'), findsOneWidget);
        expect(find.text('Verlauf'), findsOneWidget);

        await tester.tap(
          find.byKey(const Key('botao_gerenciar_identidade_config')),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('botao_login_google')), findsOneWidget);
      },
    );

    testWidgets(
      'Ao tocar na notificacao de conclusao de upload, reabre automaticamente a VisualizadorRelatorioScreen do laudo',
      (tester) async {
        late BancoDadosLocal banco;
        await tester.runAsync(() async {
          banco = await BancoDadosLocal.abrirEmMemoria();
          await banco.salvarSubmissao(
            SubmissionRecord()
              ..idSessao = 'sessao_notif_1'
              ..idProtocolo = 'material_registration'
              ..nomeProtocolo = 'Cadastro de Material'
              ..tituloExibicao = 'Barras Roscadas Inox 304'
              ..tipoRegistro = SubmissionTipoRegistro.material
              ..status = SubmissionStatus.gerado
              ..epubPath = '/inexistente.epub',
          );
          await banco.salvarSubmissao(
            SubmissionRecord()
              ..idSessao = 'sessao_notif_2'
              ..idProtocolo = 'manutencao_ferragens'
              ..nomeProtocolo = 'Manutenção Sem Título Exibição'
              ..tituloExibicao = ''
              ..tipoRegistro = SubmissionTipoRegistro.manutencao
              ..status = SubmissionStatus.gerado
              ..epubPath = '',
          );
        });

        final pluginFake = PluginNotificacoesLocaisFake();
        GerenciadorNotificacaoUploadLaudo.instancia.reiniciarParaTestes(
          novoPlugin: pluginFake,
        );
        addTearDown(() async {
          GerenciadorNotificacaoUploadLaudo.instancia.reiniciarParaTestes(
            novoPlugin: PluginNotificacoesLocaisFake(),
          );
          await tester.runAsync(() async => await banco.fechar());
        });

        // 1. Toque pendente registrado ANTES da montagem da HomeScreen
        await GerenciadorNotificacaoUploadLaudo.instancia.inicializar();
        pluginFake.simularToqueNotificacao(payload: 'sessao_notif_1');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              bancoDadosLocalProvider.overrideWithValue(banco),
            ],
            child: const MaterialApp(home: HomeScreen()),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Verifica que abriu a VisualizadorRelatorioScreen com o título do laudo
        expect(find.text('Barras Roscadas Inox 304'), findsOneWidget);

        // Volta para a HomeScreen e simula um novo toque em tempo real via stream
        Navigator.of(
          tester.element(find.text('Barras Roscadas Inox 304')),
        ).pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        pluginFake.simularToqueNotificacao(payload: 'sessao_notif_2');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Manutenção Sem Título Exibição'), findsOneWidget);
      },
    );
  });
}
