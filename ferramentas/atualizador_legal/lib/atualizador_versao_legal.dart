// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:crypto/crypto.dart';

/// Utilitário responsável por monitorar alterações nos documentos legais canônicos
/// (`pt-BR` na raiz de `public/docs/`) e em suas traduções localizadas, atualizando
/// `versao_legal.g.dart`.
///
/// Somente mudanças nos documentos canônicos em português brasileiro (`pt-BR`)
/// incrementam `kVersaoLegal` e renovam `kDataUltimaAtualizacaoLegal`; alterações
/// exclusivamente em traduções atualizam `kHashesLegais` sem exigir novo aceite.
class AtualizadorVersaoLegal {
  static const String _arquivoTermosCanonico = 'termos-de-uso-fixalog.md';
  static const String _arquivoPoliticaCanonico =
      'politica-de-privacidade-fixalog.md';
  static const List<String> _nomesArquivosMonitorados = [
    _arquivoTermosCanonico,
    _arquivoPoliticaCanonico,
  ];

  final String caminhoRepositorio;
  final String caminhoArquivoSaida;

  const AtualizadorVersaoLegal({
    required this.caminhoRepositorio,
    required this.caminhoArquivoSaida,
  });

  /// Coleta hashes SHA-256 dos documentos canônicos (`pt-BR` na raiz) e de todas
  /// as traduções existentes em subpastas de `public/docs/<locale>/`.
  Future<Map<String, String>?> _coletarHashesAtuais() async {
    final dirDocs = Directory('$caminhoRepositorio/public/docs');
    final arquivoTermos = File('${dirDocs.path}/$_arquivoTermosCanonico');
    final arquivoPolitica = File('${dirDocs.path}/$_arquivoPoliticaCanonico');

    if (!await arquivoTermos.exists() || !await arquivoPolitica.exists()) {
      stderr.writeln(
        'Erro: Documentos legais do Fixalog não encontrados em $caminhoRepositorio/public/docs/.',
      );
      return null;
    }

    final hashes = <String, String>{
      _arquivoTermosCanonico:
          sha256.convert(await arquivoTermos.readAsBytes()).toString(),
      _arquivoPoliticaCanonico:
          sha256.convert(await arquivoPolitica.readAsBytes()).toString(),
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
              sha256.convert(await arquivoTraduzido.readAsBytes()).toString();
        }
      }
    }

    return hashes;
  }

  /// Verifica os hashes atuais e gera/atualiza o arquivo de saída quando necessário.
  Future<bool> verificarEAtualizar() async {
    final hashesAtuais = await _coletarHashesAtuais();
    if (hashesAtuais == null) return false;

    final arquivoSaida = File(caminhoArquivoSaida);
    int versaoAnterior = 0;
    String dataAnterior = '';
    final hashesAnteriores = <String, String>{};

    if (await arquivoSaida.exists()) {
      try {
        final conteudoExistente = await arquivoSaida.readAsString();

        final matchVersao =
            RegExp(r'const int kVersaoLegal = (\d+);').firstMatch(conteudoExistente);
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

    final houveAlteracaoCanonica =
        hashesAtuais[_arquivoTermosCanonico] !=
            hashesAnteriores[_arquivoTermosCanonico] ||
        hashesAtuais[_arquivoPoliticaCanonico] !=
            hashesAnteriores[_arquivoPoliticaCanonico];

    final houveAlteracaoQualquerHash =
        hashesAtuais.length != hashesAnteriores.length ||
        hashesAtuais.entries.any((e) => hashesAnteriores[e.key] != e.value);

    if (!houveAlteracaoQualquerHash && versaoAnterior > 0) {
      return false;
    }

    final int novaVersao;
    final String dataIso;
    if (versaoAnterior == 0) {
      novaVersao = 1;
      dataIso = DateTime.now().toIso8601String().split('T')[0];
    } else if (houveAlteracaoCanonica) {
      novaVersao = versaoAnterior + 1;
      dataIso = DateTime.now().toIso8601String().split('T')[0];
    } else {
      novaVersao = versaoAnterior;
      dataIso = dataAnterior.isNotEmpty
          ? dataAnterior
          : DateTime.now().toIso8601String().split('T')[0];
    }

    final entradasFormatadas = hashesAtuais.entries
        .map((e) => "  '${e.key}': '${e.value}',")
        .join('\n');

    final conteudoGerado = '''// GERADO AUTOMATICAMENTE. NÃO EDITE.
// Atualizado pelo pacote ferramentas/atualizador_legal

const int kVersaoLegal = $novaVersao;
const String kDataUltimaAtualizacaoLegal = '$dataIso';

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
