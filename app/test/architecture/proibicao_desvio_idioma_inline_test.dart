// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Proíbe desvios inline por idioma (ehPt e comparações literais de locale) em lib/ fora da infraestrutura autorizada (PEA-0049)',
    () {
      final raiz = Directory('lib');
      final regexEhPt = RegExp(r'\behPt\b');
      final regexComparacaoIdioma = RegExp(
        r'''(==|!=)\s*['"](pt|pt-BR|pt_BR|en|en-US|en_US|es|fr|de|it|nl|ja|ar)['"]''',
      );

      // Infraestrutura estritamente autorizada a inspecionar códigos de idioma em fronteiras técnicas:
      // - resolvedor_idioma.dart: catálogo canônico e mapeamento BCP 47 (pt -> pt-BR)
      // - epub_document_builder.dart: seleção de fontes NotoSansArabic/NotoSansJP e dir="rtl"
      // - epub_packager_service.dart: empacotamento seletivo de fontes .ttf e spine RTL
      // - protocol_parser.dart: carregamento de dicionário YAML e fallback 'en'
      // - tela_termos_de_uso.dart: resolução de pasta raiz pt-BR vs. subpastas dos demais 8 idiomas
      const allowlistInfraestrutura = <String>{
        'lib/core/l10n/resolvedor_idioma.dart',
        'lib/core/services/epub_document_builder.dart',
        'lib/core/services/epub_packager_service.dart',
        'lib/core/services/protocol_parser.dart',
        'lib/features/onboarding/views/tela_termos_de_uso.dart',
      };

      final violacoes = <String>[];

      for (final entidade in raiz.listSync(recursive: true)) {
        if (entidade is! File || !entidade.path.endsWith('.dart')) continue;
        final caminho = entidade.path.replaceAll('\\', '/');
        if (caminho.contains('lib/core/l10n/generated/') ||
            caminho.endsWith('.pb.dart') ||
            caminho.endsWith('.pbenum.dart') ||
            caminho.endsWith('.pbjson.dart') ||
            caminho.endsWith('.g.dart') ||
            caminho == 'lib/firebase_options.dart') {
          continue;
        }
        final linhas = entidade.readAsLinesSync();
        for (var i = 0; i < linhas.length; i++) {
          final linha = linhas[i].trimLeft();
          if (linha.startsWith('//')) continue;
          if (regexEhPt.hasMatch(linha)) {
            violacoes.add('$caminho:${i + 1}: desvio proibido ehPt -> ${linha.trim()}');
          }
          if (!allowlistInfraestrutura.contains(caminho) &&
              regexComparacaoIdioma.hasMatch(linha)) {
            violacoes.add(
              '$caminho:${i + 1}: comparação literal de idioma fora da infraestrutura -> ${linha.trim()}',
            );
          }
        }
      }

      expect(
        violacoes,
        isEmpty,
        reason:
            'Desvios inline por idioma violam o motor unificado slang (PEA-0049 §3.2):\n'
            '${violacoes.join('\n')}',
      );
    },
  );
}
