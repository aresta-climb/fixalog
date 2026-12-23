// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:test/test.dart';
import 'package:atualizador_legal/atualizador_versao_legal.dart';

void main() {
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
    arquivoSaida = '${diretorioTemporario.path}/lib/core/constantes/versao_legal.g.dart';

    await File(arquivoTermos).writeAsString('Conteudo inicial dos termos fixalog');
    await File(arquivoPolitica).writeAsString('Conteudo inicial da politica fixalog');
  });

  tearDown(() async {
    if (await diretorioTemporario.exists()) {
      await diretorioTemporario.delete(recursive: true);
    }
  });

  test('Gera arquivo inicial com kVersaoLegal = 1 quando arquivo de saida nao existe', () async {
    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    final atualizou = await atualizador.verificarEAtualizar();

    expect(atualizou, isTrue);
    expect(File(arquivoSaida).existsSync(), isTrue);

    final conteudo = await File(arquivoSaida).readAsString();
    expect(conteudo, contains('const int kVersaoLegal = 1;'));
    expect(conteudo, contains('kDataUltimaAtualizacaoLegal'));
    expect(conteudo, contains('kHashesLegais'));
    expect(conteudo, contains('termos-de-uso-fixalog.md'));
    expect(conteudo, contains('politica-de-privacidade-fixalog.md'));
  });

  test('Retorna false e nao altera arquivo quando hashes sao identicos', () async {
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
  });

  test('Incrementa kVersaoLegal quando o conteudo dos termos de uso e modificado', () async {
    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    await atualizador.verificarEAtualizar();

    // Modifica termos
    await File(arquivoTermos).writeAsString('Conteudo alterado dos termos');

    final atualizouAposMudanca = await atualizador.verificarEAtualizar();
    expect(atualizouAposMudanca, isTrue);

    final conteudoNovo = await File(arquivoSaida).readAsString();
    expect(conteudoNovo, contains('const int kVersaoLegal = 2;'));
  });

  test('Incrementa kVersaoLegal quando o conteudo da politica de privacidade e modificado', () async {
    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    await atualizador.verificarEAtualizar();

    // Modifica politica
    await File(arquivoPolitica).writeAsString('Nova secao de privacidade');

    final atualizouAposMudanca = await atualizador.verificarEAtualizar();
    expect(atualizouAposMudanca, isTrue);

    final conteudoNovo = await File(arquivoSaida).readAsString();
    expect(conteudoNovo, contains('const int kVersaoLegal = 2;'));
  });

  test('Retorna false e registra erro quando arquivos de termos nao existem', () async {
    await File(arquivoTermos).delete();

    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    final atualizou = await atualizador.verificarEAtualizar();
    expect(atualizou, isFalse);
    expect(File(arquivoSaida).existsSync(), isFalse);
  });

  test('Trata erro ao ler arquivo de saida com encoding invalido e regera com sucesso', () async {
    final file = File(arquivoSaida);
    await file.parent.create(recursive: true);
    await file.writeAsBytes([0xFF, 0xFE, 0xFD]);

    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    final atualizou = await atualizador.verificarEAtualizar();
    expect(atualizou, isTrue);
  });

  test('Atualiza hashes das traducoes sem incrementar kVersaoLegal nem alterar data quando pt-BR nao muda', () async {
    await Directory('$caminhoDocs/en').create(recursive: true);
    final termosEn = File('$caminhoDocs/en/termos-de-uso-fixalog.md');
    final politicaEn = File('$caminhoDocs/en/politica-de-privacidade-fixalog.md');
    await termosEn.writeAsString('Initial EN terms');
    await politicaEn.writeAsString('Initial EN privacy');

    final atualizador = AtualizadorVersaoLegal(
      caminhoRepositorio: diretorioTemporario.path,
      caminhoArquivoSaida: arquivoSaida,
    );

    expect(await atualizador.verificarEAtualizar(), isTrue);
    final inicial = await File(arquivoSaida).readAsString();
    expect(inicial, contains('const int kVersaoLegal = 1;'));
    expect(inicial, contains("'en/termos-de-uso-fixalog.md':"));
    expect(inicial, contains("'en/politica-de-privacidade-fixalog.md':"));

    // Modifica apenas a traducao em ingles
    await termosEn.writeAsString('Updated EN terms typo fix');
    expect(await atualizador.verificarEAtualizar(), isTrue);

    final aposTraducao = await File(arquivoSaida).readAsString();
    expect(aposTraducao, contains('const int kVersaoLegal = 1;'));
    expect(aposTraducao, isNot(equals(inicial)));

    // Sem novas mudancas, retorna false
    expect(await atualizador.verificarEAtualizar(), isFalse);
  });
}
