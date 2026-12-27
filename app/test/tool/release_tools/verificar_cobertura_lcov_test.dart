// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/release_tools/verificar_cobertura_lcov.dart';

void main() {
  late Directory dirTemp;

  setUp(() {
    dirTemp = Directory.systemTemp.createTempSync(
      'teste_verificar_cobertura_lcov_',
    );
  });

  tearDown(() {
    if (dirTemp.existsSync()) {
      dirTemp.deleteSync(recursive: true);
    }
  });

  group('VerificarCoberturaLcov CLI', () {
    test(
      'analisarCoberturaLcov calcula cobertura normalizando caminhos Windows/POSIX e excluindo arquivos gerados',
      () {
        const conteudoLcov = '''
SF:lib\\core\\services\\servico_a.dart
DA:10,1
DA:11,1
DA:12,0
end_of_record
SF:lib/features/home/tela_b.dart
DA:5,3
DA:6,1
end_of_record
SF:lib/core/models/proto/registro.pb.dart
DA:1,0
DA:2,0
end_of_record
SF:lib\\core\\l10n\\generated\\strings_pt.g.dart
DA:1,0
end_of_record
SF:lib/src/rust/api.dart
DA:1,0
end_of_record
''';

        final relatorio = analisarCoberturaLcov(conteudoLcov);

        expect(relatorio.linhasCobertas, equals(4));
        expect(relatorio.linhasTotais, equals(5));
        expect(relatorio.percentual, closeTo(80.0, 0.001));
        expect(relatorio.arquivosAvaliados, hasLength(2));
        expect(relatorio.arquivosExcluidos, equals(3));
        expect(
          relatorio.arquivosAvaliados.first.caminho,
          equals('lib/core/services/servico_a.dart'),
        );
      },
    );

    test(
      'analisarCoberturaLcov ordena arquivos abaixo de 100% pela quantidade decrescente de linhas descobertas',
      () {
        const conteudoLcov = '''
SF:lib/a.dart
DA:1,1
DA:2,0
end_of_record
SF:lib/b.dart
DA:10,0
DA:11,0
DA:12,0
DA:13,1
end_of_record
SF:lib/c.dart
DA:1,1
end_of_record
''';

        final relatorio = analisarCoberturaLcov(conteudoLcov);
        final incompletos = relatorio.arquivosAbaixoDeCemPorCento;

        expect(incompletos, hasLength(2));
        expect(incompletos[0].caminho, equals('lib/b.dart'));
        expect(incompletos[0].linhasDescobertas, equals([10, 11, 12]));
        expect(incompletos[1].caminho, equals('lib/a.dart'));
        expect(incompletos[1].linhasDescobertas, equals([2]));
      },
    );

    test(
      'executarVerificarCoberturaLcov retorna 0 e imprime resumo quando cobertura atinge o mínimo',
      () async {
        final arquivoLcov = File('${dirTemp.path}/lcov.info')
          ..writeAsStringSync('''
SF:lib/a.dart
DA:1,1
DA:2,1
DA:3,1
DA:4,1
DA:5,1
DA:6,1
DA:7,1
DA:8,1
DA:9,1
DA:10,0
end_of_record
''');
        final saida = StringBuffer();
        final erro = StringBuffer();

        final codigo = await executarVerificarCoberturaLcov(
          ['--arquivo', arquivoLcov.path, '--minimo', '90.0'],
          saida: saida,
          erro: erro,
        );

        expect(codigo, equals(0));
        expect(saida.toString(), contains('90.00%'));
        expect(saida.toString(), contains('9/10'));
        expect(erro.toString(), isEmpty);
      },
    );

    test(
      'executarVerificarCoberturaLcov retorna 1 e detalha arquivos descobertos quando cobertura fica abaixo do mínimo',
      () async {
        final arquivoLcov = File('${dirTemp.path}/lcov.info')
          ..writeAsStringSync('''
SF:lib/servico_x.dart
DA:10,1
DA:20,0
DA:30,0
end_of_record
''');
        final saida = StringBuffer();
        final erro = StringBuffer();

        final codigo = await executarVerificarCoberturaLcov(
          [arquivoLcov.path, '--minimo', '97.0'],
          saida: saida,
          erro: erro,
        );

        expect(codigo, equals(1));
        expect(saida.toString(), contains('lib/servico_x.dart'));
        expect(saida.toString(), contains('20, 30'));
        expect(erro.toString(), contains('abaixo do mínimo'));
      },
    );

    test(
      'executarVerificarCoberturaLcov retorna 1 quando o arquivo lcov.info não existe',
      () async {
        final erro = StringBuffer();

        final codigo = await executarVerificarCoberturaLcov(
          ['${dirTemp.path}/inexistente.info'],
          erro: erro,
        );

        expect(codigo, equals(1));
        expect(erro.toString(), contains('Arquivo LCOV não encontrado'));
      },
    );

    test(
      'executarVerificarCoberturaLcov retorna 1 quando o arquivo lcov.info não possui linhas instrumentadas',
      () async {
        final arquivoVazio = File('${dirTemp.path}/vazio.info')
          ..writeAsStringSync('SF:lib/gerado.g.dart\nDA:1,0\nend_of_record\n');
        final erro = StringBuffer();

        final codigo = await executarVerificarCoberturaLcov(
          [arquivoVazio.path],
          erro: erro,
        );

        expect(codigo, equals(1));
        expect(erro.toString(), contains('Nenhuma linha instrumentada'));
      },
    );

    test(
      'executarVerificarCoberturaLcov retorna 1 quando --minimo é inválido ou fora do intervalo 0..100',
      () async {
        final arquivoLcov = File('${dirTemp.path}/lcov.info')
          ..writeAsStringSync('SF:lib/a.dart\nDA:1,1\nend_of_record\n');
        final erroTexto = StringBuffer();
        final erroFaixa = StringBuffer();

        final codigoTexto = await executarVerificarCoberturaLcov(
          [arquivoLcov.path, '--minimo', 'abc'],
          erro: erroTexto,
        );
        final codigoFaixa = await executarVerificarCoberturaLcov(
          [arquivoLcov.path, '--minimo', '105'],
          erro: erroFaixa,
        );

        expect(codigoTexto, equals(1));
        expect(erroTexto.toString(), contains('--minimo'));
        expect(codigoFaixa, equals(1));
        expect(erroFaixa.toString(), contains('--minimo'));
      },
    );

    test(
      'executarVerificarCoberturaLcov respeita --maximo-arquivos-relatorio na exibição de pendências',
      () async {
        final arquivoLcov = File('${dirTemp.path}/lcov.info')
          ..writeAsStringSync('''
SF:lib/maior.dart
DA:1,0
DA:2,0
DA:3,1
end_of_record
SF:lib/menor.dart
DA:1,0
DA:2,1
end_of_record
''');
        final saida = StringBuffer();

        final codigo = await executarVerificarCoberturaLcov(
          [
            arquivoLcov.path,
            '--minimo',
            '40',
            '--maximo-arquivos-relatorio',
            '1',
          ],
          saida: saida,
        );

        expect(codigo, equals(0));
        expect(saida.toString(), contains('lib/maior.dart'));
        expect(saida.toString(), isNot(contains('lib/menor.dart')));
      },
    );
  });
}
