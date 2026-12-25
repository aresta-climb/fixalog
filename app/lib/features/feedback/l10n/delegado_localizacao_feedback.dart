// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:feedback/feedback.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../core/l10n/generated/strings.g.dart';
import '../../../core/l10n/resolvedor_idioma.dart';

/// Implementação de [FeedbackLocalizations] alimentada pelo catálogo compilado `slang`,
/// garantindo cobertura integral dos 9 idiomas oficiais (incluindo Italiano e Holandês)
/// sem alertas de fallback em inglês do pacote `feedback`.
class LocalizacoesFeedbackFixalog extends FeedbackLocalizations {
  final Translations _traducoes;

  /// Cria as localizações do overlay de feedback a partir de [_traducoes].
  const LocalizacoesFeedbackFixalog(this._traducoes);

  @override
  String get submitButtonText => _traducoes.configuracoes.feedback.botaoEnviar;

  @override
  String get feedbackDescriptionText =>
      _traducoes.configuracoes.feedback.tituloSheet;

  @override
  String get navigate => _traducoes.configuracoes.feedback.navegar;

  @override
  String get draw => _traducoes.configuracoes.feedback.desenhar;
}

/// Delegado de localização para [BetterFeedback] integrado ao [ResolvedorIdioma] (`slang`).
class DelegadoLocalizacaoFeedback
    extends LocalizationsDelegate<FeedbackLocalizations> {
  /// Instância imutável compartilhada pela árvore raiz do aplicativo.
  static const DelegadoLocalizacaoFeedback instancia =
      DelegadoLocalizacaoFeedback();

  /// Construtor constante do delegado de localização de feedback.
  const DelegadoLocalizacaoFeedback();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<FeedbackLocalizations> load(Locale locale) {
    final traducoes = ResolvedorIdioma.obterTraducoes(locale);
    return SynchronousFuture<FeedbackLocalizations>(
      LocalizacoesFeedbackFixalog(traducoes),
    );
  }

  @override
  bool shouldReload(
    covariant LocalizationsDelegate<FeedbackLocalizations> old,
  ) => false;
}
