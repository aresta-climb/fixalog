// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/contratos/idiomas_oficiais.g.dart';
import 'package:fixalog/core/l10n/generated/strings.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/app_config_record.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';

void main() {
  group('ResolvedorIdioma — Resolução e Metadados dos 9 Idiomas', () {
    test(
      'expõe exatamente os 9 idiomas de idiomasOficiaisAresta com metadados e direção RTL apenas para Árabe',
      () {
        expect(
          ResolvedorIdioma.idiomasSuportados,
          hasLength(catalogoIdiomasOficiaisAresta.length),
        );
        expect(
          ResolvedorIdioma.localesSuportados.map((l) => l.languageCode).toList(),
          equals(idiomasOficiaisAresta),
        );
        for (var i = 0; i < catalogoIdiomasOficiaisAresta.length; i++) {
          final opcao = ResolvedorIdioma.idiomasSuportados[i];
          final canonico = catalogoIdiomasOficiaisAresta[i];
          expect(opcao.codigo, equals(canonico.codigoBase));
          expect(opcao.codigoBcp47, equals(canonico.codigoBcp47));
          expect(opcao.nomeNativo, equals(canonico.nomeAutonimo));
          expect(opcao.ehRtl, equals(canonico.ehRtl));
        }

        final arabe = ResolvedorIdioma.obterOpcaoPorCodigo('ar');
        expect(arabe.codigo, equals('ar'));
        expect(arabe.nomeNativo, equals('العربية'));
        expect(arabe.ehRtl, isTrue);
        expect(arabe.locale, equals(const Locale('ar')));
        expect(arabe.appLocale, equals(AppLocale.ar));

        final italiano = ResolvedorIdioma.obterOpcaoPorCodigo('it');
        expect(italiano.codigo, equals('it'));
        expect(italiano.nomeNativo, equals('Italiano'));
        expect(italiano.ehRtl, isFalse);
        expect(italiano.appLocale, equals(AppLocale.it));

        final holandes = ResolvedorIdioma.obterOpcaoPorCodigo('nl');
        expect(holandes.codigo, equals('nl'));
        expect(holandes.nomeNativo, equals('Nederlands'));
        expect(holandes.ehRtl, isFalse);
        expect(holandes.appLocale, equals(AppLocale.nl));

        final portugues = ResolvedorIdioma.obterOpcaoPorCodigo('pt');
        expect(portugues.ehRtl, isFalse);
        expect(portugues.nomeNativo, equals('Português'));
        expect(portugues.appLocale, equals(AppLocale.ptBr));

        final desconhecido = ResolvedorIdioma.obterOpcaoPorCodigo('zh');
        expect(desconhecido.codigo, equals('en'));
        expect(ResolvedorIdioma.obterOpcaoPorCodigo(null).codigo, equals('en'));
      },
    );

    test('prioriza idiomaPreferidoSalvo válido (incluindo tags BCP 47) sobre os locales do sistema', () {
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: 'JA',
          localesSistema: const [Locale('pt', 'BR')],
        ),
        equals(const Locale('ja')),
      );
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: 'it-IT',
          localesSistema: const [Locale('en', 'US')],
        ),
        equals(const Locale('it')),
      );
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: 'nl_NL',
          localesSistema: const [Locale('en', 'US')],
        ),
        equals(const Locale('nl')),
      );
    });

    test('adota o idioma do sistema operacional quando suportado e sem preferência salva', () {
      for (final codigo in idiomasOficiaisAresta) {
        final resolvido = ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: null,
          localesSistema: [Locale(codigo, 'XX')],
        );
        expect(resolvido, equals(Locale(codigo)));
      }
    });

    test('percorre toda a lista ordenada de locales do SO e escolhe o primeiro suportado', () {
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: null,
          localesSistema: const [Locale('ko', 'KR'), Locale('pt', 'BR')],
        ),
        equals(const Locale('pt')),
      );
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: null,
          localesSistema: const [
            Locale('zh', 'CN'),
            Locale('ru', 'RU'),
            Locale('nl', 'NL'),
            Locale('it', 'IT'),
          ],
        ),
        equals(const Locale('nl')),
      );
    });

    test('faz fallback para Inglês (en) quando idioma salvo e lista de locales do sistema não são suportados ou vazios', () {
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: null,
          localesSistema: const [Locale('zh', 'CN')],
        ),
        equals(const Locale('en')),
      );
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: 'ru',
          localesSistema: const [Locale('ko', 'KR'), Locale('sv', 'SE')],
        ),
        equals(const Locale('en')),
      );
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: null,
          localesSistema: const [],
        ),
        equals(const Locale('en')),
      );
      expect(
        ResolvedorIdioma.resolver(
          idiomaPreferidoSalvo: '   ',
          localesSistema: null,
        ),
        equals(const Locale('en')),
      );
    });

    test(
      'obterTraducoes e obterTraducoesPorCodigo usam cache estático O(1) e resolvem plurais de pt sem erro do slang',
      () {
        final saidas = <String>[];
        runZoned(
          () {
            final tPt1 = ResolvedorIdioma.obterTraducoes(const Locale('pt'));
            final tPt2 = ResolvedorIdioma.obterTraducoesPorCodigo('pt-BR');
            expect(identical(tPt1, tPt2), isTrue);

            expect(tPt1.comum.sim, equals('Sim'));
            expect(
              tPt1.wizard.minimoItensObrigatorios(n: 0),
              equals('Mínimo 0 itens obrigatórios.'),
            );
            expect(
              tPt1.wizard.minimoItensObrigatorios(n: 1),
              equals('Mínimo 1 item obrigatório.'),
            );
            expect(
              tPt1.wizard.minimoItensObrigatorios(n: 3),
              equals('Mínimo 3 itens obrigatórios.'),
            );
            expect(
              tPt1.wizard.midiaProcessando(n: 1),
              equals('PROCESSANDO MÍDIA...'),
            );
            expect(
              tPt1.wizard.midiaProcessando(n: 4),
              equals('PROCESSANDO 4 MÍDIAS...'),
            );

            final tIt = ResolvedorIdioma.obterTraducoesPorCodigo('it-IT');
            final tNl = ResolvedorIdioma.obterTraducoesPorCodigo('nl_NL');
            final tJa = ResolvedorIdioma.obterTraducoes(const Locale('ja'));
            final tAr = ResolvedorIdioma.obterTraducoes(const Locale('ar'));
            final tFallback = ResolvedorIdioma.obterTraducoes(
              const Locale('ko'),
            );

            expect(tIt.comum.sim, equals('Sì'));
            expect(tNl.comum.sim, equals('Ja'));
            expect(tJa.comum.sim, equals('はい'));
            expect(tAr.comum.sim, equals('نعم'));
            expect(tFallback.comum.sim, equals('Yes'));
            expect(
              ResolvedorIdioma.obterTraducoes(null).comum.sim,
              equals('Yes'),
            );

            // Plurais CLDR completos em Árabe (0, 1, 2, 3..10, 11..99, 100+)
            for (final n in [0, 1, 2, 5, 15, 100]) {
              expect(
                tAr.wizard.minimoItensObrigatorios(n: n).trim(),
                isNotEmpty,
              );
            }

            // Sincronização global do slang também funciona sem [slang] ERROR em pt-BR
            ResolvedorIdioma.sincronizarLocaleSlang(const Locale('pt', 'BR'));
            expect(
              t.wizard.minimoItensObrigatorios(n: 2),
              equals('Mínimo 2 itens obrigatórios.'),
            );

            for (final codigo in idiomasOficiaisAresta) {
              final tr = ResolvedorIdioma.obterTraducoesPorCodigo(codigo);
              expect(
                tr.identidade.erroSemContaDispositivoOidc.trim(),
                isNotEmpty,
              );
            }
          },
          zoneSpecification: ZoneSpecification(
            print: (_, _, _, line) => saidas.add(line),
          ),
        );

        expect(
          saidas.where((s) => s.contains('[slang] ERROR')),
          isEmpty,
          reason:
              'PluralResolver de pt não pode emitir [slang] ERROR: $saidas',
        );
      },
    );

    test('obterTagBcp47Laudo retorna pt-BR para pt e código canônico para os demais idiomas', () {
      expect(ResolvedorIdioma.obterTagBcp47Laudo('pt'), equals('pt-BR'));
      expect(ResolvedorIdioma.obterTagBcp47Laudo('pt-BR'), equals('pt-BR'));
      expect(ResolvedorIdioma.obterTagBcp47Laudo('it-IT'), equals('it'));
      expect(ResolvedorIdioma.obterTagBcp47Laudo('nl_NL'), equals('nl'));
      expect(ResolvedorIdioma.obterTagBcp47Laudo('ar-SA'), equals('ar'));
      expect(ResolvedorIdioma.obterTagBcp47Laudo('ko-KR'), equals('en'));
      expect(ResolvedorIdioma.obterTagBcp47Laudo(null), equals('en'));
    });
  });

  group('idiomaAtivoProvider — Sincronização com BancoDadosLocal', () {
    test(
      'inicializa com preferência salva no SQLite e persiste trocas de idioma preservando versão dos termos',
      () async {
        final banco = await BancoDadosLocal.abrirEmMemoria();
        addTearDown(() async => await banco.fechar());

        await banco.salvarConfiguracao(
          AppConfigRecord(
            id: 1,
            acceptedTermsVersion: 5,
            idiomaPreferido: 'it',
          ),
        );

        final container = ProviderContainer(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(banco),
            localesSistemaProvider.overrideWithValue(const [Locale('pt', 'BR')]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(idiomaAtivoProvider), equals(const Locale('it')));

        await container.read(idiomaAtivoProvider.notifier).selecionarIdioma('nl');
        expect(container.read(idiomaAtivoProvider), equals(const Locale('nl')));

        final configSalva = await banco.obterConfiguracao(1);
        expect(configSalva, isNotNull);
        expect(configSalva!.idiomaPreferido, equals('nl'));
        expect(configSalva.versaoTermosAceita, equals(5));
      },
    );

    test(
      'cria registro de configuração no SQLite ao selecionar idioma quando o banco ainda estava vazio',
      () async {
        final banco = await BancoDadosLocal.abrirEmMemoria();
        addTearDown(() async => await banco.fechar());

        final container = ProviderContainer(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(banco),
            localesSistemaProvider.overrideWithValue(const [Locale('fr', 'FR')]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(idiomaAtivoProvider), equals(const Locale('fr')));

        await container.read(idiomaAtivoProvider.notifier).selecionarIdioma('de');
        expect(container.read(idiomaAtivoProvider), equals(const Locale('de')));
        expect(banco.obterConfiguracaoSync()?.idiomaPreferido, equals('de'));
      },
    );

    test(
      'opera em memória mesmo quando bancoDadosLocalProvider é nulo e usa locale padrão da plataforma',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final localeInicial = container.read(idiomaAtivoProvider);
        expect(
          ResolvedorIdioma.ehSuportado(localeInicial.languageCode),
          isTrue,
        );

        await container.read(idiomaAtivoProvider.notifier).selecionarIdioma('ja');
        expect(container.read(idiomaAtivoProvider), equals(const Locale('ja')));
      },
    );

    test('extrairCodigoPrimarioSuportado extrai prefixo BCP-47 nos 9 idiomas e retorna null para não suportados', () {
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('pt-BR'), equals('pt'));
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('es_AR'), equals('es'));
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('JA'), equals('ja'));
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('it-IT'), equals('it'));
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('nl_NL'), equals('nl'));
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('ar-SA'), equals('ar'));
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado('ko-KR'), isNull);
      expect(ResolvedorIdioma.extrairCodigoPrimarioSuportado(null), isNull);
    });

    test('adotarIdiomaRemoto ignora códigos não suportados pelo Fixalog', () {
      final container = ProviderContainer(
        overrides: [
          localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
        ],
      );
      addTearDown(container.dispose);

      container.read(idiomaAtivoProvider.notifier).adotarIdiomaRemoto('ko');

      expect(container.read(idiomaAtivoProvider), equals(const Locale('en')));
    });

    test('adotarIdiomaRemoto aplica idioma suportado (incluindo it e nl) com ou sem subtag BCP-47 sem marcar preferência explícita', () {
      final container = ProviderContainer(
        overrides: [
          localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(idiomaAtivoProvider.notifier);
      notifier.adotarIdiomaRemoto('it-IT');
      expect(container.read(idiomaAtivoProvider), equals(const Locale('it')));
      expect(notifier.possuiPreferenciaExplicita, isFalse);

      notifier.adotarIdiomaRemoto('nl-NL');
      expect(container.read(idiomaAtivoProvider), equals(const Locale('nl')));
      expect(notifier.possuiPreferenciaExplicita, isFalse);
    });

    test('adotarIdiomaRemoto não sobrescreve preferência explícita manual do usuário', () async {
      final container = ProviderContainer(
        overrides: [
          localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(idiomaAtivoProvider.notifier);
      await notifier.selecionarIdioma('fr');
      notifier.adotarIdiomaRemoto('nl');

      expect(container.read(idiomaAtivoProvider), equals(const Locale('fr')));
    });

    test(
      'idiomaAtivoProvider seleciona primeiro idioma suportado na lista de localesSistemaProvider quando sem preferência salva',
      () {
        final container = ProviderContainer(
          overrides: [
            localesSistemaProvider.overrideWithValue(const [
              Locale('ko', 'KR'),
              Locale('pt', 'BR'),
              Locale('es', 'ES'),
            ]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(idiomaAtivoProvider), equals(const Locale('pt')));
      },
    );

    test(
      'localesSistemaProvider expõe diretamente PlatformDispatcher.instance.locales sem override',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        expect(
          container.read(localesSistemaProvider),
          equals(PlatformDispatcher.instance.locales),
        );
        expect(
          container.read(idiomaAtivoProvider),
          equals(
            ResolvedorIdioma.resolver(
              localesSistema: PlatformDispatcher.instance.locales,
            ),
          ),
        );
      },
    );

    test(
      'sincronizarComLocalesSistema atualiza o idioma em O(1), sobrevive a rebuilds do provider, preserva escolha explícita e reseta _selecionadoManualmente quando salvo vira nulo',
      () async {
        final banco = await BancoDadosLocal.abrirEmMemoria();
        addTearDown(() async => await banco.fechar());

        final container = ProviderContainer(
          overrides: [
            bancoDadosLocalProvider.overrideWithValue(banco),
            localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(idiomaAtivoProvider), equals(const Locale('en')));

        final notifier = container.read(idiomaAtivoProvider.notifier);
        notifier.sincronizarComLocalesSistema(const [Locale('ar', 'SA')]);
        expect(container.read(idiomaAtivoProvider), equals(const Locale('ar')));
        expect(notifier.possuiPreferenciaExplicita, isFalse);

        // Rebuild/invalidação do provider preserva o último locale recebido em runtime (não volta ao cold start 'en')
        container.invalidate(idiomaAtivoProvider);
        expect(container.read(idiomaAtivoProvider), equals(const Locale('ar')));

        // Escolha manual explícita prevalece sobre mudanças posteriores do SO
        await container
            .read(idiomaAtivoProvider.notifier)
            .selecionarIdioma('ja');
        expect(container.read(idiomaAtivoProvider), equals(const Locale('ja')));
        container
            .read(idiomaAtivoProvider.notifier)
            .sincronizarComLocalesSistema(const [Locale('it', 'IT')]);
        expect(container.read(idiomaAtivoProvider), equals(const Locale('ja')));

        // Se o registro no banco voltar a ficar sem idiomaPreferido, rebuild reseta possuiPreferenciaExplicita para false e adota o último locale do SO ('it')
        await banco.salvarConfiguracao(
          AppConfigRecord(id: 1, idiomaPreferido: null),
        );
        container.invalidate(idiomaAtivoProvider);
        expect(container.read(idiomaAtivoProvider), equals(const Locale('it')));
        expect(
          container.read(idiomaAtivoProvider.notifier).possuiPreferenciaExplicita,
          isFalse,
        );
      },
    );

    testWidgets(
      'obterLocaleEfetivo e obterTraducoesContexto respeitam idiomaAtivoProvider mesmo em en_US sem delegates (sem hack de teste)',
      (tester) async {
        late Locale localeObtido;
        late Translations traducaoObtida;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              localesSistemaProvider.overrideWithValue(const [Locale('en', 'US')]),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  localeObtido = ResolvedorIdioma.obterLocaleEfetivo(context, ref);
                  traducaoObtida = ResolvedorIdioma.obterTraducoesContexto(
                    context,
                    ref,
                  );
                  return Text(traducaoObtida.comum.sim);
                },
              ),
            ),
          ),
        );

        expect(localeObtido, equals(const Locale('en')));
        expect(traducaoObtida.comum.sim, equals('Yes'));

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              localesSistemaProvider.overrideWithValue(const [Locale('it', 'IT')]),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  localeObtido = ResolvedorIdioma.obterLocaleEfetivo(context, ref);
                  traducaoObtida = ResolvedorIdioma.obterTraducoesContexto(
                    context,
                    ref,
                  );
                  return Text(traducaoObtida.comum.sim);
                },
              ),
            ),
          ),
        );

        expect(localeObtido, equals(const Locale('it')));
        expect(traducaoObtida.comum.sim, equals('Sì'));
      },
    );
  });
}
