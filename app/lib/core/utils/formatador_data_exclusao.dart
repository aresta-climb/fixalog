// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Formata um timestamp UTC de agendamento de exclusão convertendo-o para o fuso
/// horário local do dispositivo no [locale] informado.
String formatarDataHoraExclusaoLocal(DateTime dataUtc, Locale locale) {
  final local = dataUtc.toLocal();
  return DateFormat.yMMMMd(locale.toLanguageTag()).add_Hm().format(local);
}
