// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';

String _removerComentariosXml(String conteudo) =>
    conteudo.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');

void main() {
  group('Configuração Android 13+ (android:localeConfig e configChanges)', () {
    test(
      'AndroidManifest.xml declara android:localeConfig="@xml/locales_config", supportsRtl e configChanges com locale|layoutDirection',
      () {
        final arquivoManifesto = File('android/app/src/main/AndroidManifest.xml');
        expect(
          arquivoManifesto.existsSync(),
          isTrue,
          reason: 'AndroidManifest.xml ausente em android/app/src/main/.',
        );

        final semComentarios = _removerComentariosXml(
          arquivoManifesto.readAsStringSync(),
        );

        final matchApplication = RegExp(
          r'<application\b([^>]*)>',
        ).firstMatch(semComentarios);
        expect(
          matchApplication,
          isNotNull,
          reason: 'Tag <application> não encontrada em AndroidManifest.xml.',
        );
        final attrsApplication = matchApplication!.group(1)!;
        expect(
          attrsApplication,
          contains('android:localeConfig="@xml/locales_config"'),
          reason:
              'Tag <application> deve declarar android:localeConfig="@xml/locales_config" para Preferências de Idioma por Aplicativo (Android 13+).',
        );
        expect(
          attrsApplication,
          contains('android:supportsRtl="true"'),
          reason: 'Tag <application> deve manter android:supportsRtl="true".',
        );

        final matchMainActivity = RegExp(
          r'<activity\b[^>]*android:name="\.MainActivity"[^>]*>',
        ).firstMatch(semComentarios);
        expect(
          matchMainActivity,
          isNotNull,
          reason: 'Declaração da .MainActivity não encontrada em AndroidManifest.xml.',
        );
        final tagActivity = matchMainActivity!.group(0)!;
        final matchConfigChanges = RegExp(
          r'android:configChanges="([^"]+)"',
        ).firstMatch(tagActivity);
        expect(
          matchConfigChanges,
          isNotNull,
          reason: '.MainActivity deve declarar android:configChanges.',
        );
        final flags = matchConfigChanges!.group(1)!.split('|').toSet();
        expect(
          flags,
          containsAll(const <String>['locale', 'layoutDirection']),
          reason:
              '.MainActivity deve manter locale|layoutDirection em android:configChanges para reagir via didChangeLocales sem recriar a Activity.',
        );
      },
    );

    test(
      'res/xml/locales_config.xml espelha 1:1 as 9 tags BCP 47 de catalogoIdiomasOficiaisAresta sem duplicatas',
      () {
        final arquivoLocales = File(
          'android/app/src/main/res/xml/locales_config.xml',
        );
        expect(
          arquivoLocales.existsSync(),
          isTrue,
          reason: 'Arquivo obrigatório res/xml/locales_config.xml ausente.',
        );

        final semComentarios = _removerComentariosXml(
          arquivoLocales.readAsStringSync(),
        );
        expect(semComentarios, contains('<locale-config'));
        expect(semComentarios, contains('</locale-config>'));

        final declarados = RegExp(r'<locale\s+android:name="([^"]+)"\s*/?>')
            .allMatches(semComentarios)
            .map((m) => m.group(1)!.trim())
            .toList();
        final esperados = catalogoIdiomasOficiaisAresta
            .map((meta) => meta.codigoBcp47)
            .toList();

        expect(
          declarados.toSet().length,
          equals(declarados.length),
          reason: 'res/xml/locales_config.xml possui locales duplicados.',
        );
        expect(
          declarados,
          equals(esperados),
          reason:
              'res/xml/locales_config.xml deve corresponder exatamente às 9 tags BCP 47 de catalogoIdiomasOficiaisAresta.',
        );
      },
    );
  });
}
