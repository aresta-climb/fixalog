// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Proíbe uso de letterSpacing em lib/ e letter-spacing no CSS EPUB para preservar ligaduras cursivas do árabe (PEA-0049)',
    () {
      final raiz = Directory('lib');
      final regexDart = RegExp(r'\bletterSpacing\s*:');
      final regexCss = RegExp(r'\bletter-spacing\s*:');
      final violacoes = <String>[];

      for (final entidade in raiz.listSync(recursive: true)) {
        if (entidade is! File || !entidade.path.endsWith('.dart')) continue;
        final caminho = entidade.path.replaceAll('\\', '/');
        if (caminho.contains('lib/core/l10n/generated/') ||
            caminho.endsWith('.pb.dart') ||
            caminho.endsWith('.pbenum.dart') ||
            caminho.endsWith('.g.dart')) {
          continue;
        }
        final linhas = entidade.readAsLinesSync();
        for (var i = 0; i < linhas.length; i++) {
          final linha = linhas[i].trimLeft();
          if (linha.startsWith('//')) continue;
          if (regexDart.hasMatch(linha)) {
            violacoes.add('$caminho:${i + 1}: ${linha.trim()}');
          }
          if (caminho == 'lib/core/services/epub_document_builder.dart' &&
              regexCss.hasMatch(linha)) {
            violacoes.add('$caminho:${i + 1}: ${linha.trim()}');
          }
        }
      }

      expect(
        violacoes,
        isEmpty,
        reason:
            'letterSpacing / letter-spacing quebra ligaduras cursivas em árabe (PEA-0049 §3.3):\n'
            '${violacoes.join('\n')}',
      );
    },
  );
}
