// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';

/// Sobrescrita Riverpod explícita para testes de widget que exercitam fluxos em
/// Português (`pt-BR`) sem depender de desvios artificiais em código de produção.
Override get overrideLocalePtBr =>
    localesSistemaProvider.overrideWithValue(const <Locale>[Locale('pt', 'BR')]);

/// Cria uma sobrescrita Riverpod para o [locale] único do sistema desejado em testes.
Override criarOverrideLocaleSistema(Locale locale) =>
    localesSistemaProvider.overrideWithValue(<Locale>[locale]);

/// Cria uma sobrescrita Riverpod para a lista ordenada de [locales] do sistema em testes.
Override criarOverrideLocalesSistema(List<Locale> locales) =>
    localesSistemaProvider.overrideWithValue(locales);
