// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

/// Utilitário responsável por monitorar alterações nos documentos legais canônicos
/// (`pt-BR` na raiz de `public/docs/`) e em suas traduções localizadas, atualizando
/// `versao_legal.g.dart`.
///
/// Somente mudanças nos documentos canônicos em português brasileiro (`pt-BR`)
/// incrementam `kVersaoLegal`; alterações exclusivamente em traduções ou correções
/// de `kDataUltimaAtualizacaoLegal` atualizam o arquivo gerado sem exigir novo
/// aceite. A data `kDataUltimaAtualizacaoLegal` é sempre extraída e validada
/// diretamente da cláusula de vigência dos documentos canônicos em `pt-BR`.
class AtualizadorVersaoLegal {
  static const String _arquivoTermosCanonico = 'termos-de-uso-fixalog.md';
  static const String _arquivoPoliticaCanonico =
      'politica-de-privacidade-fixalog.md';
  static const List<String> _nomesArquivosMonitorados = [
    _arquivoTermosCanonico,
    _arquivoPoliticaCanonico,
  ];

  static const Map<String, int> _mesesPtBr = {
    'janeiro': 1,
    'fevereiro': 2,
    'marco': 3,
    'março': 3,
    'abril': 4,
    'maio': 5,
    'junho': 6,
    'julho': 7,
    'agosto': 8,
    'setembro': 9,
    'outubro': 10,
    'novembro': 11,
    'dezembro': 12,
  };

  static final RegExp _regexVigenciaPtBr = RegExp(
    r'entra(?:m)?\s+em\s+vigor\s+(?:a\s+partir\s+de|em)\s+(\d{1,2})\s+de\s+([a-zA-ZçÇ]+)\s+de\s+(\d{4})',
    caseSensitive: false,
  );

  final String caminhoRepositorio;
  final String caminhoArquivoSaida;

  const AtualizadorVersaoLegal({
    required this.caminhoRepositorio,
    required this.caminhoArquivoSaida,
  });

  /// Calcula o SHA-256 do conteúdo textual normalizado para LF (`\n`), garantindo
  /// hashes idênticos entre Windows (CRLF) e Linux/macOS (LF).
  static String _calcularHashNormalizado(String conteudo) {
    final normalizado = conteudo.replaceAll('\r\n', '\n');
    return sha256.convert(utf8.encode(normalizado)).toString();
  }

  /// Extrai a data de vigência em formato ISO (`YYYY-MM-DD`) de um documento
  /// legal canônico em português brasileiro (`pt-BR`).
  ///
  /// Lança [FormatException] quando a cláusula de vigência estiver ausente ou
  /// declarar uma data inexistente no calendário.
  static String extrairDataVigenciaIso(String conteudo, String nomeArquivo) {
    final correspondencia = _regexVigenciaPtBr.firstMatch(conteudo);
    if (correspondencia == null) {
      throw FormatException(
        'Data de vigência não encontrada em $nomeArquivo.',
      );
    }

    final dia = int.parse(correspondencia.group(1)!);
    final mesTexto = correspondencia.group(2)!.toLowerCase();
    final ano = int.parse(correspondencia.group(3)!);
    final mes = _mesesPtBr[mesTexto];
    if (mes == null) {
      throw FormatException(
        'Mês inválido ("$mesTexto") na data de vigência de $nomeArquivo.',
      );
    }

    final data = DateTime.utc(ano, mes, dia);
    if (data.year != ano || data.month != mes || data.day != dia) {
      throw FormatException(
        'Data de vigência inexistente no calendário ($dia/$mes/$ano) em $nomeArquivo.',
      );
    }

    final anoStr = ano.toString().padLeft(4, '0');
    final mesStr = mes.toString().padLeft(2, '0');
    final diaStr = dia.toString().padLeft(2, '0');
    return '$anoStr-$mesStr-$diaStr';
  }

  /// Coleta hashes SHA-256 normalizados dos documentos canônicos (`pt-BR`) e das
  /// traduções existentes em `public/docs/<locale>/`, validando a paridade da
  /// data de vigência entre Termos de Uso e Política de Privacidade.
  Future<({Map<String, String> hashes, String dataVigencia})?>
      _coletarEstadoAtual() async {
    final dirDocs = Directory('$caminhoRepositorio/public/docs');
    final arquivoTermos = File('${dirDocs.path}/$_arquivoTermosCanonico');
    final arquivoPolitica = File('${dirDocs.path}/$_arquivoPoliticaCanonico');

    if (!await arquivoTermos.exists() || !await arquivoPolitica.exists()) {
      stderr.writeln(
        'Erro: Documentos legais do Fixalog não encontrados em $caminhoRepositorio/public/docs/.',
      );
      return null;
    }

    final conteudoTermos = await arquivoTermos.readAsString();
    final conteudoPolitica = await arquivoPolitica.readAsString();

    final dataTermos =
        extrairDataVigenciaIso(conteudoTermos, _arquivoTermosCanonico);
    final dataPolitica =
        extrairDataVigenciaIso(conteudoPolitica, _arquivoPoliticaCanonico);
    if (dataTermos != dataPolitica) {
      throw StateError(
        'Datas de vigência divergentes entre $_arquivoTermosCanonico ($dataTermos) '
        'e $_arquivoPoliticaCanonico ($dataPolitica).',
      );
    }

    final hashes = <String, String>{
      _arquivoTermosCanonico: _calcularHashNormalizado(conteudoTermos),
      _arquivoPoliticaCanonico: _calcularHashNormalizado(conteudoPolitica),
    };

    final subdirs = dirDocs
        .listSync()
        .whereType<Directory>()
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final subdir in subdirs) {
      final nomeLocale =
          subdir.uri.pathSegments.where((s) => s.isNotEmpty).last;
      for (final nomeArquivo in _nomesArquivosMonitorados) {
        final arquivoTraduzido = File('${subdir.path}/$nomeArquivo');
        if (await arquivoTraduzido.exists()) {
          hashes['$nomeLocale/$nomeArquivo'] =
              _calcularHashNormalizado(await arquivoTraduzido.readAsString());
        }
      }
    }

    return (hashes: hashes, dataVigencia: dataTermos);
  }

  /// Verifica os hashes atuais e a data de vigência canônica, gerando ou
  /// atualizando o arquivo de saída quando necessário.
  Future<bool> verificarEAtualizar() async {
    final estadoAtual = await _coletarEstadoAtual();
    if (estadoAtual == null) return false;

    final hashesAtuais = estadoAtual.hashes;
    final dataVigencia = estadoAtual.dataVigencia;

    final arquivoSaida = File(caminhoArquivoSaida);
    int versaoAnterior = 0;
    String dataAnterior = '';
    final hashesAnteriores = <String, String>{};

    if (await arquivoSaida.exists()) {
      try {
        final conteudoExistente = await arquivoSaida.readAsString();

        final matchVersao = RegExp(r'const int kVersaoLegal = (\d+);')
            .firstMatch(conteudoExistente);
        if (matchVersao != null) {
          versaoAnterior = int.parse(matchVersao.group(1)!);
        }

        final matchData =
            RegExp(r"const String kDataUltimaAtualizacaoLegal = '([^']+)';")
                .firstMatch(conteudoExistente);
        if (matchData != null) {
          dataAnterior = matchData.group(1)!;
        }

        for (final match in RegExp(r"'([^']+\.md)': '([0-9a-f]+)'")
            .allMatches(conteudoExistente)) {
          hashesAnteriores[match.group(1)!] = match.group(2)!;
        }
      } catch (e) {
        stderr.writeln('Aviso ao ler arquivo anterior: $e');
      }
    }

    final houveAlteracaoCanonica = hashesAtuais[_arquivoTermosCanonico] !=
            hashesAnteriores[_arquivoTermosCanonico] ||
        hashesAtuais[_arquivoPoliticaCanonico] !=
            hashesAnteriores[_arquivoPoliticaCanonico];

    final houveAlteracaoQualquerHash =
        hashesAtuais.length != hashesAnteriores.length ||
            hashesAtuais.entries.any((e) => hashesAnteriores[e.key] != e.value);

    final houveAlteracaoData = dataAnterior != dataVigencia;

    if (!houveAlteracaoQualquerHash &&
        !houveAlteracaoData &&
        versaoAnterior > 0) {
      return false;
    }

    final int novaVersao;
    if (versaoAnterior == 0) {
      novaVersao = 1;
    } else if (houveAlteracaoCanonica) {
      novaVersao = versaoAnterior + 1;
    } else {
      novaVersao = versaoAnterior;
    }

    final entradasFormatadas = hashesAtuais.entries
        .map((e) => "  '${e.key}': '${e.value}',")
        .join('\n');

    final conteudoGerado = '''// GERADO AUTOMATICAMENTE. NÃO EDITE.
// Atualizado pelo pacote ferramentas/atualizador_legal

const int kVersaoLegal = $novaVersao;
const String kDataUltimaAtualizacaoLegal = '$dataVigencia';

const Map<String, String> kHashesLegais = {
$entradasFormatadas
};
''';

    if (!arquivoSaida.parent.existsSync()) {
      arquivoSaida.parent.createSync(recursive: true);
    }

    await arquivoSaida.writeAsString(conteudoGerado);
    return true;
  }
}
