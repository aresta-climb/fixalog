// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';
import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/proto/protos/wizard.pb.dart';
import 'package:fixalog/core/services/protocol_parser.dart';

/// Coleta recursivamente todas as chaves folha de um [YamlMap] preservando o caminho
/// pontuado (ex.: `geracao.statusSucesso`) e separando mapas `(plural)` em seus valores.
Map<String, dynamic> _achatarYaml(YamlMap mapa, [String prefixo = '']) {
  final resultado = <String, dynamic>{};
  for (final entrada in mapa.entries) {
    final chaveBruta = entrada.key.toString();
    final ehPlural = chaveBruta.endsWith('(plural)');
    final chaveLimpa = ehPlural
        ? chaveBruta.substring(0, chaveBruta.length - '(plural)'.length)
        : chaveBruta;
    final caminho = prefixo.isEmpty ? chaveLimpa : '$prefixo.$chaveLimpa';
    final valor = entrada.value;

    if (ehPlural) {
      expect(
        valor,
        isA<YamlMap>(),
        reason: 'Chave plural "$caminho" deve mapear para formas CLDR.',
      );
      resultado['$caminho(plural)'] = {
        for (final forma in (valor as YamlMap).entries)
          forma.key.toString(): forma.value.toString(),
      };
    } else if (valor is YamlMap) {
      resultado.addAll(_achatarYaml(valor, caminho));
    } else {
      resultado[caminho] = valor?.toString() ?? '';
    }
  }
  return resultado;
}

Set<String> _extrairPlaceholders(String texto) {
  final regex = RegExp(r'\{([a-zA-Z0-9_]+)\}');
  return regex.allMatches(texto).map((m) => m.group(1)!).toSet();
}

void main() {
  const modulosEsperados = <String>[
    'comum',
    'termos',
    'identidade',
    'navegacao',
    'protocolos',
    'historico',
    'wizard',
    'relatorios',
    'configuracoes',
  ];

  String pastaLocaleSlang(String codigo) => codigo == 'pt' ? 'pt-BR' : codigo;

  group('Paridade de Localização (slang .i18n.yaml)', () {
    test(
      'todos os 9 idiomas de idiomasOficiaisAresta possuem os 9 módulos .i18n.yaml com paridade de chaves, placeholders, plurais CLDR e sem valores vazios',
      () {
        expect(idiomasOficiaisAresta, hasLength(9));
        expect(
          File('l10n.yaml').existsSync(),
          isFalse,
          reason: 'Arquivo legado l10n.yaml deve ser removido no corte limpo para slang.',
        );
        expect(
          Directory('lib/core/l10n/arb').existsSync(),
          isFalse,
          reason: 'Diretório legado lib/core/l10n/arb deve ser removido no corte limpo.',
        );
        expect(
          File('lib/core/l10n/generated/app_localizations.dart').existsSync(),
          isFalse,
          reason: 'app_localizations.dart legado deve ser removido.',
        );

        final dirI18n = Directory('lib/core/l10n/i18n');
        expect(dirI18n.existsSync(), isTrue);

        const formasCldrArabe = <String>{
          'zero',
          'one',
          'two',
          'few',
          'many',
          'other',
        };

        for (final modulo in modulosEsperados) {
          final arqBase = File('lib/core/l10n/i18n/pt-BR/$modulo.i18n.yaml');
          expect(
            arqBase.existsSync(),
            isTrue,
            reason: 'Módulo base pt-BR/$modulo.i18n.yaml ausente.',
          );
          final mapaBase = _achatarYaml(
            loadYaml(arqBase.readAsStringSync()) as YamlMap,
          );
          expect(mapaBase, isNotEmpty);

          for (final codigo in idiomasOficiaisAresta) {
            final pasta = pastaLocaleSlang(codigo);
            final arq = File('lib/core/l10n/i18n/$pasta/$modulo.i18n.yaml');
            expect(
              arq.existsSync(),
              isTrue,
              reason: 'Arquivo $pasta/$modulo.i18n.yaml ausente.',
            );

            final mapa = _achatarYaml(
              loadYaml(arq.readAsStringSync()) as YamlMap,
            );
            final faltantes = mapaBase.keys.toSet().difference(
              mapa.keys.toSet(),
            );
            final excedentes = mapa.keys.toSet().difference(
              mapaBase.keys.toSet(),
            );
            expect(
              faltantes,
              isEmpty,
              reason:
                  'Chaves faltantes em $pasta/$modulo.i18n.yaml: ${faltantes.join(', ')}',
            );
            expect(
              excedentes,
              isEmpty,
              reason:
                  'Chaves excedentes em $pasta/$modulo.i18n.yaml: ${excedentes.join(', ')}',
            );

            for (final chave in mapaBase.keys) {
              final valorBase = mapaBase[chave];
              final valorIdioma = mapa[chave];

              if (chave.endsWith('(plural)')) {
                final formasBase = valorBase as Map<String, String>;
                final formasIdioma = valorIdioma as Map<String, String>;

                expect(
                  formasIdioma.containsKey('other'),
                  isTrue,
                  reason:
                      'Chave plural "$chave" em $pasta/$modulo.i18n.yaml precisa da forma "other".',
                );
                if (codigo == 'ar') {
                  expect(
                    formasIdioma.keys.toSet(),
                    containsAll(formasCldrArabe),
                    reason:
                        'Chave plural "$chave" em ar/$modulo.i18n.yaml deve conter as 6 formas CLDR do Árabe.',
                  );
                }

                final placeholdersBaseOther = _extrairPlaceholders(
                  formasBase['other']!,
                );
                final placeholdersIdiomaOther = _extrairPlaceholders(
                  formasIdioma['other']!,
                );
                expect(
                  placeholdersIdiomaOther,
                  equals(placeholdersBaseOther),
                  reason:
                      'Placeholders divergentes na forma "other" de "$chave" em $pasta/$modulo.i18n.yaml.',
                );

                for (final forma in formasIdioma.entries) {
                  expect(
                    forma.value.trim(),
                    isNotEmpty,
                    reason:
                        'Forma plural "${forma.key}" de "$chave" vazia em $pasta/$modulo.i18n.yaml.',
                  );
                }
              } else {
                final strBase = valorBase as String;
                final strIdioma = valorIdioma as String;
                expect(
                  strIdioma.trim(),
                  isNotEmpty,
                  reason:
                      'Chave "$chave" está vazia em $pasta/$modulo.i18n.yaml.',
                );
                expect(
                  _extrairPlaceholders(strIdioma),
                  equals(_extrairPlaceholders(strBase)),
                  reason:
                      'Placeholders divergentes em "$chave" ($pasta/$modulo.i18n.yaml).',
                );
              }
            }
          }
        }
      },
    );

    test(
      'código Dart gerado pelo slang existe para os 9 idiomas, instancia todos sem erro e não possui chaves órfãs fora de lib/',
      () {
        expect(
          File('lib/core/l10n/generated/strings.g.dart').existsSync(),
          isTrue,
          reason: 'strings.g.dart ausente. Execute dart run slang.',
        );
        for (final codigo in idiomasOficiaisAresta) {
          final sufixo = codigo == 'pt' ? 'pt_BR' : codigo;
          expect(
            File('lib/core/l10n/generated/strings_$sufixo.g.dart').existsSync(),
            isTrue,
            reason: 'Arquivo gerado strings_$sufixo.g.dart ausente.',
          );
          final tr = ResolvedorIdioma.obterTraducoesPorCodigo(codigo);
          expect(tr.configuracoes.seletorIdiomaTitulo.trim(), isNotEmpty);
        }

        // Verifica que todas as chaves definidas em pt-BR são realmente consumidas em lib/
        final arquivosProducao = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) =>
                  f.path.endsWith('.dart') &&
                  !f.path.contains('${Platform.pathSeparator}generated${Platform.pathSeparator}'),
            )
            .map((f) => f.readAsStringSync())
            .toList(growable: false);

        final orfas = <String>[];
        for (final modulo in modulosEsperados) {
          final arqBase = File('lib/core/l10n/i18n/pt-BR/$modulo.i18n.yaml');
          final mapaBase = _achatarYaml(
            loadYaml(arqBase.readAsStringSync()) as YamlMap,
          );
          for (final chaveBruta in mapaBase.keys) {
            final caminho = chaveBruta.replaceAll('(plural)', '');
            final segmentoFinal = caminho.split('.').last;
            final caminhoCompleto = '$modulo.$caminho';
            final usada = arquivosProducao.any(
              (conteudo) =>
                  conteudo.contains('.$caminhoCompleto') ||
                  (conteudo.contains('.$modulo') &&
                      conteudo.contains('.$segmentoFinal')),
            );
            if (!usada) {
              orfas.add(caminhoCompleto);
            }
          }
        }

        expect(
          orfas,
          isEmpty,
          reason:
              'Chaves órfãs encontradas nos arquivos .i18n.yaml sem uso em lib/: ${orfas.join(', ')}',
        );
      },
    );
  });

  group('Paridade dos Documentos Legais Multilíngues', () {
    test(
      'pt-BR reside na raiz sem pasta pt/ duplicada e os demais 8 idiomas possuem termos, política, âncora (#privacy-policy) e aviso de prevalência pt-BR',
      () {
        expect(
          Directory('legal/repo/public/docs/pt').existsSync(),
          isFalse,
          reason:
              'Pasta duplicada legal/repo/public/docs/pt não deve existir; a raiz é o pt-BR canônico.',
        );

        final termosRaiz = File('legal/repo/public/docs/termos-de-uso-fixalog.md');
        final politicaRaiz = File(
          'legal/repo/public/docs/politica-de-privacidade-fixalog.md',
        );
        expect(termosRaiz.existsSync(), isTrue);
        expect(politicaRaiz.existsSync(), isTrue);
        expect(
          termosRaiz.readAsStringSync(),
          contains('/politica-de-privacidade-fixalog'),
        );
        expect(politicaRaiz.readAsStringSync().trim(), isNotEmpty);

        const avisosPrevalencia = <String, String>{
          'en': 'Brazilian Portuguese (pt-BR)',
          'es': 'portugués de Brasil (pt-BR)',
          'fr': 'portugais brésilien (pt-BR)',
          'de': 'brasilianischem Portugiesisch (pt-BR)',
          'it': 'portoghese brasiliano (pt-BR)',
          'nl': 'Braziliaans Portugees (pt-BR)',
          'ar': 'البرتغالية البرازيلية (pt-BR)',
          'ja': 'ブラジルポルトガル語（pt-BR）',
        };

        for (final locale in idiomasOficiaisAresta.where((l) => l != 'pt')) {
          final arqTermos = File(
            'legal/repo/public/docs/$locale/termos-de-uso-fixalog.md',
          );
          final arqPolitica = File(
            'legal/repo/public/docs/$locale/politica-de-privacidade-fixalog.md',
          );

          expect(
            arqTermos.existsSync(),
            isTrue,
            reason: 'Arquivo de Termos de Uso ausente para o idioma "$locale".',
          );
          expect(
            arqPolitica.existsSync(),
            isTrue,
            reason:
                'Arquivo de Política de Privacidade ausente para o idioma "$locale".',
          );

          final conteudoTermos = arqTermos.readAsStringSync().trim();
          final conteudoPolitica = arqPolitica.readAsStringSync().trim();
          final avisoEsperado = avisosPrevalencia[locale]!;

          expect(conteudoTermos, isNotEmpty);
          expect(
            conteudoTermos,
            contains('(#privacy-policy)'),
            reason:
                'O arquivo de Termos em "$locale" deve conter o link canônico (#privacy-policy).',
          );
          expect(
            conteudoTermos,
            contains(avisoEsperado),
            reason:
                'O arquivo de Termos em "$locale" deve conter aviso de prevalência da versão em pt-BR.',
          );
          expect(conteudoPolitica, isNotEmpty);
          expect(
            conteudoPolitica,
            contains(avisoEsperado),
            reason:
                'A Política de Privacidade em "$locale" deve conter aviso de prevalência da versão em pt-BR.',
          );
        }
      },
    );
  });

  group('Paridade dos Dicionários de Protocolos YAML (i18n)', () {
    test(
      'todos os 5 protocolos estruturais em assets/protocols/ possuem dicionários completos nos 9 idiomas (45 arquivos) para blocos, conteúdos, ramos, tipos de ação e opções',
      () {
        final dirProtocolos = Directory('assets/protocols');
        final arquivosEstruturais = dirProtocolos
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.yaml'))
            .toList();

        expect(arquivosEstruturais.length, greaterThanOrEqualTo(5));

        var totalDicionariosValidados = 0;

        for (final arqProto in arquivosEstruturais) {
          final proto = ProtocolParser.fromYaml(arqProto.readAsStringSync());
          final idProto = proto.id;

          final idsBlocos = proto.blocos.map((b) => b.id).toSet();
          final idsConteudos = <String>{};
          final idsRamos = <String>{};
          final idsTiposAcao = <String>{};
          final valoresOpcoes = <String>{};

          void inspecionarSteps(List<Step> steps) {
            for (final step in steps) {
              for (final c in step.conteudos) {
                idsConteudos.add(c.id);
                final tipo = c.whichTipo();
                if (tipo == ConteudoStep_Tipo.campoSimples) {
                  for (final op in c.campoSimples.opcoes) {
                    valoresOpcoes.add(op.valor);
                  }
                } else if (tipo == ConteudoStep_Tipo.selecaoRamo) {
                  for (final r in c.selecaoRamo.ramos) {
                    idsRamos.add(r.id);
                    inspecionarSteps(r.steps);
                  }
                } else if (tipo == ConteudoStep_Tipo.listaAcoes) {
                  for (final t in c.listaAcoes.tiposDisponiveis) {
                    idsTiposAcao.add(t.id);
                    inspecionarSteps(t.steps);
                  }
                }
              }
            }
          }

          for (final bloco in proto.blocos) {
            inspecionarSteps(bloco.steps);
          }

          for (final locale in idiomasOficiaisAresta) {
            final arqI18n = File(
              'assets/protocols/i18n/$locale/$idProto.yaml',
            );
            expect(
              arqI18n.existsSync(),
              isTrue,
              reason:
                  'Dicionário de protocolo ausente: assets/protocols/i18n/$locale/$idProto.yaml',
            );
            totalDicionariosValidados++;

            final docI18n = loadYaml(arqI18n.readAsStringSync()) as YamlMap;
            final protoI18n = docI18n['protocolo'] as YamlMap?;
            expect(
              protoI18n?['nome']?.toString().trim(),
              isNotEmpty,
              reason: 'protocolo.nome ausente em $locale/$idProto.yaml',
            );

            final blocosI18n = (docI18n['blocos'] as YamlMap?) ?? YamlMap();
            for (final bid in idsBlocos) {
              final bMap = blocosI18n[bid] as YamlMap?;
              expect(
                bMap?['titulo']?.toString().trim(),
                isNotEmpty,
                reason:
                    'Bloco "$bid" sem título traduzido em $locale/$idProto.yaml',
              );
            }

            final conteudosI18n =
                (docI18n['conteudos'] as YamlMap?) ?? YamlMap();
            for (final cid in idsConteudos) {
              final cMap = conteudosI18n[cid] as YamlMap?;
              expect(
                cMap,
                isNotNull,
                reason: 'Conteúdo "$cid" ausente em $locale/$idProto.yaml',
              );
              final texto =
                  (cMap!['label'] ?? cMap['titulo'])?.toString().trim() ?? '';
              expect(
                texto,
                isNotEmpty,
                reason:
                    'Conteúdo "$cid" sem label/titulo em $locale/$idProto.yaml',
              );
            }

            final ramosI18n = (docI18n['ramos'] as YamlMap?) ?? YamlMap();
            for (final rid in idsRamos) {
              final rMap = ramosI18n[rid] as YamlMap?;
              expect(
                rMap?['label']?.toString().trim(),
                isNotEmpty,
                reason:
                    'Ramo "$rid" sem label traduzido em $locale/$idProto.yaml',
              );
            }

            final tiposI18n = (docI18n['tipos_acao'] as YamlMap?) ?? YamlMap();
            for (final tid in idsTiposAcao) {
              final tMap = tiposI18n[tid] as YamlMap?;
              expect(
                tMap?['label']?.toString().trim(),
                isNotEmpty,
                reason:
                    'Tipo de ação "$tid" sem label traduzido em $locale/$idProto.yaml',
              );
            }

            final opcoesI18n = (docI18n['opcoes'] as YamlMap?) ?? YamlMap();
            for (final valOp in valoresOpcoes) {
              final opMap = opcoesI18n[valOp] as YamlMap?;
              expect(
                opMap?['label']?.toString().trim(),
                isNotEmpty,
                reason:
                    'Opção "$valOp" sem label traduzido em $locale/$idProto.yaml',
              );
            }

            final protoTraduzido = ProtocolParser.fromYaml(
              arqProto.readAsStringSync(),
              codigoIdioma: locale,
            );
            expect(protoTraduzido.nome.trim(), isNotEmpty);
            for (final b in protoTraduzido.blocos) {
              expect(
                b.titulo.trim(),
                isNotEmpty,
                reason:
                    'Bloco "${b.id}" gerou titulo vazio em $locale/$idProto',
              );
              for (final s in b.steps) {
                for (final c in s.conteudos) {
                  if (c.whichTipo() == ConteudoStep_Tipo.instrucao) {
                    expect(
                      c.instrucao.titulo.trim(),
                      isNotEmpty,
                      reason:
                          'Instrução "${c.id}" gerou título vazio em $locale/$idProto',
                    );
                    expect(
                      c.instrucao.corpo.trim(),
                      isNotEmpty,
                      reason:
                          'Instrução "${c.id}" gerou corpo vazio em $locale/$idProto',
                    );
                  } else if (c.whichTipo() == ConteudoStep_Tipo.campoSimples) {
                    expect(
                      c.campoSimples.label.trim(),
                      isNotEmpty,
                      reason:
                          'Campo "${c.id}" gerou label vazio em $locale/$idProto',
                    );
                  }
                }
              }
            }
          }
        }

        expect(totalDicionariosValidados, equals(45));
      },
    );
  });
}
