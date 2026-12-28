// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../contratos/idiomas_oficiais.g.dart';
import '../models/local/app_config_record.dart';
import '../services/banco_dados_local.dart';
import '../services/sincronizador_idioma_perfil.dart';
import 'generated/strings.g.dart';

/// Metadados de um idioma oficialmente suportado pelo Fixalog.
class OpcaoIdiomaSuportado {
  /// Código ISO 639-1 em minúsculas (ex.: `'pt'`, `'en'`, `'it'`, `'nl'`, `'ar'`, `'ja'`).
  final String codigo;

  /// Tag IETF BCP 47 canônica derivada de `catalogoIdiomasOficiaisAresta` (ex.: `'pt-BR'`, `'en'`, `'ar'`).
  final String codigoBcp47;

  /// Nome nativo autodescritivo para exibição no seletor de idioma.
  final String nomeNativo;

  /// Locale correspondente no motor compilado `slang`.
  final AppLocale appLocale;

  /// Indica se a escrita deste idioma segue a direção da direita para a esquerda (RTL).
  final bool ehRtl;

  const OpcaoIdiomaSuportado({
    required this.codigo,
    required this.codigoBcp47,
    required this.nomeNativo,
    required this.appLocale,
    this.ehRtl = false,
  });

  /// Instância de [Locale] correspondente ao [codigo].
  Locale get locale => Locale(codigo);
}

/// Serviço puro de resolução, cache O(1) de traduções `slang` e catálogo canônico
/// dos 9 idiomas oficiais do ecossistema Aresta (`catalogoIdiomasOficiaisAresta`).
///
/// Aplica a ordem de prioridade:
/// 1. Preferência explícita salva pelo usuário no SQLite (`idioma_preferido`);
/// 2. Primeiro idioma suportado na lista ordenada de idiomas preferidos do SO (`PlatformDispatcher.instance.locales`);
/// 3. Fallback global para Inglês (`Locale('en')`).
class ResolvedorIdioma {
  /// Idioma de fallback global quando o idioma do sistema não é suportado.
  static const Locale localeFallback = Locale('en');

  static const Map<String, AppLocale> _appLocalePorCodigo = {
    'pt': AppLocale.ptBr,
    'en': AppLocale.en,
    'es': AppLocale.es,
    'fr': AppLocale.fr,
    'de': AppLocale.de,
    'it': AppLocale.it,
    'nl': AppLocale.nl,
    'ja': AppLocale.ja,
    'ar': AppLocale.ar,
  };

  static final Map<String, OpcaoIdiomaSuportado> _metadadosPorCodigo =
      Map<String, OpcaoIdiomaSuportado>.unmodifiable({
        for (final meta in catalogoIdiomasOficiaisAresta)
          meta.codigoBase: OpcaoIdiomaSuportado(
            codigo: meta.codigoBase,
            codigoBcp47: meta.codigoBcp47,
            nomeNativo: meta.nomeAutonimo,
            appLocale: _appLocalePorCodigo[meta.codigoBase]!,
            ehRtl: meta.ehRtl,
          ),
      });

  /// Catálogo imutável dos 9 idiomas suportados, derivado estritamente de [catalogoIdiomasOficiaisAresta].
  static final List<OpcaoIdiomaSuportado> idiomasSuportados =
      List<OpcaoIdiomaSuportado>.unmodifiable(
        catalogoIdiomasOficiaisAresta.map(
          (meta) => _metadadosPorCodigo[meta.codigoBase]!,
        ),
      );

  static String _resolverPluralPt(
    num n, {
    String? zero,
    String? one,
    String? two,
    String? few,
    String? many,
    String? other,
  }) {
    if (n == 0) return zero ?? other ?? '';
    if (n == 1) return one ?? other ?? '';
    return other ?? '';
  }

  static bool _pluralResolverRegistrado = false;

  /// Garante o registro idempotente do [PluralResolver] de Português no `slang`,
  /// evitando alertas de runtime em `AppLocale.ptBr` tanto na UI quanto em testes.
  static void garantirPluralResolverRegistrado() {
    if (_pluralResolverRegistrado) return;
    LocaleSettings.setPluralResolverSync(
      language: 'pt',
      cardinalResolver: _resolverPluralPt,
    );
    _pluralResolverRegistrado = true;
  }

  /// Cache estático imutável com todas as 9 árvores [Translations] pré-construídas
  /// para acesso síncrono O(1) sem alocações por frame e seguro fora de `BuildContext`.
  static final Map<AppLocale, Translations> _cacheTraducoes =
      Map<AppLocale, Translations>.unmodifiable(<AppLocale, Translations>{
        for (final locale in AppLocale.values)
          locale: locale == AppLocale.ptBr
              ? locale.buildSync(cardinalResolver: _resolverPluralPt)
              : locale.buildSync(),
      });

  /// Lista de [Locale] suportados para configuração do `MaterialApp`.
  static List<Locale> get localesSuportados =>
      idiomasSuportados.map((i) => i.locale).toList(growable: false);

  /// Verifica se um código de idioma ISO 639-1 pertence aos 9 idiomas suportados.
  static bool ehSuportado(String? codigo) {
    if (codigo == null) return false;
    final normalizado = codigo.trim().toLowerCase();
    return _metadadosPorCodigo.containsKey(normalizado);
  }

  /// Extrai o código primário de 2 letras suportado pelo Fixalog a partir de uma tag BCP-47
  /// (ex.: `'pt-BR'` -> `'pt'`, `'it-IT'` -> `'it'`, `'nl_NL'` -> `'nl'`), retornando `null` se não suportado.
  static String? extrairCodigoPrimarioSuportado(String? codigo) {
    if (codigo == null) return null;
    final primario = codigo.trim().split(RegExp(r'[-_]')).first.toLowerCase();
    return ehSuportado(primario) ? primario : null;
  }

  /// Retorna a [OpcaoIdiomaSuportado] correspondente ao [codigo] (aceitando tags BCP 47),
  /// ou a opção em Inglês (`en`) como fallback.
  static OpcaoIdiomaSuportado obterOpcaoPorCodigo(String? codigo) {
    final primario = extrairCodigoPrimarioSuportado(codigo);
    if (primario != null) {
      return _metadadosPorCodigo[primario]!;
    }
    return _metadadosPorCodigo['en']!;
  }

  /// Resolve o [Locale] ativo considerando a preferência salva e a lista ordenada [localesSistema].
  static Locale resolver({
    String? idiomaPreferidoSalvo,
    Iterable<Locale>? localesSistema,
  }) {
    final salvoPrimario = extrairCodigoPrimarioSuportado(idiomaPreferidoSalvo);
    if (salvoPrimario != null) {
      return Locale(salvoPrimario);
    }
    if (localesSistema != null) {
      for (final locale in localesSistema) {
        final sistemaPrimario = extrairCodigoPrimarioSuportado(
          locale.languageCode,
        );
        if (sistemaPrimario != null) {
          return Locale(sistemaPrimario);
        }
      }
    }
    return localeFallback;
  }

  /// Retorna a tag BCP 47 canônica para metadados de laudos EPUB 3 / XHTML
  /// (`'pt-BR'` para Português e o código primário para os demais idiomas, fallback `'en'`).
  static String obterTagBcp47Laudo(String? codigo) {
    return obterOpcaoPorCodigo(codigo).codigoBcp47;
  }

  /// Obtém a árvore tipada [Translations] do `slang` em cache estático O(1) para [locale].
  static Translations obterTraducoes(Locale? locale) {
    return obterTraducoesPorCodigo(locale?.languageCode);
  }

  /// Obtém a árvore tipada [Translations] do `slang` em cache estático O(1) a partir de [codigo]
  /// (aceita códigos curtos ou tags BCP 47; cai para `'en'` quando nulo/não suportado).
  static Translations obterTraducoesPorCodigo(String? codigo) {
    final opcao = obterOpcaoPorCodigo(codigo);
    return _cacheTraducoes[opcao.appLocale]!;
  }

  /// Sincroniza o estado global do `slang` ([LocaleSettings]) com o [locale] ativo.
  static void sincronizarLocaleSlang(Locale locale) {
    garantirPluralResolverRegistrado();
    final appLocale = obterOpcaoPorCodigo(locale.languageCode).appLocale;
    if (LocaleSettings.currentLocale != appLocale) {
      LocaleSettings.setLocaleSync(appLocale);
    }
  }

  /// Retorna o [Locale] efetivo do aplicativo diretamente de [idiomaAtivoProvider].
  static Locale obterLocaleEfetivo(BuildContext context, WidgetRef ref) {
    return ref.watch(idiomaAtivoProvider);
  }

  /// Obtém a instância [Translations] ativa para o [context] e [ref].
  static Translations obterTraducoesContexto(
    BuildContext context,
    WidgetRef ref,
  ) {
    return obterTraducoes(obterLocaleEfetivo(context, ref));
  }
}

/// Provedor da lista ordenada de [Locale]s preferidos reportados pelo sistema operacional
/// (sobrescrevível em testes).
final localesSistemaProvider = Provider<List<Locale>>((ref) {
  return PlatformDispatcher.instance.locales;
});

/// Armazena por [ProviderContainer] a última lista de [Locale]s recebida em runtime via
/// `didChangeLocales` (Android 13+ Per-App Language) para sobreviver a invalidações/rebuilds
/// de [idiomaAtivoProvider] sem reverter para os locales de cold start.
final _localesSistemaRuntimeProvider = StateProvider<List<Locale>?>(
  (ref) => null,
);

/// Controlador Riverpod que mantém o [Locale] ativo do aplicativo sincronizado com o [BancoDadosLocal].
class ControladorIdiomaAtivo extends Notifier<Locale> {
  bool _selecionadoManualmente = false;

  /// Indica se um idioma foi explicitamente configurado no banco ou selecionado em tempo de execução.
  bool get possuiPreferenciaExplicita => _selecionadoManualmente;

  @override
  Locale build() {
    ResolvedorIdioma.garantirPluralResolverRegistrado();
    final banco = ref.watch(bancoDadosLocalProvider);
    final localesSistema =
        ref.read(_localesSistemaRuntimeProvider) ??
        ref.watch(localesSistemaProvider);
    final config = banco?.obterConfiguracaoSync(1);
    final salvo = config?.idiomaPreferido;
    _selecionadoManualmente =
        ResolvedorIdioma.extrairCodigoPrimarioSuportado(salvo) != null;
    return ResolvedorIdioma.resolver(
      idiomaPreferidoSalvo: salvo,
      localesSistema: localesSistema,
    );
  }

  /// Reage em `O(1)` (sem I/O SQLite) às notificações de mudança de locale do SO
  /// (`WidgetsBindingObserver.didChangeLocales`, ex.: Idioma por Aplicativo no Android 13+),
  /// registrando os locales recebidos para sobreviver a rebuilds e preservando eventual
  /// preferência manual explícita escolhida no aplicativo.
  void sincronizarComLocalesSistema(List<Locale>? localesSistema) {
    final listaEfetiva = localesSistema ?? const <Locale>[];
    ref.read(_localesSistemaRuntimeProvider.notifier).state = listaEfetiva;
    if (_selecionadoManualmente) {
      return;
    }
    final novoLocale = ResolvedorIdioma.resolver(
      localesSistema: listaEfetiva,
    );
    if (state != novoLocale) {
      state = novoLocale;
      ResolvedorIdioma.sincronizarLocaleSlang(novoLocale);
    }
  }

  /// Adota localmente um idioma remoto suportado vindo de `public.perfis` (incluindo
  /// subtags BCP-47 como `'pt-BR'`, `'it-IT'` ou `'nl-NL'`) quando não há preferência
  /// explícita local, sem reescrever `public.perfis.idioma_preferido`.
  void adotarIdiomaRemoto(String codigoIdioma) {
    final codigoPrimario = ResolvedorIdioma.extrairCodigoPrimarioSuportado(
      codigoIdioma,
    );
    if (_selecionadoManualmente || codigoPrimario == null) {
      return;
    }
    final novoLocale = Locale(codigoPrimario);
    state = novoLocale;
    ResolvedorIdioma.sincronizarLocaleSlang(novoLocale);
  }

  /// Altera imediatamente o idioma ativo na interface, persiste a preferência na tabela
  /// `configuracao_app` e agenda sincronização em nuvem com *debounce*.
  Future<void> selecionarIdioma(String codigoIdioma) async {
    final novoLocale = ResolvedorIdioma.resolver(
      idiomaPreferidoSalvo: codigoIdioma,
    );
    _selecionadoManualmente = true;
    state = novoLocale;
    ResolvedorIdioma.sincronizarLocaleSlang(novoLocale);

    final banco = ref.read(bancoDadosLocalProvider);
    if (banco != null) {
      final configExistente =
          await banco.obterConfiguracao(1) ?? AppConfigRecord(id: 1);
      configExistente.idiomaPreferido = novoLocale.languageCode;
      await banco.salvarConfiguracao(configExistente);
    }

    ref
        .read(sincronizadorIdiomaPerfilProvider)
        .agendarSincronizacao(
          novoLocale.languageCode,
          possuiPreferenciaExplicitaLocal: true,
        );
  }
}

/// Provedor global do [Locale] ativo do Fixalog.
final idiomaAtivoProvider = NotifierProvider<ControladorIdiomaAtivo, Locale>(
  ControladorIdiomaAtivo.new,
);
