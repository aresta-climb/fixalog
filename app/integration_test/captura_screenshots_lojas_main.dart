// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fixalog/core/l10n/generated/strings.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/identity_record.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/models/proto/protos/registro.pb.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/epub_document_builder.dart';
import 'package:fixalog/core/smoke_ci/configuracao_smoke_ci.dart';
import 'package:fixalog/features/home/views/history_screen.dart';
import 'package:fixalog/features/home/views/new_protocol_screen.dart';
import 'package:fixalog/features/pdf_generation/views/visualizador_relatorio_screen.dart';
import 'package:fixalog/features/wizard/views/wizard_screen.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Entrypoint descartável para captura determinística dos 45 screenshots das lojas
/// do Fixalog em emulador Android KVM (`--target=integration_test/captura_screenshots_lojas_main.dart`).
///
/// Reside estritamente fora de `app/lib/`, nunca entrando nos pacotes oficiais de loja.
void main() {
  unawaited(executarCapturaScreenshotsLojasFixalog());
}

Future<void> _aguardarQuadrosEstaveisPadrao() async {
  for (var i = 0; i < 4; i++) {
    final completer = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!completer.isCompleted) completer.complete();
    });
    WidgetsBinding.instance.scheduleFrame();
    await completer.future;
  }
  await Future<void>.delayed(const Duration(milliseconds: 250));
}

ThemeData _construirTemaEscuroFielFixalog() {
  return ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'NotoSans',
    fontFamilyFallback: const <String>['NotoSansArabic', 'NotoSansJP'],
    scaffoldBackgroundColor: const Color(0xFF121416),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFFF6B00),
      primaryContainer: Color(0xFFFF6B00),
      onPrimaryContainer: Colors.black,
      secondary: Color(0xFF4F6D44),
      surface: Color(0xFF1A1C1E),
      surfaceContainerHighest: Color(0xFF333537),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.black,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFF333537),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFFF6B00), width: 2),
      ),
      border: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
    ),
  );
}

Registro _construirRegistroDemonstracao(
  String codigoIdioma,
  String yamlManutencao,
) {
  return Registro()
    ..idProtocolo = 'manutencao'
    ..versaoProtocolo = '1.0'
    ..idSessao = 'demo-fixalog-2026'
    ..utcTimestampInicio = Int64(1797777000)
    ..utcTimestampFim = Int64(1797779400)
    ..idMantenedor = 'demo-mantenedor-fixalog'
    ..yamlConteudo = yamlManutencao
    ..respostas['nome_pico'] = (Resposta()..texto = 'Pedra Grande')
    ..respostas['nome_via'] = (Resposta()..texto = 'Aresta Clássica · P3')
    ..respostas['estado_geral'] = (Resposta()..texto = 'OK ($codigoIdioma)');
}

Future<File> _prepararXhtmlRealLocalizado(
  Directory dirBase,
  Locale locale,
  String yamlManutencao,
) async {
  final dir = Directory('${dirBase.path}/captura_laudo_${locale.languageCode}')
    ..createSync(recursive: true);
  final builder = const EpubDocumentBuilder();
  final codigo = locale.languageCode;
  final css = builder.gerarCss(codigoIdioma: codigo);
  await File('${dir.path}/estilo.css').writeAsString(css);

  final xhtml = builder.gerarXhtml(
    registro: _construirRegistroDemonstracao(codigo, yamlManutencao),
    idSessao: 'demo-fixalog-2026',
    urlCanonica: 'https://fixalog.app/v/demo-fixalog-2026',
    codigoIdioma: codigo,
  );
  final arquivo = File('${dir.path}/relatorio.xhtml');
  await arquivo.writeAsString(xhtml);
  return arquivo;
}

const Set<String> _idsSessoesDemoFixalog = <String>{
  'demo-sessao-manutencao-01',
  'demo-sessao-inspecao-02',
};

Future<void> _limparRascunhosCaptura(BancoDadosLocal banco) async {
  final submissoes = await banco.listarSubmissoes();
  for (final item in submissoes) {
    if (!_idsSessoesDemoFixalog.contains(item.idSessao)) {
      await banco.deletarSubmissaoPorIdSessao(item.idSessao);
    }
  }
}

Future<void> _semearHistoricoDemonstracao(
  BancoDadosLocal banco,
  String caminhoXhtmlPadrao,
) async {
  await banco.salvarIdentidade(
    IdentityRecord()
      ..nome = 'Aresta Climb Field Team'
      ..clubeAssociacao = 'Clube Mineiro de Escalada'
      ..dataRegistro = DateTime.utc(2026, 12, 20),
  );
  await banco.salvarSubmissao(
    SubmissionRecord()
      ..idSessao = 'demo-sessao-manutencao-01'
      ..idProtocolo = 'manutencao'
      ..nomeProtocolo = 'Manutenção de Proteções'
      ..tituloExibicao = 'Pedra Grande · Via Aresta Clássica (P3)'
      ..tipoRegistro = SubmissionTipoRegistro.manutencao
      ..dataInclusao = DateTime.utc(2026, 12, 20, 15, 10)
      ..hashAssinatura = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
      ..pdfPath = caminhoXhtmlPadrao
      ..epubPath = caminhoXhtmlPadrao
      ..protobufPath = caminhoXhtmlPadrao
      ..enviadoNuvem = true
      ..status = SubmissionStatus.gerado,
  );
  await banco.salvarSubmissao(
    SubmissionRecord()
      ..idSessao = 'demo-sessao-inspecao-02'
      ..idProtocolo = 'inspecao_visual'
      ..nomeProtocolo = 'Inspeção Visual'
      ..tituloExibicao = 'Setor Sul · Parada Dupla Inox 316L'
      ..tipoRegistro = SubmissionTipoRegistro.manutencao
      ..dataInclusao = DateTime.utc(2026, 12, 18, 11, 20)
      ..hashAssinatura = '9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08'
      ..pdfPath = caminhoXhtmlPadrao
      ..epubPath = caminhoXhtmlPadrao
      ..protobufPath = caminhoXhtmlPadrao
      ..enviadoNuvem = false
      ..status = SubmissionStatus.gerado,
  );
}

/// Constrói a casca de captura fiel ao `FixalogApp`, conectada ao [ProviderContainer]
/// (para reatividade real de `idiomaAtivoProvider` e `bancoDadosLocalProvider`) e a
/// `TranslationProvider`, sem faixa vermelha `DEBUG`.
Widget construirAppCapturaFixalog({
  required ProviderContainer container,
  required ValueNotifier<Widget> telaAtualNotifier,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? _) {
        final localeAtivo = ref.watch(idiomaAtivoProvider);
        return TranslationProvider(
          child: MaterialApp(
            title: 'Fixalog Captura Lojas',
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.dark,
            locale: localeAtivo,
            supportedLocales: ResolvedorIdioma.localesSuportados,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            darkTheme: _construirTemaEscuroFielFixalog(),
            home: ValueListenableBuilder<Widget>(
              valueListenable: telaAtualNotifier,
              builder: (_, Widget tela, _) => tela,
            ),
          ),
        );
      },
    ),
  );
}

/// Executa o ciclo completo de captura nos 9 idiomas e 5 telas periciais do Fixalog.
Future<void> executarCapturaScreenshotsLojasFixalog({
  ConfiguracaoSmokeCi? configOverride,
  BancoDadosLocal? bancoOverride,
  Directory? dirTempOverride,
  Widget Function(BuildContext context, String caminhoXhtml, VoidCallback aoConcluir)?
      webViewBuilderOverride,
  Future<void> Function()? aguardarQuadrosOverride,
  FutureOr<void> Function(Widget app)? montadorAppOverride,
  Future<T> Function<T>(Future<T> Function() acao)? executarRedeOverride,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  ResolvedorIdioma.garantirPluralResolverRegistrado();

  Future<T> executarRede<T>(Future<T> Function() acao) =>
      executarRedeOverride != null ? executarRedeOverride<T>(acao) : acao();

  final config = configOverride ?? await ConfiguracaoSmokeCi.exigirDoCanalNativo();
  final dirTemp = dirTempOverride ?? await getTemporaryDirectory();
  final banco = bancoOverride ?? await BancoDadosLocal.abrirEmArquivo(dirTemp.path);
  final fecharBanco = bancoOverride == null;
  final aguardarQuadros = aguardarQuadrosOverride ?? _aguardarQuadrosEstaveisPadrao;
  final FutureOr<void> Function(Widget app) montar =
      montadorAppOverride ?? runApp;

  final yamlManutencao = await executarRede(
    () => rootBundle.loadString('assets/protocols/manutencao.yaml'),
  );
  final yamlRegistroExpresso = await executarRede(
    () => rootBundle.loadString('assets/protocols/registro_expresso.yaml'),
  );

  final xhtmlInicial = await executarRede(
    () => _prepararXhtmlRealLocalizado(
      dirTemp,
      const Locale('pt', 'BR'),
      yamlManutencao,
    ),
  );
  await executarRede(() => _semearHistoricoDemonstracao(banco, xhtmlInicial.path));

  final container = ProviderContainer(
    overrides: [
      bancoDadosLocalProvider.overrideWithValue(banco),
    ],
  );
  final telaAtualNotifier = ValueNotifier<Widget>(
    const Scaffold(body: NewProtocolScreen()),
  );

  await montar(
    construirAppCapturaFixalog(
      container: container,
      telaAtualNotifier: telaAtualNotifier,
    ),
  );

  final cliente = http.Client();
  final cabecalhos = <String, String>{
    'X-Captura-Token': config.token,
    'Content-Type': 'application/json',
  };

  try {
    await aguardarQuadros();
    final respRoteiro = await executarRede(
      () => cliente.get(
        config.uriBase.replace(path: '/__captura__/roteiro.json'),
        headers: cabecalhos,
      ),
    );
    if (respRoteiro.statusCode != 200) {
      throw StateError('Falha ao obter roteiro (${respRoteiro.statusCode}).');
    }

    final roteiro = jsonDecode(respRoteiro.body) as Map<String, dynamic>;
    final idiomas = (roteiro['idiomas'] as List<dynamic>).cast<String>();
    final telas = (roteiro['telas'] as List<dynamic>).cast<String>();

    for (final bcp47 in idiomas) {
      container.read(idiomaAtivoProvider.notifier).selecionarIdioma(bcp47);
      final localeAtivo = container.read(idiomaAtivoProvider);
      ResolvedorIdioma.sincronizarLocaleSlang(localeAtivo);
      await aguardarQuadros();

      for (final telaId in telas) {
        Completer<void>? completerWebView;
        switch (telaId) {
          case 'selecao_protocolo':
            telaAtualNotifier.value = Scaffold(
              key: ValueKey<String>('$bcp47-$telaId'),
              body: const NewProtocolScreen(),
            );
          case 'wizard_vistoria':
            telaAtualNotifier.value = WizardScreen(
              key: ValueKey<String>('$bcp47-$telaId'),
              initialYaml: yamlManutencao,
            );
          case 'registro_midia_gps':
            telaAtualNotifier.value = WizardScreen(
              key: ValueKey<String>('$bcp47-$telaId'),
              initialYaml: yamlRegistroExpresso,
            );
          case 'laudo_epub_assinado':
            final xhtml = await executarRede(
              () => _prepararXhtmlRealLocalizado(
                dirTemp,
                localeAtivo,
                yamlManutencao,
              ),
            );
            final completer = Completer<void>();
            completerWebView = completer;
            void concluirCarga() {
              if (!completer.isCompleted) completer.complete();
            }
            telaAtualNotifier.value = VisualizadorRelatorioScreen(
              key: ValueKey<String>('$bcp47-$telaId'),
              caminhoXhtml: xhtml.path,
              titulo: 'Fixalog EPUB 3',
              webViewBuilder: (BuildContext ctx, String caminho) {
                if (webViewBuilderOverride != null) {
                  return webViewBuilderOverride(ctx, caminho, concluirCarga);
                }
                final controller = WebViewController()
                  ..setJavaScriptMode(JavaScriptMode.unrestricted)
                  ..setNavigationDelegate(
                    NavigationDelegate(onPageFinished: (_) => concluirCarga()),
                  )
                  ..loadFile(caminho);
                return WebViewWidget(controller: controller);
              },
            );
          case 'historico_offline':
            await executarRede(() => _limparRascunhosCaptura(banco));
            telaAtualNotifier.value = Scaffold(
              key: ValueKey<String>('$bcp47-$telaId'),
              body: const HistoryScreen(),
            );
        }

        await aguardarQuadros();
        if (completerWebView != null) {
          await completerWebView.future.timeout(const Duration(seconds: 20));
          await aguardarQuadros();
        }

        final respTela = await executarRede(
          () => cliente.post(
            config.uriBase.replace(
              path: '/__captura__/tela-pronta',
              queryParameters: <String, String>{'locale': bcp47, 'tela': telaId},
            ),
            headers: cabecalhos,
          ),
        );
        if (respTela.statusCode != 200) {
          throw StateError(
            'Orquestrador rejeitou $bcp47/$telaId (${respTela.statusCode}).',
          );
        }
      }
    }

    await executarRede(
      () => cliente.post(
        config.uriBase.replace(path: '/__captura__/concluido'),
        headers: cabecalhos,
        body: jsonEncode(<String, Object>{'sucesso': true}),
      ),
    );
  } catch (e, stack) {
    await executarRede(
      () => cliente.post(
        config.uriBase.replace(path: '/__captura__/concluido'),
        headers: cabecalhos,
        body: jsonEncode(<String, Object>{'sucesso': false, 'erro': '$e\n$stack'}),
      ),
    );
    rethrow;
  } finally {
    cliente.close();
    telaAtualNotifier.dispose();
    container.dispose();
    if (fecharBanco) {
      await banco.fechar();
    }
  }
}
