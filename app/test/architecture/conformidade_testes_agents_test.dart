// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Remove comentários de linha simples para evitar falsos positivos na análise estática.
String _removerComentariosLinha(String conteudo) {
  return conteudo
      .replaceAll('\r\n', '\n')
      .split('\n')
      .map((linha) => linha.replaceFirst(RegExp(r'//.*$'), ''))
      .join('\n');
}

/// Lista todos os arquivos `.dart` em `test/` e `integration_test/` excluindo este próprio auditor.
List<File> _listarArquivosDartTeste() {
  final arquivos = <File>[];
  for (final nomeDir in const ['test', 'integration_test']) {
    final dir = Directory(nomeDir);
    if (!dir.existsSync()) continue;
    for (final entidade in dir.listSync(recursive: true)) {
      if (entidade is! File) continue;
      final caminho = entidade.path.replaceAll(r'\', '/');
      if (!caminho.endsWith('.dart')) continue;
      if (caminho.endsWith('conformidade_testes_agents_test.dart')) continue;
      arquivos.add(entidade);
    }
  }
  return arquivos;
}

void main() {
  group('Conformidade Arquitetural dos Testes com o AGENTS.md', () {
    test(
      'pubspec.yaml e pubspec.lock não devem declarar ou resolver mocktail ou mockito',
      () {
        final pubspec = File('pubspec.yaml').readAsStringSync();
        final lock = File('pubspec.lock').readAsStringSync();

        final padraoDependenciaProibida = RegExp(
          r'^\s*(?:mocktail|mockito)\s*:',
          multiLine: true,
        );

        expect(
          padraoDependenciaProibida.hasMatch(pubspec),
          isFalse,
          reason:
              'Violação do Princípio V (AGENTS.md): remova mocktail/mockito de app/pubspec.yaml.',
        );
        expect(
          padraoDependenciaProibida.hasMatch(lock),
          isFalse,
          reason:
              'Violação do Princípio V (AGENTS.md): execute flutter pub get para remover mocktail/mockito de app/pubspec.lock.',
        );
      },
    );

    test(
      'nenhum teste em test/ ou integration_test/ deve importar mocktail/mockito ou declarar extends/with Mock',
      () {
        final padraoImportProibido = RegExp(
          r'''import\s+['"]package:(?:mocktail|mockito)/''',
        );
        final padraoMockProibido = RegExp(r'\b(?:extends|with)\s+Mock\b');

        final violacoes = <String>[];
        for (final arquivo in _listarArquivosDartTeste()) {
          final caminho = arquivo.path.replaceAll(r'\', '/');
          final codigo = _removerComentariosLinha(arquivo.readAsStringSync());
          if (padraoImportProibido.hasMatch(codigo)) {
            violacoes.add('$caminho -> import proibido de mocktail/mockito');
          }
          if (padraoMockProibido.hasMatch(codigo)) {
            violacoes.add('$caminho -> declaração proibida de extends/with Mock');
          }
        }

        expect(
          violacoes,
          isEmpty,
          reason:
              'Violação do Princípio V (AGENTS.md): uso proibido de mocks dinâmicos encontrado:\n'
              '${violacoes.map((v) => '  - $v').join('\n')}',
        );
      },
    );

    test(
      'nenhum arquivo em test/ ou integration_test/ deve usar noSuchMethod, extends Fake ou http/testing.dart (MockClient)',
      () {
        final padraoNoSuchMethod = RegExp(r'\bnoSuchMethod\s*\(');
        final padraoExtendsFake = RegExp(r'\bextends\s+Fake\b');
        final padraoHttpMock = RegExp(
          r'''package:http/testing\.dart|\bMockClient\b''',
        );

        final violacoes = <String>[];
        for (final arquivo in _listarArquivosDartTeste()) {
          final caminho = arquivo.path.replaceAll(r'\', '/');
          final codigo = _removerComentariosLinha(arquivo.readAsStringSync());
          if (padraoNoSuchMethod.hasMatch(codigo)) {
            violacoes.add('$caminho -> uso proibido de noSuchMethod');
          }
          if (padraoExtendsFake.hasMatch(codigo)) {
            violacoes.add('$caminho -> herança proibida extends Fake');
          }
          if (padraoHttpMock.hasMatch(codigo)) {
            violacoes.add(
              '$caminho -> uso proibido de package:http/testing.dart / MockClient (use HttpServer loopback)',
            );
          }
        }

        expect(
          violacoes,
          isEmpty,
          reason:
              'Violação do Princípio V (AGENTS.md): proxies mágicos ou MockClient encontrados:\n'
              '${violacoes.map((v) => '  - $v').join('\n')}',
        );
      },
    );

    test(
      'nenhum arquivo *_test.dart deve conter testes pulados via skip:',
      () {
        final padraoSkip = RegExp(
          r'''(?:,\s*|\(\s*)skip\s*:\s*(?:true|['"])''',
        );
        final violacoes = <String>[];

        for (final arquivo in _listarArquivosDartTeste()) {
          final caminho = arquivo.path.replaceAll(r'\', '/');
          if (!caminho.endsWith('_test.dart')) continue;
          final codigo = _removerComentariosLinha(arquivo.readAsStringSync());
          if (padraoSkip.hasMatch(codigo)) {
            violacoes.add(caminho);
          }
        }

        expect(
          violacoes,
          isEmpty,
          reason:
              'Violação dos Princípios III e IV (AGENTS.md): testes pulados com skip: mascaram cobertura:\n'
              '${violacoes.map((v) => '  - $v').join('\n')}',
        );
      },
    );

    test(
      'todo arquivo *_fake.dart deve residir exclusivamente em test/fakes/ e possuir arquivo espelho *_fake_test.dart',
      () {
        final testDir = Directory('test');
        expect(testDir.existsSync(), isTrue);

        final violacoes = <String>[];
        for (final entidade in testDir.listSync(recursive: true)) {
          if (entidade is! File) continue;
          final caminho = entidade.path.replaceAll(r'\', '/');
          if (!caminho.endsWith('_fake.dart')) continue;

          if (!caminho.startsWith('test/fakes/')) {
            violacoes.add(
              '$caminho -> deve residir no diretório canônico test/fakes/',
            );
          }

          final espelho = caminho.replaceFirst(
            RegExp(r'\.dart$'),
            '_test.dart',
          );
          if (!File(espelho).existsSync()) {
            violacoes.add('$caminho -> esperava existir: $espelho');
          }
        }

        expect(
          violacoes,
          isEmpty,
          reason:
              'Violação do Princípio V (AGENTS.md): bibliotecas Fake devem residir em test/fakes/ com testes espelhados:\n'
              '${violacoes.map((v) => '  - $v').join('\n')}',
        );
      },
    );

    test(
      'nenhum arquivo *_test.dart deve declarar classes Fake ad-hoc inline',
      () {
        final padraoClasseFakeInline = RegExp(
          r'^\s*(?:abstract\s+|base\s+|final\s+)?class\s+_?(?:Fake\w+|\w+Fake)\b',
          multiLine: true,
        );
        final violacoes = <String>[];

        for (final arquivo in _listarArquivosDartTeste()) {
          final caminho = arquivo.path.replaceAll(r'\', '/');
          if (!caminho.endsWith('_test.dart')) continue;
          final codigo = _removerComentariosLinha(arquivo.readAsStringSync());
          for (final match in padraoClasseFakeInline.allMatches(codigo)) {
            violacoes.add('$caminho -> ${match.group(0)!.trim()}');
          }
        }

        expect(
          violacoes,
          isEmpty,
          reason:
              'Violação do Princípio V (AGENTS.md): extraia Fakes de fronteira para test/fakes/*_fake.dart (com *_fake_test.dart) ou use implementações reais para código interno:\n'
              '${violacoes.map((v) => '  - $v').join('\n')}',
        );
      },
    );

    test(
      'todo arquivo Dart em tool/ deve possuir arquivo espelho *_test.dart em test/tool/',
      () {
        final toolDir = Directory('tool');
        if (!toolDir.existsSync()) return;

        final ausentes = <String>[];
        for (final entidade in toolDir.listSync(recursive: true)) {
          if (entidade is! File) continue;
          final caminho = entidade.path.replaceAll(r'\', '/');
          if (!caminho.endsWith('.dart')) continue;

          final relativo = caminho.replaceFirst(RegExp(r'^tool/'), '');
          final espelho =
              'test/tool/${relativo.replaceFirst(RegExp(r'\.dart$'), '_test.dart')}';
          if (!File(espelho).existsSync()) {
            ausentes.add('$caminho -> esperava existir: $espelho');
          }
        }

        expect(
          ausentes,
          isEmpty,
          reason:
              'Violação do Princípio III (AGENTS.md): scripts em tool/ devem possuir testes espelhados em test/tool/:\n'
              '${ausentes.map((v) => '  - $v').join('\n')}',
        );
      },
    );

    test(
      'pr-code-validator.yml deve executar flutter test --coverage com gate LCOV e testes Python do verify_signature.py',
      () {
        var workflow = File('../.github/workflows/pr-code-validator.yml');
        if (!workflow.existsSync()) {
          workflow = File('.github/workflows/pr-code-validator.yml');
        }
        expect(
          workflow.existsSync(),
          isTrue,
          reason: 'O workflow .github/workflows/pr-code-validator.yml deve existir.',
        );
        final conteudo = workflow.readAsStringSync();

        expect(conteudo, contains('flutter test --coverage'));
        expect(
          conteudo,
          contains('tool/release_tools/verificar_cobertura_lcov.dart'),
        );
        expect(
          conteudo,
          contains('python -m unittest discover -s tests'),
        );
        expect(
          conteudo,
          contains('actions/setup-python@'),
        );
      },
    );
  });
}
