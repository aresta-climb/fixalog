// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';

import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/release_tools/validador_lojas_e_release_notes.dart';

String _gerarFichaFixalogValida(
  MetadadosIdiomaAresta idioma, {
  String? tituloPlay,
  String? descricaoCurtaPlay,
  String? nomeIos,
  String? subtituloIos,
  String? palavrasChaveIos,
  String? textoPromocionalIos,
  String? urlPrivacidade,
  bool incluirSpdx = true,
}) {
  final prefixo = idioma.prefixoWeb;
  final cabecalho = incluirSpdx
      ? '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n'
            '# SPDX-License-Identifier: MPL-2.0\n\n'
      : '';
  return '''${cabecalho}idioma: "${idioma.codigoBcp47}"
google_play:
  titulo: "${tituloPlay ?? 'Fixalog'}"
  descricao_curta: "${descricaoCurtaPlay ?? 'Vistoria técnica e laudos EPUB 3 assinados offline.'}"
  descricao_completa: "Aplicativo pericial para inventário e vistoria técnica de proteções em escalada."
app_store:
  nome: "${nomeIos ?? 'Fixalog'}"
  subtitulo: "${subtituloIos ?? 'Vistoria técnica em escalada'}"
  palavras_chave: "${palavrasChaveIos ?? 'escalada,vistoria,protecao,epub,laudo'}"
  texto_promocional: "${textoPromocionalIos ?? 'Gere laudos EPUB 3 assinados com validade técnica offline.'}"
  descricao: "Aplicativo pericial para inventário e vistoria técnica de proteções em escalada."
urls:
  privacidade: "${urlPrivacidade ?? 'https://arestaclimb.com$prefixo/politica-de-privacidade-fixalog'}"
  suporte: "https://arestaclimb.com$prefixo/contato"
  marketing: "https://fixalog.app"
''';
}

String _gerarRoteiroFixalogValido({
  Set<String> omitirIdiomas = const <String>{},
  int larguraPlay = 1080,
  String? tituloOverridePt,
}) {
  final b = StringBuffer()
    ..writeln('# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors')
    ..writeln('# SPDX-License-Identifier: MPL-2.0')
    ..writeln()
    ..writeln('resolucoes:')
    ..writeln('  google_play:')
    ..writeln('    largura: $larguraPlay')
    ..writeln('    altura: 1920')
    ..writeln('  app_store_iphone_69:')
    ..writeln('    largura: 1320')
    ..writeln('    altura: 2868')
    ..writeln('telas:');

  const telas = <String>[
    'selecao_protocolo',
    'wizard_vistoria',
    'registro_midia_gps',
    'laudo_epub_assinado',
    'historico_offline',
  ];
  for (final tela in telas) {
    b.writeln('  - id: "$tela"');
    b.writeln('    rota_chave: "/$tela"');
    b.writeln('    dispositivo_alvo: "pixel_6"');
    b.writeln('    tema: "dark"');
    b.writeln('    legendas:');
    for (final idioma in catalogoIdiomasOficiaisAresta) {
      if (omitirIdiomas.contains(idioma.codigoBcp47)) continue;
      final titulo = (idioma.codigoBcp47 == 'pt-BR' && tituloOverridePt != null)
          ? tituloOverridePt
          : 'Titulo $tela (${idioma.codigoBcp47})';
      b.writeln('      ${idioma.codigoBcp47}:');
      b.writeln('        titulo: "$titulo"');
    }
  }
  return b.toString();
}

Directory _criarLojasFixalogValidas(Directory baseTemp) {
  final dirMetadados = Directory('${baseTemp.path}/lojas/metadados');
  final dirFichas = Directory('${dirMetadados.path}/fichas')
    ..createSync(recursive: true);
  final dirShots = Directory('${dirMetadados.path}/screenshots')
    ..createSync(recursive: true);

  for (final idioma in catalogoIdiomasOficiaisAresta) {
    File('${dirFichas.path}/${idioma.codigoBcp47}.yaml')
        .writeAsStringSync(_gerarFichaFixalogValida(idioma));
  }
  File('${dirShots.path}/roteiro.yaml')
      .writeAsStringSync(_gerarRoteiroFixalogValido());
  return dirMetadados;
}

Map<String, String> _criarNotasValidas9Idiomas({
  Map<String, String> overrides = const <String, String>{},
}) {
  return <String, String>{
    for (final idioma in catalogoIdiomasOficiaisAresta)
      idioma.codigoBcp47:
          overrides[idioma.codigoBcp47] ??
          'Melhorias de estabilidade (${idioma.nomeAutonimo}).',
  };
}

void main() {
  late Directory dirTemp;

  setUp(() {
    dirTemp = Directory.systemTemp.createTempSync('fixalog_validador_lojas_');
  });

  tearDown(() {
    if (dirTemp.existsSync()) {
      dirTemp.deleteSync(recursive: true);
    }
  });

  group('Validação de Notas JSON Estrito (9 Idiomas) e Contagem Unicode', () {
    test('contarCaracteresLoja normaliza CRLF para LF e conta code points Unicode', () {
      expect(contarCaracteresLoja('a\r\nb'), equals(3));
      expect(contarCaracteresLoja('🧗' * 500), equals(500));
    });

    test('aprova JSON estrito nos 9 idiomas oficiais e rejeita texto plano, chaves inválidas ou > 500 chars', () {
      final ok = validarNotasLancamentoJson(jsonEncode(_criarNotasValidas9Idiomas()));
      expect(ok.valido, isTrue, reason: ok.erros.join('\n'));
      expect(ok.notasPorBcp47.length, equals(9));

      expect(validarNotasLancamentoJson('').valido, isFalse);
      expect(validarNotasLancamentoJson('Texto solto').valido, isFalse);
      expect(validarNotasLancamentoJson('[]').valido, isFalse);

      final semJa = _criarNotasValidas9Idiomas()..remove('ja');
      expect(validarNotasLancamentoJson(jsonEncode(semJa)).erros.join('\n'), contains('ja'));

      final comExtra = _criarNotasValidas9Idiomas()..['pt-PT'] = 'Extra';
      expect(validarNotasLancamentoJson(jsonEncode(comExtra)).erros.join('\n'), contains('pt-PT'));

      final naoString = <String, Object>{..._criarNotasValidas9Idiomas(), 'ar': 123};
      expect(validarNotasLancamentoJson(jsonEncode(naoString)).erros.join('\n'), contains('ar'));

      final vazio = _criarNotasValidas9Idiomas(overrides: const <String, String>{'de': '   '});
      expect(validarNotasLancamentoJson(jsonEncode(vazio)).erros.join('\n'), contains('de'));

      final grande = _criarNotasValidas9Idiomas(overrides: <String, String>{'en': 'x' * 501});
      expect(validarNotasLancamentoJson(jsonEncode(grande)).erros.join('\n'), contains('501'));
    });
  });

  group('Validação das Fichas Fixalog e Roteiro de Screenshots', () {
    test('aprova estrutura válida e rejeita PNG binário sob lojas/, limites excedidos e URLs erradas', () {
      final dirMetadados = _criarLojasFixalogValidas(dirTemp);
      final resOk = validarFichasLojas(dirMetadados);
      expect(resOk.valido, isTrue, reason: resOk.erros.join('\n'));

      File('${dirMetadados.path}/screenshots/proibido.png')
          .writeAsBytesSync(const <int>[0x89, 0x50, 0x4E, 0x47]);
      final resPng = validarFichasLojas(dirMetadados);
      expect(resPng.valido, isFalse);
      expect(resPng.erros.join('\n'), contains('proibido.png'));
      File('${dirMetadados.path}/screenshots/proibido.png').deleteSync();

      final en = catalogoIdiomasOficiaisAresta.firstWhere((i) => i.codigoBcp47 == 'en');
      File('${dirMetadados.path}/fichas/en.yaml').writeAsStringSync(
        _gerarFichaFixalogValida(
          en,
          tituloPlay: 'T' * 31,
          descricaoCurtaPlay: 'C' * 81,
          nomeIos: 'N' * 31,
          subtituloIos: 'S' * 31,
          palavrasChaveIos: 'a,,b',
          textoPromocionalIos: 'P' * 171,
          urlPrivacidade: 'https://arestaclimb.com/en/politica-de-privacidade',
          incluirSpdx: false,
        ),
      );
      File('${dirMetadados.path}/fichas/ja.yaml').deleteSync();
      File('${dirMetadados.path}/fichas/ru.yaml').writeAsStringSync('idioma: ru\n');
      File('${dirMetadados.path}/screenshots/roteiro.yaml').writeAsStringSync(
        _gerarRoteiroFixalogValido(
          omitirIdiomas: const <String>{'ar'},
          larguraPlay: 720,
          tituloOverridePt: 'A' * 46,
        ),
      );

      final resErros = validarFichasLojas(dirMetadados);
      final msg = resErros.erros.join('\n');
      expect(resErros.valido, isFalse);
      expect(msg, contains('ja.yaml'));
      expect(msg, contains('ru.yaml'));
      expect(msg, contains('SPDX'));
      expect(msg, contains('google_play.titulo'));
      expect(msg, contains('urls.privacidade'));
      expect(msg, contains('1080'));
      expect(msg, contains('ar'));
      expect(msg, contains('45'));
    });

    test('gerar-metadados-lojas gera listings.json e árvore deliver SEM release_notes.txt (proteção 1ª versão HTTP 409)', () async {
      final dirMetadados = _criarLojasFixalogValidas(dirTemp);
      final dirSaida = Directory('${dirTemp.path}/saida_lojas');
      final out = StringBuffer();
      final err = StringBuffer();

      final rc = await executarCliValidadorLojas(
        <String>[
          'gerar-metadados-lojas',
          '--dir-metadados',
          dirMetadados.path,
          '--saida-dir',
          dirSaida.path,
        ],
        saida: out,
        erro: err,
      );
      expect(rc, equals(0), reason: err.toString());

      final listings = jsonDecode(
        File('${dirSaida.path}/google_play/listings.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(listings.length, equals(9));

      for (final idioma in catalogoIdiomasOficiaisAresta) {
        final baseIos = '${dirSaida.path}/app_store/metadata/${idioma.localeAppStore}';
        expect(
          File('$baseIos/privacy_url.txt').readAsStringSync().trim(),
          equals('https://arestaclimb.com${idioma.prefixoWeb}/politica-de-privacidade-fixalog'),
        );
        expect(
          File('$baseIos/marketing_url.txt').readAsStringSync().trim(),
          equals('https://fixalog.app'),
        );
        expect(
          File('$baseIos/release_notes.txt').existsSync(),
          isFalse,
          reason: 'Árvore deliver não deve emitir release_notes.txt para evitar HTTP 409 na 1ª versão.',
        );
      }
    });

    test('gerar-whatsnew e gerar-notas-ios geram todos os 9 locales + JSON androidpublisher v3 e CLI trata erros', () async {
      final dirWhatsnew = Directory('${dirTemp.path}/whatsnew');
      final arqPlayJson = File('${dirTemp.path}/release_notes_androidpublisher.json');
      final arqIosJson = File('${dirTemp.path}/notas_ios.json');
      final env = <String, String>{
        'NOTAS_LANCAMENTO': jsonEncode(_criarNotasValidas9Idiomas()),
      };

      expect(
        await executarCliValidadorLojas(
          <String>[
            'gerar-whatsnew',
            '--json-env',
            'NOTAS_LANCAMENTO',
            '--saida-dir',
            dirWhatsnew.path,
            '--saida-androidpublisher-json',
            arqPlayJson.path,
          ],
          ambiente: env,
          saida: StringBuffer(),
          erro: StringBuffer(),
        ),
        equals(0),
      );
      final listaPlay = jsonDecode(arqPlayJson.readAsStringSync()) as List<dynamic>;
      expect(listaPlay.length, equals(9));
      for (final idioma in catalogoIdiomasOficiaisAresta) {
        expect(
          File('${dirWhatsnew.path}/whatsnew-${idioma.localeGooglePlay}').existsSync(),
          isTrue,
        );
      }

      expect(
        await executarCliValidadorLojas(
          <String>[
            'gerar-notas-ios',
            '--json-env',
            'NOTAS_LANCAMENTO',
            '--saida-json',
            arqIosJson.path,
          ],
          ambiente: env,
          saida: StringBuffer(),
          erro: StringBuffer(),
        ),
        equals(0),
      );
      final mapaIos = jsonDecode(arqIosJson.readAsStringSync()) as Map<String, dynamic>;
      expect(mapaIos.length, equals(10));
      expect(mapaIos['default'], equals(mapaIos['pt-BR']));
      expect(mapaIos['ar-SA'], isNotNull);

      expect(await executarCliValidadorLojas(const <String>[], erro: StringBuffer()), equals(2));
      expect(await executarCliValidadorLojas(const <String>['invalido'], erro: StringBuffer()), equals(2));
      expect(
        await executarCliValidadorLojas(
          const <String>['validar-notas', '--json', 'invalido'],
          erro: StringBuffer(),
        ),
        equals(1),
      );
      expect(
        await executarCliValidadorLojas(
          const <String>['validar-notas'],
          erro: StringBuffer(),
        ),
        equals(2),
      );
      expect(
        await executarCliValidadorLojas(
          const <String>['validar-notas', '--json-env', 'NOTAS_LANCAMENTO'],
          ambiente: env,
          saida: StringBuffer(),
          erro: StringBuffer(),
        ),
        equals(0),
      );

      // Cobertura dos ramos de erro e argumentos ausentes em todos os subcomandos CLI.
      final dirMetadadosOk = _criarLojasFixalogValidas(dirTemp);
      expect(
        await executarCliValidadorLojas(
          <String>['validar-fichas', '--dir-metadados', dirMetadadosOk.path],
          saida: StringBuffer(),
          erro: StringBuffer(),
        ),
        equals(0),
      );
      expect(
        await executarCliValidadorLojas(const <String>['validar-fichas'], erro: StringBuffer()),
        equals(2),
      );
      expect(
        await executarCliValidadorLojas(
          <String>['validar-fichas', '--dir-metadados', '${dirTemp.path}/inexistente'],
          erro: StringBuffer(),
        ),
        equals(1),
      );
      expect(
        await executarCliValidadorLojas(const <String>['gerar-whatsnew'], erro: StringBuffer()),
        equals(2),
      );
      expect(
        await executarCliValidadorLojas(
          <String>['gerar-whatsnew', '--json', 'invalido', '--saida-dir', dirWhatsnew.path],
          erro: StringBuffer(),
        ),
        equals(1),
      );
      expect(
        await executarCliValidadorLojas(const <String>['gerar-notas-ios'], erro: StringBuffer()),
        equals(2),
      );
      expect(
        await executarCliValidadorLojas(
          <String>['gerar-notas-ios', '--json', 'invalido', '--saida-json', arqIosJson.path],
          erro: StringBuffer(),
        ),
        equals(1),
      );
      expect(
        await executarCliValidadorLojas(const <String>['gerar-metadados-lojas'], erro: StringBuffer()),
        equals(2),
      );
      expect(
        await executarCliValidadorLojas(
          <String>[
            'gerar-metadados-lojas',
            '--dir-metadados',
            '${dirTemp.path}/inexistente',
            '--saida-dir',
            '${dirTemp.path}/out_err',
          ],
          erro: StringBuffer(),
        ),
        equals(1),
      );
      expect(
        () => gerarMetadadosLojas(
          validacao: const ResultadoValidacaoFichasLojas(
            fichasPorBcp47: <String, FichaLojaIdioma>{},
            roteiro: null,
            erros: <String>['invalido'],
          ),
          dirSaida: Directory('${dirTemp.path}/out_fail'),
        ),
        throwsA(isA<StateError>()),
      );

      // Cobertura dos ramos de estrutura corrompida em fichas/ e roteiro.yaml.
      final dirVazio = Directory('${dirTemp.path}/lojas_vazio')..createSync(recursive: true);
      final resVazio = validarFichasLojas(dirVazio);
      expect(resVazio.erros.join('\n'), contains('fichas/'));
      expect(resVazio.erros.join('\n'), contains('roteiro.yaml'));

      final dirCorrompido = _criarLojasFixalogValidas(
        Directory('${dirTemp.path}/corrompido')..createSync(recursive: true),
      );
      File('${dirCorrompido.path}/fichas/pt-BR.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n'
        '# SPDX-License-Identifier: MPL-2.0\n'
        ':::yaml_invalido:::\n  [\n',
      );
      File('${dirCorrompido.path}/fichas/en.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n'
        '# SPDX-License-Identifier: MPL-2.0\n'
        '- lista_raiz\n',
      );
      File('${dirCorrompido.path}/fichas/es.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n'
        '# SPDX-License-Identifier: MPL-2.0\n'
        'idioma: "fr"\n',
      );
      File('${dirCorrompido.path}/fichas/fr.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n'
        '# SPDX-License-Identifier: MPL-2.0\n'
        'idioma: "fr"\n'
        'google_play:\n  titulo: ""\n  descricao_curta: 123\n  descricao_completa: "ok"\n'
        'app_store:\n  nome: "Fixalog"\n  subtitulo: "ok"\n  palavras_chave: "a"\n  texto_promocional: "ok"\n  descricao: "ok"\n'
        'urls:\n  privacidade: "https://arestaclimb.com/fr/politica-de-privacidade-fixalog"\n  suporte: "https://errado"\n  marketing: "https://errado"\n',
      );
      File('${dirCorrompido.path}/screenshots/roteiro.yaml').writeAsStringSync(
        'resolucoes: {}\ntelas: []\n',
      );
      final resCorrompido = validarFichasLojas(dirCorrompido);
      expect(resCorrompido.valido, isFalse);

      // Roteiro com mapa inválido, tela não-mapa, tela duplicada e legenda desconhecida.
      File('${dirCorrompido.path}/screenshots/roteiro.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n'
        '# SPDX-License-Identifier: MPL-2.0\n'
        'resolucoes:\n  google_play:\n    largura: 1080\n    altura: 1920\n  app_store_iphone_69:\n    largura: 1320\n    altura: 2868\n'
        'telas:\n'
        '  - "nao_mapa"\n'
        '  - id: ""\n    rota_chave: ""\n    dispositivo_alvo: ""\n    tema: "sepia"\n'
        '  - id: "dup"\n    rota_chave: "/a"\n    dispositivo_alvo: "p"\n    tema: "dark"\n    legendas:\n      zz:\n        titulo: "x"\n'
        '  - id: "dup"\n    rota_chave: "/b"\n    dispositivo_alvo: "p"\n    tema: "light"\n    legendas: {}\n'
        '  - id: "t5"\n    rota_chave: "/c"\n    dispositivo_alvo: "p"\n    tema: "dark"\n    legendas: {}\n',
      );
      expect(validarFichasLojas(dirCorrompido).valido, isFalse);

      File('${dirCorrompido.path}/screenshots/roteiro.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n# SPDX-License-Identifier: MPL-2.0\n- lista\n',
      );
      expect(validarFichasLojas(dirCorrompido).valido, isFalse);

      File('${dirCorrompido.path}/screenshots/roteiro.yaml').writeAsStringSync(
        '# SPDX-FileCopyrightText: Copyright (C) 2026 Fixalog Contributors\n# SPDX-License-Identifier: MPL-2.0\n:::invalido\n[\n',
      );
      expect(validarFichasLojas(dirCorrompido).valido, isFalse);
    });

    test('validador_lojas_e_release_notes.dart compila na Dart VM pura sem depender de dart:ui', () async {
      final saidaDill = '${dirTemp.path}/validador_fixalog.dill';
      final res = await Process.run(
        'dart',
        <String>[
          'compile',
          'kernel',
          'tool/release_tools/validador_lojas_e_release_notes.dart',
          '-o',
          saidaDill,
        ],
        runInShell: Platform.isWindows,
      );
      expect(res.exitCode, equals(0), reason: '${res.stdout}\n${res.stderr}');
    });
  });
}
