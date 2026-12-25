// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:atualizador_legal/atualizador_versao_legal.dart';

String _sha256Lf(String texto) =>
    sha256.convert(utf8.encode(texto.replaceAll('\r\n', '\n'))).toString();

void main() {
  const termosBase =
      '### TERMOS DE USO - FIXALOG\n\n**7. Vigência:** Estes termos entram em vigor a partir de 24 de Dezembro de 2026.\n';
  const politicaBase =
      '# Política de Privacidade - Fixalog\n\nEsta política entra em vigor a partir de 24 de Dezembro de 2026.\n';

  late Directory diretorioTemporario;
  late String caminhoDocs;
  late String arquivoTermos;
  late String arquivoPolitica;
  late String arquivoSaida;

  setUp(() async {
    diretorioTemporario = await Directory.systemTemp.createTemp('teste_legal_');
    caminhoDocs = '${diretorioTemporario.path}/public/docs';
    await Directory(caminhoDocs).create(recursive: true);

    arquivoTermos = '$caminhoDocs/termos-de-uso-fixalog.md';
    arquivoPolitica = '$caminhoDocs/politica-de-privacidade-fixalog.md';
    arquivoSaida =
        '${diretorioTemporario.path}/lib/core/constantes/versao_legal.g.dart';

    await File(arquivoTermos).writeAsString(termosBase);
    await File(arquivoPolitica).writeAsString(politicaBase);
  });

  tearDown(() async {
    if (await diretorioTemporario.exists()) {
      await diretorioTemporario.delete(recursive: true);
    }
  });

  test(
    'Gera arquivo inicial com kVersaoLegal = 1 e data extraída do Markdown quando saída não existe',
    () async {
      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      final atualizou = await atualizador.verificarEAtualizar();

      expect(atualizou, isTrue);
      expect(File(arquivoSaida).existsSync(), isTrue);

      final conteudo = await File(arquivoSaida).readAsString();
      expect(conteudo, contains('const int kVersaoLegal = 1;'));
      expect(
        conteudo,
        contains("const String kDataUltimaAtualizacaoLegal = '2026-12-24';"),
      );
      expect(conteudo, contains('kHashesLegais'));
      expect(
        conteudo,
        contains("'termos-de-uso-fixalog.md': '${_sha256Lf(termosBase)}'"),
      );
      expect(
        conteudo,
        contains(
          "'politica-de-privacidade-fixalog.md': '${_sha256Lf(politicaBase)}'",
        ),
      );
    },
  );

  test(
    'Retorna false e não altera arquivo quando hashes e data canônica são idênticos',
    () async {
      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      await atualizador.verificarEAtualizar();
      final conteudoPrimeiraExecucao = await File(arquivoSaida).readAsString();

      final atualizouNovamente = await atualizador.verificarEAtualizar();
      expect(atualizouNovamente, isFalse);

      final conteudoSegundaExecucao = await File(arquivoSaida).readAsString();
      expect(conteudoSegundaExecucao, equals(conteudoPrimeiraExecucao));
    },
  );

  test(
    'Incrementa kVersaoLegal e atualiza data ISO quando os termos de uso são modificados',
    () async {
      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      await atualizador.verificarEAtualizar();

      await File(arquivoTermos).writeAsString(
        '### TERMOS ATUALIZADOS\n\n**7. Vigência:** Estes termos entram em vigor a partir de 04 de Março de 2027.\n',
      );
      await File(arquivoPolitica).writeAsString(
        '# Política\n\nEsta política entra em vigor em 4 de março de 2027.\n',
      );

      final atualizouAposMudanca = await atualizador.verificarEAtualizar();
      expect(atualizouAposMudanca, isTrue);

      final conteudoNovo = await File(arquivoSaida).readAsString();
      expect(conteudoNovo, contains('const int kVersaoLegal = 2;'));
      expect(
        conteudoNovo,
        contains("const String kDataUltimaAtualizacaoLegal = '2027-03-04';"),
      );
    },
  );

  test(
    'Incrementa kVersaoLegal quando a política de privacidade é modificada mantendo a mesma data',
    () async {
      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      await atualizador.verificarEAtualizar();

      await File(arquivoPolitica).writeAsString(
        '# Política de Privacidade - Fixalog\n\nNova seção.\n\nEsta política entra em vigor a partir de 24 de Dezembro de 2026.\n',
      );

      final atualizouAposMudanca = await atualizador.verificarEAtualizar();
      expect(atualizouAposMudanca, isTrue);

      final conteudoNovo = await File(arquivoSaida).readAsString();
      expect(conteudoNovo, contains('const int kVersaoLegal = 2;'));
      expect(
        conteudoNovo,
        contains("const String kDataUltimaAtualizacaoLegal = '2026-12-24';"),
      );
    },
  );

  test('Retorna false quando arquivos de termos não existem', () async {
    await File(arquivoTermos).delete();

    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    final atualizou = await atualizador.verificarEAtualizar();
    expect(atualizou, isFalse);
    expect(File(arquivoSaida).existsSync(), isFalse);
  });

  test(
    'Trata erro ao ler arquivo de saída com encoding inválido e regera com sucesso',
    () async {
      final file = File(arquivoSaida);
      await file.parent.create(recursive: true);
      await file.writeAsBytes([0xFF, 0xFE, 0xFD]);

      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      final atualizou = await atualizador.verificarEAtualizar();
      expect(atualizou, isTrue);
      final conteudo = await file.readAsString();
      expect(conteudo, contains('const int kVersaoLegal = 1;'));
      expect(
        conteudo,
        contains("const String kDataUltimaAtualizacaoLegal = '2026-12-24';"),
      );
    },
  );

  test(
    'Atualiza hashes das traduções sem incrementar kVersaoLegal nem alterar data quando pt-BR não muda',
    () async {
      await Directory('$caminhoDocs/en').create(recursive: true);
      final termosEn = File('$caminhoDocs/en/termos-de-uso-fixalog.md');
      final politicaEn =
          File('$caminhoDocs/en/politica-de-privacidade-fixalog.md');
      await termosEn.writeAsString('Initial EN terms');
      await politicaEn.writeAsString('Initial EN privacy');

      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      expect(await atualizador.verificarEAtualizar(), isTrue);
      final inicial = await File(arquivoSaida).readAsString();
      expect(inicial, contains('const int kVersaoLegal = 1;'));
      expect(
        inicial,
        contains("const String kDataUltimaAtualizacaoLegal = '2026-12-24';"),
      );

      await termosEn.writeAsString('Updated EN terms typo fix');
      expect(await atualizador.verificarEAtualizar(), isTrue);

      final aposTraducao = await File(arquivoSaida).readAsString();
      expect(aposTraducao, contains('const int kVersaoLegal = 1;'));
      expect(
        aposTraducao,
        contains("const String kDataUltimaAtualizacaoLegal = '2026-12-24';"),
      );
      expect(aposTraducao, isNot(equals(inicial)));

      expect(await atualizador.verificarEAtualizar(), isFalse);
    },
  );

  test(
    'Normaliza quebras de linha CRLF e LF no cálculo SHA-256 sem gerar bump falso',
    () async {
      await File(arquivoTermos)
          .writeAsString(termosBase.replaceAll('\n', '\r\n'));
      await File(arquivoPolitica)
          .writeAsString(politicaBase.replaceAll('\n', '\r\n'));

      final file = File(arquivoSaida);
      await file.parent.create(recursive: true);
      await file.writeAsString('''
const int kVersaoLegal = 13;
const String kDataUltimaAtualizacaoLegal = '2026-12-24';

const Map<String, String> kHashesLegais = {
  'termos-de-uso-fixalog.md': '${_sha256Lf(termosBase)}',
  'politica-de-privacidade-fixalog.md': '${_sha256Lf(politicaBase)}',
};
''');

      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      expect(await atualizador.verificarEAtualizar(), isFalse);
    },
  );

  test(
    'Corrige kDataUltimaAtualizacaoLegal divergente sem incrementar kVersaoLegal quando hashes não mudam',
    () async {
      final file = File(arquivoSaida);
      await file.parent.create(recursive: true);
      await file.writeAsString('''
const int kVersaoLegal = 13;
const String kDataUltimaAtualizacaoLegal = '2026-12-25';

const Map<String, String> kHashesLegais = {
  'termos-de-uso-fixalog.md': '${_sha256Lf(termosBase)}',
  'politica-de-privacidade-fixalog.md': '${_sha256Lf(politicaBase)}',
};
''');

      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      expect(await atualizador.verificarEAtualizar(), isTrue);
      final conteudo = await file.readAsString();
      expect(conteudo, contains('const int kVersaoLegal = 13;'));
      expect(
        conteudo,
        contains("const String kDataUltimaAtualizacaoLegal = '2026-12-24';"),
      );
    },
  );

  test(
    'Lança FormatException sem sobrescrever saída quando data de vigência estiver ausente ou inválida',
    () async {
      final file = File(arquivoSaida);
      await file.parent.create(recursive: true);
      await file.writeAsString('conteudo preservado');

      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      await File(arquivoTermos).writeAsString('### TERMOS SEM DATA');
      await expectLater(
        atualizador.verificarEAtualizar(),
        throwsA(isA<FormatException>()),
      );
      expect(await file.readAsString(), equals('conteudo preservado'));

      await File(arquivoTermos).writeAsString(
        'Estes termos entram em vigor a partir de 31 de Fevereiro de 2026.',
      );
      await expectLater(
        atualizador.verificarEAtualizar(),
        throwsA(isA<FormatException>()),
      );

      await File(arquivoTermos).writeAsString(
        'Estes termos entram em vigor a partir de 10 de Mesinvalido de 2026.',
      );
      await expectLater(
        atualizador.verificarEAtualizar(),
        throwsA(isA<FormatException>()),
      );

      await File(arquivoTermos).writeAsString(termosBase);
      await File(arquivoPolitica).writeAsString('# Política sem data');
      await expectLater(
        atualizador.verificarEAtualizar(),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test(
    'Lança StateError sem sobrescrever saída quando Termos e Política têm datas divergentes',
    () async {
      final file = File(arquivoSaida);
      await file.parent.create(recursive: true);
      await file.writeAsString('conteudo preservado');

      await File(arquivoTermos).writeAsString(
        '**7. Vigência:** Estes termos entram em vigor a partir de 25 de Outubro de 2026.',
      );

      final atualizador = AtualizadorVersaoLegal(
        caminhoRepositorio: diretorioTemporario.path,
        caminhoArquivoSaida: arquivoSaida,
      );

      await expectLater(
        atualizador.verificarEAtualizar(),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(contains('2026-10-25'), contains('2026-12-24')),
          ),
        ),
      );
      expect(await file.readAsString(), equals('conteudo preservado'));
    },
  );
}
