// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

String _extrairArgumentosBalanceados(String conteudo, int inicioAposParentese) {
  var profundidade = 1;
  var pos = inicioAposParentese;
  while (pos < conteudo.length && profundidade > 0) {
    final ch = conteudo[pos];
    if (ch == '(') {
      profundidade++;
    } else if (ch == ')') {
      profundidade--;
    }
    pos++;
  }
  return conteudo.substring(inicioAposParentese, pos - 1);
}

int _numeroLinha(String conteudo, int offset) =>
    conteudo.substring(0, offset).split('\n').length;

void main() {
  test(
    'Proíbe APIs físicas não direcionais em lib/ e propriedades físicas CSS no EPUB 3 (PEA-0049)',
    () {
      final raiz = Directory('lib');
      final regexFromLtrb = RegExp(r'\bEdgeInsets\.fromLTRB\s*\(');
      final regexEdgeInsetsOnly = RegExp(r'\bEdgeInsets\.only\s*\(');
      final regexBorder = RegExp(r'\bBorder\s*\(');
      final regexPositioned = RegExp(r'\bPositioned\s*\(');
      final regexBorderRadiusOnly = RegExp(r'\bBorderRadius\.only\s*\(');
      final regexBorderRadiusHorizontal = RegExp(
        r'\bBorderRadius\.horizontal\s*\(',
      );
      final regexAlignment = RegExp(
        r'\bAlignment\.(top|center|bottom)(Left|Right)\b',
      );
      final regexTextAlign = RegExp(r'\bTextAlign\.(left|right)\b');

      final regexCssFisico = RegExp(
        r'\b(border|margin|padding)-(left|right)\s*:|\btext-align\s*:\s*(left|right)\b',
      );
      final regexCssShorthand4 = RegExp(
        r'\b(margin|padding)\s*:\s*([^\s;]+)\s+([^\s;]+)\s+([^\s;]+)\s+([^\s;]+)\s*;',
      );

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
        final conteudo = entidade.readAsStringSync();
        final linhas = conteudo.split('\n');

        for (var i = 0; i < linhas.length; i++) {
          final linha = linhas[i].trimLeft();
          if (linha.startsWith('//')) continue;
          if (regexFromLtrb.hasMatch(linha)) {
            violacoes.add('$caminho:${i + 1}: use EdgeInsetsDirectional.fromSTEB');
          }
          if (regexAlignment.hasMatch(linha)) {
            violacoes.add(
              '$caminho:${i + 1}: use AlignmentDirectional.*Start/End',
            );
          }
          if (regexTextAlign.hasMatch(linha)) {
            violacoes.add('$caminho:${i + 1}: use TextAlign.start/end');
          }
          if (caminho == 'lib/core/services/epub_document_builder.dart') {
            if (regexCssFisico.hasMatch(linha)) {
              violacoes.add(
                '$caminho:${i + 1}: propriedade CSS física em EPUB 3 -> ${linha.trim()}',
              );
            }
            for (final m in regexCssShorthand4.allMatches(linha)) {
              final direita = m.group(3)!;
              final esquerda = m.group(5)!;
              if (direita != esquerda) {
                violacoes.add(
                  '$caminho:${i + 1}: shorthand CSS assimétrico (right=$direita != left=$esquerda) -> ${linha.trim()}',
                );
              }
            }
          }
        }

        for (final match in regexEdgeInsetsOnly.allMatches(conteudo)) {
          final args = _extrairArgumentosBalanceados(conteudo, match.end);
          if (RegExp(r'\b(left|right)\s*:').hasMatch(args)) {
            violacoes.add(
              '$caminho:${_numeroLinha(conteudo, match.start)}: EdgeInsets.only com left/right (use EdgeInsetsDirectional.only)',
            );
          }
        }

        for (final match in regexBorder.allMatches(conteudo)) {
          final args = _extrairArgumentosBalanceados(conteudo, match.end);
          if (RegExp(r'\b(left|right)\s*:').hasMatch(args)) {
            violacoes.add(
              '$caminho:${_numeroLinha(conteudo, match.start)}: Border com left/right (use BorderDirectional com start/end)',
            );
          }
        }

        for (final match in regexPositioned.allMatches(conteudo)) {
          final args = _extrairArgumentosBalanceados(conteudo, match.end);
          if (RegExp(r'\b(left|right)\s*:').hasMatch(args)) {
            violacoes.add(
              '$caminho:${_numeroLinha(conteudo, match.start)}: Positioned com left/right (use PositionedDirectional com start/end)',
            );
          }
        }

        for (final match in regexBorderRadiusOnly.allMatches(conteudo)) {
          final args = _extrairArgumentosBalanceados(conteudo, match.end);
          if (RegExp(
            r'\b(topLeft|topRight|bottomLeft|bottomRight)\s*:',
          ).hasMatch(args)) {
            violacoes.add(
              '$caminho:${_numeroLinha(conteudo, match.start)}: BorderRadius.only físico (use BorderRadiusDirectional.only)',
            );
          }
        }

        for (final match in regexBorderRadiusHorizontal.allMatches(conteudo)) {
          final args = _extrairArgumentosBalanceados(conteudo, match.end);
          if (RegExp(r'\b(left|right)\s*:').hasMatch(args)) {
            violacoes.add(
              '$caminho:${_numeroLinha(conteudo, match.start)}: BorderRadius.horizontal físico (use BorderRadiusDirectional.horizontal)',
            );
          }
        }
      }

      expect(
        violacoes,
        isEmpty,
        reason:
            'Direcionalidade RTL violada (PEA-0049 §3.3):\n${violacoes.join('\n')}',
      );
    },
  );

  test(
    'Declara android:supportsRtl="true" na tag <application> de AndroidManifest.xml',
    () {
      final manifest = File('android/app/src/main/AndroidManifest.xml');
      expect(
        manifest.existsSync(),
        isTrue,
        reason:
            'Arquivo android/app/src/main/AndroidManifest.xml não encontrado.',
      );

      final semComentarios = manifest.readAsStringSync().replaceAll(
        RegExp(r'<!--[\s\S]*?-->'),
        '',
      );
      final matchApp = RegExp(
        r'<application\b[^>]*>',
        multiLine: true,
      ).firstMatch(semComentarios);

      expect(
        matchApp,
        isNotNull,
        reason: 'Tag <application> ausente em AndroidManifest.xml.',
      );
      expect(
        RegExp(r'\bandroid:supportsRtl\s*=\s*"true"').hasMatch(
          matchApp!.group(0)!,
        ),
        isTrue,
        reason:
            'A tag <application> em AndroidManifest.xml deve declarar android:supportsRtl="true" para espelhamento nativo RTL no Android.',
      );
    },
  );
}
