// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

/// Resultado consolidado de cobertura de linhas para um único arquivo Dart.
class ResultadoCoberturaArquivo {
  /// Caminho normalizado (POSIX) do arquivo no relatório LCOV.
  final String caminho;

  /// Quantidade de linhas executadas pelos testes.
  final int linhasCobertas;

  /// Quantidade total de linhas instrumentadas no arquivo.
  final int linhasTotais;

  /// Números das linhas não executadas (`hits == 0`), em ordem crescente.
  final List<int> linhasDescobertas;

  /// Cria um [ResultadoCoberturaArquivo] imutável.
  const ResultadoCoberturaArquivo({
    required this.caminho,
    required this.linhasCobertas,
    required this.linhasTotais,
    required this.linhasDescobertas,
  });

  /// Quantidade de linhas sem cobertura no arquivo.
  int get quantidadeDescobertas => linhasTotais - linhasCobertas;

  /// Percentual de cobertura de linhas do arquivo (0.0 a 100.0).
  double get percentual =>
      linhasTotais == 0 ? 100.0 : (linhasCobertas / linhasTotais) * 100.0;
}

/// Resumo agregado da análise de um arquivo `lcov.info`.
class RelatorioCobertura {
  /// Total de linhas executadas somadas entre todos os arquivos avaliados.
  final int linhasCobertas;

  /// Total de linhas instrumentadas somadas entre todos os arquivos avaliados.
  final int linhasTotais;

  /// Lista de arquivos autorais avaliados após exclusão de código gerado.
  final List<ResultadoCoberturaArquivo> arquivosAvaliados;

  /// Quantidade de arquivos ignorados por pertencerem a código gerado.
  final int arquivosExcluidos;

  /// Cria um [RelatorioCobertura] consolidado.
  const RelatorioCobertura({
    required this.linhasCobertas,
    required this.linhasTotais,
    required this.arquivosAvaliados,
    required this.arquivosExcluidos,
  });

  /// Percentual global de cobertura de linhas (0.0 a 100.0).
  double get percentual =>
      linhasTotais == 0 ? 0.0 : (linhasCobertas / linhasTotais) * 100.0;

  /// Retorna os arquivos com cobertura inferior a 100%, ordenados pela maior
  /// quantidade de linhas descobertas (desempate por caminho).
  List<ResultadoCoberturaArquivo> get arquivosAbaixoDeCemPorCento {
    final incompletos = arquivosAvaliados
        .where((arquivo) => arquivo.quantidadeDescobertas > 0)
        .toList();
    incompletos.sort((a, b) {
      final cmpFaltantes = b.quantidadeDescobertas.compareTo(
        a.quantidadeDescobertas,
      );
      if (cmpFaltantes != 0) return cmpFaltantes;
      return a.caminho.compareTo(b.caminho);
    });
    return incompletos;
  }
}

/// Verifica se o [caminhoNormalizado] corresponde a código gerado automaticamente.
bool ehArquivoGerado(String caminhoNormalizado) {
  return caminhoNormalizado.endsWith('.g.dart') ||
      caminhoNormalizado.endsWith('.pb.dart') ||
      caminhoNormalizado.endsWith('.pbenum.dart') ||
      caminhoNormalizado.endsWith('.pbjson.dart') ||
      caminhoNormalizado.endsWith('.pbserver.dart') ||
      caminhoNormalizado.contains('/core/l10n/generated/') ||
      caminhoNormalizado.contains('/src/rust/');
}

/// Interpreta o conteúdo textual de um arquivo `lcov.info` e calcula a cobertura
/// global e por arquivo, excluindo arquivos gerados automaticamente.
RelatorioCobertura analisarCoberturaLcov(String conteudoLcov) {
  final avaliados = <ResultadoCoberturaArquivo>[];
  var excluidos = 0;

  String? caminhoAtual;
  var linhasCobertasArquivo = 0;
  var linhasTotaisArquivo = 0;
  var linhasDescobertasArquivo = <int>[];

  void finalizarRegistro() {
    final caminho = caminhoAtual;
    if (caminho == null) return;

    if (ehArquivoGerado(caminho)) {
      excluidos++;
    } else {
      linhasDescobertasArquivo.sort();
      avaliados.add(
        ResultadoCoberturaArquivo(
          caminho: caminho,
          linhasCobertas: linhasCobertasArquivo,
          linhasTotais: linhasTotaisArquivo,
          linhasDescobertas: List<int>.unmodifiable(linhasDescobertasArquivo),
        ),
      );
    }

    caminhoAtual = null;
    linhasCobertasArquivo = 0;
    linhasTotaisArquivo = 0;
    linhasDescobertasArquivo = <int>[];
  }

  for (final linhaBruta in conteudoLcov.split(RegExp(r'\r?\n'))) {
    final linha = linhaBruta.trim();
    if (linha.startsWith('SF:')) {
      caminhoAtual = linha.substring(3).replaceAll(r'\', '/');
      linhasCobertasArquivo = 0;
      linhasTotaisArquivo = 0;
      linhasDescobertasArquivo = <int>[];
    } else if (linha.startsWith('DA:') && caminhoAtual != null) {
      final partes = linha.substring(3).split(',');
      if (partes.length < 2) continue;
      final numeroLinha = int.tryParse(partes[0]);
      final execucoes = int.tryParse(partes[1]);
      if (numeroLinha == null || execucoes == null) continue;
      linhasTotaisArquivo++;
      if (execucoes > 0) {
        linhasCobertasArquivo++;
      } else {
        linhasDescobertasArquivo.add(numeroLinha);
      }
    } else if (linha == 'end_of_record') {
      finalizarRegistro();
    }
  }
  finalizarRegistro();

  var totalCobertas = 0;
  var totalLinhas = 0;
  for (final arquivo in avaliados) {
    totalCobertas += arquivo.linhasCobertas;
    totalLinhas += arquivo.linhasTotais;
  }

  return RelatorioCobertura(
    linhasCobertas: totalCobertas,
    linhasTotais: totalLinhas,
    arquivosAvaliados: List<ResultadoCoberturaArquivo>.unmodifiable(avaliados),
    arquivosExcluidos: excluidos,
  );
}

/// Executa o gate de cobertura LCOV a partir dos [argumentos] de linha de comando.
///
/// Suporta `--arquivo <caminho>` (ou primeiro argumento posicional, padrão
/// `coverage/lcov.info`), `--minimo <percentual>` (padrão `97.0`) e
/// `--maximo-arquivos-relatorio <n>` (padrão `20`).
Future<int> executarVerificarCoberturaLcov(
  List<String> argumentos, {
  StringSink? saida,
  StringSink? erro,
}) async {
  final out = saida ?? stdout;
  final err = erro ?? stderr;

  String? caminhoArquivo;
  var minimo = 97.0;
  var maximoArquivosRelatorio = 20;

  for (var i = 0; i < argumentos.length; i++) {
    final arg = argumentos[i];
    if (arg == '--arquivo' && i + 1 < argumentos.length) {
      caminhoArquivo = argumentos[++i];
    } else if (arg == '--minimo' && i + 1 < argumentos.length) {
      final valor = double.tryParse(argumentos[++i]);
      if (valor == null || valor < 0.0 || valor > 100.0) {
        err.writeln(
          'Erro: valor inválido para --minimo. Informe um percentual entre 0 e 100.',
        );
        return 1;
      }
      minimo = valor;
    } else if (arg == '--maximo-arquivos-relatorio' &&
        i + 1 < argumentos.length) {
      final valor = int.tryParse(argumentos[++i]);
      if (valor == null || valor < 0) {
        err.writeln(
          'Erro: valor inválido para --maximo-arquivos-relatorio. Informe um inteiro >= 0.',
        );
        return 1;
      }
      maximoArquivosRelatorio = valor;
    } else if (!arg.startsWith('--') && caminhoArquivo == null) {
      caminhoArquivo = arg;
    }
  }

  final caminhoResolvido = caminhoArquivo ?? 'coverage/lcov.info';
  final arquivo = File(caminhoResolvido);
  if (!arquivo.existsSync()) {
    err.writeln('Erro: Arquivo LCOV não encontrado em "$caminhoResolvido".');
    return 1;
  }

  final conteudo = await arquivo.readAsString();
  final relatorio = analisarCoberturaLcov(conteudo);

  if (relatorio.linhasTotais == 0) {
    err.writeln(
      'Erro: Nenhuma linha instrumentada encontrada em "$caminhoResolvido" após exclusão de código gerado.',
    );
    return 1;
  }

  out.writeln(
    'Cobertura global (sem gerados): '
    '${relatorio.percentual.toStringAsFixed(2)}% '
    '(${relatorio.linhasCobertas}/${relatorio.linhasTotais} linhas em '
    '${relatorio.arquivosAvaliados.length} arquivos; '
    '${relatorio.arquivosExcluidos} gerados excluídos) '
    '| mínimo exigido: ${minimo.toStringAsFixed(2)}%',
  );

  final incompletos = relatorio.arquivosAbaixoDeCemPorCento;
  if (incompletos.isNotEmpty && maximoArquivosRelatorio > 0) {
    out.writeln(
      'Arquivos abaixo de 100% (${incompletos.length} no total):',
    );
    for (final item in incompletos.take(maximoArquivosRelatorio)) {
      final previewLinhas = item.linhasDescobertas.take(10).join(', ');
      final sufixo = item.linhasDescobertas.length > 10 ? ', ...' : '';
      out.writeln(
        '  - ${item.caminho}: ${item.linhasCobertas}/${item.linhasTotais} '
        '(${item.percentual.toStringAsFixed(1)}%, '
        '-${item.quantidadeDescobertas} linhas) -> [$previewLinhas$sufixo]',
      );
    }
  }

  if (relatorio.percentual + 1e-9 < minimo) {
    err.writeln(
      'Falha no gate de cobertura: ${relatorio.percentual.toStringAsFixed(2)}% '
      'está abaixo do mínimo configurado de ${minimo.toStringAsFixed(2)}%.',
    );
    return 1;
  }

  return 0;
}

/// Ponto de entrada padrão da CLI de verificação de cobertura LCOV.
Future<void> main(List<String> args) async {
  final codigo = await executarVerificarCoberturaLcov(args);
  exit(codigo);
}
