// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';

void main() {
  final localesIos = catalogoIdiomasOficiaisAresta
      .map((meta) => meta.codigoBcp47)
      .toList(growable: false);

  const chavesPermissao = <String>[
    'NSCameraUsageDescription',
    'NSMicrophoneUsageDescription',
    'NSPhotoLibraryUsageDescription',
    'NSPhotoLibraryAddUsageDescription',
    'NSLocationWhenInUseUsageDescription',
    'NSLocationAlwaysAndWhenInUseUsageDescription',
    'NSFaceIDUsageDescription',
  ];

  group('Localização Nativa iOS (InfoPlist.strings e Xcode)', () {
    test(
      'Info.plist declara CFBundleLocalizations nos 9 idiomas e mantém fallbacks raiz em inglês',
      () {
        final arquivoPlist = File('ios/Runner/Info.plist');
        expect(arquivoPlist.existsSync(), isTrue);
        final conteudo = arquivoPlist.readAsStringSync();

        final matchLocalizations = RegExp(
          r'<key>CFBundleLocalizations</key>\s*<array>([\s\S]*?)</array>',
        ).firstMatch(conteudo);
        expect(
          matchLocalizations,
          isNotNull,
          reason: 'Info.plist deve declarar CFBundleLocalizations.',
        );

        final declarados = RegExp(r'<string>([^<]+)</string>')
            .allMatches(matchLocalizations!.group(1)!)
            .map((m) => m.group(1)!.trim())
            .toList();
        expect(declarados.toSet(), equals(localesIos.toSet()));
        expect(declarados.length, equals(localesIos.length));

        for (final chave in chavesPermissao) {
          final matchChave = RegExp(
            '<key>$chave</key>\\s*<string>([^<]+)</string>',
          ).firstMatch(conteudo);
          expect(
            matchChave,
            isNotNull,
            reason: 'Chave $chave ausente no Info.plist raiz.',
          );
          final valor = matchChave!.group(1)!.trim();
          expect(valor, isNotEmpty);
          expect(
            valor.toLowerCase(),
            isNot(contains('precisamos')),
            reason:
                'Fallback raiz de $chave em Info.plist deve estar em inglês (developmentRegion = en).',
          );
        }
      },
    );

    test(
      'project.pbxproj vincula InfoPlist.strings com quotação OpenStep válida, IDs 24-hex únicos e cadeia PBX completa',
      () {
        final arquivoPbx = File('ios/Runner.xcodeproj/project.pbxproj');
        expect(arquivoPbx.existsSync(), isTrue);
        final conteudo = arquivoPbx.readAsStringSync();

        // 1. Unicidade de todos os IDs hexadecimais de 24 caracteres definidos em objects
        final definicoesId = RegExp(
          r'^\t\t([0-9A-F]{24})\s*(?:/\*.*?\*/\s*)?=\s*\{',
          multiLine: true,
        ).allMatches(conteudo).map((m) => m.group(1)!).toList();
        final vistos = <String>{};
        final duplicados = <String>[];
        for (final id in definicoesId) {
          if (!vistos.add(id)) duplicados.add(id);
        }
        expect(
          duplicados,
          isEmpty,
          reason: 'IDs duplicados no project.pbxproj: ${duplicados.join(', ')}',
        );

        // 2. Quotação OpenStep obrigatória para tokens com hífen (pt-BR)
        expect(
          RegExp(r'(?<!")pt-BR\.lproj/InfoPlist\.strings').hasMatch(conteudo),
          isFalse,
          reason:
              'pt-BR.lproj/InfoPlist.strings exige aspas duplas no formato OpenStep do Xcode.',
        );
        expect(
          conteudo,
          contains('name = "pt-BR"; path = "pt-BR.lproj/InfoPlist.strings";'),
        );

        // 3. Cadeia completa: PBXFileReference -> PBXVariantGroup -> PBXGroup (Runner) + PBXBuildFile -> PBXResourcesBuildPhase
        final idsFileRef = <String, String>{};
        for (final locale in localesIos) {
          final tokenNome = locale.contains('-') ? '"$locale"' : locale;
          final tokenPath = locale.contains('-')
              ? '"$locale.lproj/InfoPlist.strings"'
              : '$locale.lproj/InfoPlist.strings';
          final matchRef = RegExp(
            r'([0-9A-F]{24})\s*/\*[^*]*\*/\s*=\s*\{isa = PBXFileReference; lastKnownFileType = text\.plist\.strings; name = ' +
                RegExp.escape(tokenNome) +
                r'; path = ' +
                RegExp.escape(tokenPath) +
                r'; sourceTree = "<group>"; \};',
          ).firstMatch(conteudo);
          expect(
            matchRef,
            isNotNull,
            reason:
                'PBXFileReference inválido ou ausente para $locale em project.pbxproj.',
          );
          idsFileRef[locale] = matchRef!.group(1)!;
        }

        final matchVariant = RegExp(
          r'([0-9A-F]{24})\s*/\* InfoPlist\.strings \*/\s*=\s*\{\s*isa = PBXVariantGroup;\s*children = \(([\s\S]*?)\);\s*name = InfoPlist\.strings;\s*sourceTree = "<group>";\s*\};',
        ).firstMatch(conteudo);
        expect(
          matchVariant,
          isNotNull,
          reason: 'PBXVariantGroup InfoPlist.strings ausente em project.pbxproj.',
        );
        final variantId = matchVariant!.group(1)!;
        final variantChildren = matchVariant.group(2)!;
        for (final entry in idsFileRef.entries) {
          expect(
            variantChildren,
            contains(entry.value),
            reason:
                'PBXVariantGroup InfoPlist.strings não referencia ${entry.key} (${entry.value}).',
          );
        }

        final matchBuildFile = RegExp(
          r'([0-9A-F]{24})\s*/\* InfoPlist\.strings in Resources \*/\s*=\s*\{isa = PBXBuildFile; fileRef = ' +
              variantId +
              r'\s*/\* InfoPlist\.strings \*/; \};',
        ).firstMatch(conteudo);
        expect(
          matchBuildFile,
          isNotNull,
          reason: 'PBXBuildFile para InfoPlist.strings ausente em project.pbxproj.',
        );
        final buildFileId = matchBuildFile!.group(1)!;

        // PBXGroup Runner contém o PBXVariantGroup
        final matchRunnerGroup = RegExp(
          r'97C146F01CF9000F007C117D /\* Runner \*/ = \{[\s\S]*?children = \(([\s\S]*?)\);',
        ).firstMatch(conteudo);
        expect(matchRunnerGroup, isNotNull);
        expect(
          matchRunnerGroup!.group(1)!,
          contains(variantId),
          reason: 'PBXGroup Runner não inclui InfoPlist.strings ($variantId).',
        );

        // PBXResourcesBuildPhase de Runner contém o PBXBuildFile
        final matchResources = RegExp(
          r'97C146EC1CF9000F007C117D /\* Resources \*/ = \{[\s\S]*?files = \(([\s\S]*?)\);',
        ).firstMatch(conteudo);
        expect(matchResources, isNotNull);
        expect(
          matchResources!.group(1)!,
          contains(buildFileId),
          reason:
              'PBXResourcesBuildPhase de Runner não inclui InfoPlist.strings ($buildFileId).',
        );

        // knownRegions contém Base + os 9 locales (com "pt-BR" entre aspas)
        final matchKnownRegions = RegExp(
          r'knownRegions = \(([\s\S]*?)\);',
        ).firstMatch(conteudo);
        expect(matchKnownRegions, isNotNull);
        final regioes = matchKnownRegions!.group(1)!;
        expect(regioes, contains('\t\t\t\tBase,'));
        for (final locale in localesIos) {
          final esperado = locale.contains('-') ? '"$locale",' : '$locale,';
          expect(
            regioes,
            contains(esperado),
            reason: 'knownRegions não contém $esperado em project.pbxproj.',
          );
        }
      },
    );

    test(
      'Todos os 9 .lproj/InfoPlist.strings existem, seguem sintaxe estrita e definem as 7 chaves não vazias',
      () {
        final regexLinhaValida = RegExp(
          r'^"([A-Za-z0-9_]+)"\s*=\s*"((?:[^"\\]|\\.)+)";$',
        );

        for (final locale in localesIos) {
          final caminho = 'ios/Runner/$locale.lproj/InfoPlist.strings';
          final arquivo = File(caminho);
          expect(
            arquivo.existsSync(),
            isTrue,
            reason: 'Arquivo obrigatório ausente: $caminho',
          );

          final linhas = arquivo.readAsLinesSync();
          final chavesEncontradas = <String, String>{};
          for (var i = 0; i < linhas.length; i++) {
            final linha = linhas[i].trim();
            if (linha.isEmpty || linha.startsWith('//') || linha.startsWith('/*')) {
              continue;
            }
            final match = regexLinhaValida.firstMatch(linha);
            expect(
              match,
              isNotNull,
              reason: 'Sintaxe inválida em $caminho:${i + 1}: $linha',
            );
            final chave = match!.group(1)!;
            final valor = match.group(2)!.trim();
            expect(
              chavesEncontradas.containsKey(chave),
              isFalse,
              reason: 'Chave duplicada "$chave" em $caminho',
            );
            expect(
              valor,
              isNotEmpty,
              reason: 'Valor vazio para "$chave" em $caminho',
            );
            chavesEncontradas[chave] = valor;
          }

          expect(
            chavesEncontradas.keys.toSet(),
            equals(chavesPermissao.toSet()),
            reason:
                'Conjunto de chaves divergente em $caminho: ${chavesEncontradas.keys}',
          );
        }
      },
    );
  });
}
