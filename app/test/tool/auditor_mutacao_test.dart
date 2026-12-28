// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../../tool/auditor_mutacao.dart';

void main() {
  group('Auditor de Mutation Testing (Fixalog)', () {
    test(
      'gera mutantes semânticos em linhas executáveis ignorando comentários, imports e debugPrint',
      () {
        const codigo = '''
// SPDX-License-Identifier: MPL-2.0
/* comentario em bloco a == b */
import 'dart:io';

bool validar(int x, bool ativo) {
  debugPrint('debug \${x == 1}');
  if (!ativo) {
    return false;
  }
  if (x >= 10 && x <= 20 && x != 15 && x == 12) {
    return true;
  }
  return false;
}
''';
        final mutantes = gerarMutantesCodigoDart(codigo);
        expect(mutantes.length, greaterThanOrEqualTo(7));
        expect(mutantes.every((m) => m.linha >= 7), isTrue);
        expect(gerarMutantesCodigoDart(codigo, limiteMutantes: 2).length, 2);
      },
    );

    test(
      'resolverAlvosModificados mapeia app/lib para test espelhado 1:1 ignorando gerados e deduplicando críticos',
      () {
        final existentes = <String>{
          'test/core/services/crypto_service_test.dart',
          'test/core/services/xml_dsig_signer_test.dart',
          'test/core/services/protocol_parser_test.dart',
        };
        final alvos = resolverAlvosModificadosDart(
          <String>[
            'app/lib/core/services/crypto_service.dart',
            'app/lib/core/services/xml_dsig_signer.dart',
            'lib/core/services/protocol_parser.dart',
            'app/lib/core/constantes/versao_legal.g.dart',
            'app/lib/core/models/proto/registro.pb.dart',
            'app/test/core/services/xml_dsig_signer_test.dart',
            'README.md',
          ],
          existeArquivo: existentes.contains,
        );

        expect(
          alvos.map((a) => a.arquivoFonte).toList(),
          equals(<String>[
            'lib/core/services/xml_dsig_signer.dart',
            'lib/core/services/protocol_parser.dart',
          ]),
        );
      },
    );

    test(
      'avaliarAlvoEmDisco restaura sempre o arquivo original após executar mutantes',
      () async {
        final dirTemp = Directory.systemTemp.createTempSync('fixalog_mut_');
        addTearDown(() => dirTemp.deleteSync(recursive: true));

        final arqFonte = File('${dirTemp.path}/lib/exemplo.dart')
          ..createSync(recursive: true);
        const original =
            'bool ativo(int x) {\n  if (x == 1) return true;\n  return false;\n}\n';
        arqFonte.writeAsStringSync(original);

        final resultado = await avaliarAlvoEmDisco(
          alvo: const AlvoMutacaoDart(
            arquivoFonte: 'lib/exemplo.dart',
            arquivoTeste: 'test/exemplo_test.dart',
          ),
          raizApp: dirTemp.path,
          executarTeste: (arquivoTeste) async {
            expect(arquivoTeste, 'test/exemplo_test.dart');
            return arqFonte.readAsStringSync().contains('x != 1');
          },
        );

        expect(arqFonte.readAsStringSync(), equals(original));
        expect(resultado.totalMutantes, 2);
        expect(resultado.eliminados, 1);
        expect(resultado.scorePercentual, 50.0);
      },
    );

    test(
      'CLI retorna 0 ao atingir limiar, 1 abaixo do limiar e combina críticos com --base-sha',
      () async {
        expect(kAlvosMutacaoCriticosFixalog.length, 6);
        final saidas = <String>[];
        final avaliados = <String>[];

        final codigoOk = await executarCliAuditorMutacaoDart(
          <String>['--min-score', '80', '--base-sha', 'abc1234'],
          existeArquivo: (caminho) =>
              caminho == 'test/core/services/xml_dsig_signer_test.dart',
          listarArquivosModificadosGit: (sha) async {
            expect(sha, 'abc1234');
            return <String>['app/lib/core/services/xml_dsig_signer.dart'];
          },
          avaliarAlvo: (alvo) async {
            avaliados.add(alvo.arquivoFonte);
            return ResultadoMutacaoAlvoDart(
              arquivoFonte: alvo.arquivoFonte,
              totalMutantes: 10,
              eliminados: 9,
              sobreviventes: const <MutanteCodigoDart>[],
              scorePercentual: 90.0,
            );
          },
          imprimir: saidas.add,
        );
        expect(codigoOk, 0);
        expect(avaliados.length, kAlvosMutacaoCriticosFixalog.length + 1);
        expect(saidas.join('\n'), contains('APROVADO'));

        final codigoFalha = await executarCliAuditorMutacaoDart(
          <String>['--min-score', '80', '--alvo', 'crypto_service'],
          avaliarAlvo: (alvo) async => ResultadoMutacaoAlvoDart(
            arquivoFonte: alvo.arquivoFonte,
            totalMutantes: 10,
            eliminados: 6,
            sobreviventes: const <MutanteCodigoDart>[
              MutanteCodigoDart(
                id: 'L5:igualdade:1',
                linha: 5,
                operador: 'igualdade',
                original: 'a == b',
                mutado: 'a != b',
                codigoMutado: '',
              ),
            ],
            scorePercentual: 60.0,
          ),
          imprimir: saidas.add,
        );
        expect(codigoFalha, 1);
        expect(saidas.join('\n'), contains('REPROVADO'));
      },
    );
  });
}
