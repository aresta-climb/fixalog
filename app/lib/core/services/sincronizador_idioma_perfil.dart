// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'autenticacao_nuvem_service.dart';
import 'registro_logger.dart';

/// Assinatura da rotina de sincronização remota de `idioma_preferido`.
typedef AoSincronizarIdiomaRemoto =
    Future<void> Function(
      String codigoIdioma, {
      required bool possuiPreferenciaExplicitaLocal,
    });

/// Coordena a sincronização de `public.perfis.idioma_preferido` com *debounce*
/// e política última-escrita-vence fora da camada de widgets.
class SincronizadorIdiomaPerfil {
  /// Intervalo padrão de *debounce* para coalescer trocas rápidas de idioma.
  static const Duration atrasoDebouncePadrao = Duration(milliseconds: 500);

  final Duration _atrasoDebounce;
  final AoSincronizarIdiomaRemoto _aoSincronizar;
  final RegistroLogger _logger;

  Timer? _timerDebounce;
  bool _sincronizando = false;
  bool _descartado = false;
  ({String codigo, bool explicito})? _pendente;

  /// Cria o sincronizador com [atrasoDebounce] configurável para testes determinísticos.
  SincronizadorIdiomaPerfil({
    required AoSincronizarIdiomaRemoto aoSincronizar,
    Duration atrasoDebounce = atrasoDebouncePadrao,
    RegistroLogger? logger,
  }) : _aoSincronizar = aoSincronizar,
       _atrasoDebounce = atrasoDebounce,
       _logger = logger ?? RegistroLogger.instancia;

  /// Agenda o envio do [codigoIdioma] com *debounce*, substituindo qualquer pedido
  /// anterior ainda não iniciado (última escrita vence).
  void agendarSincronizacao(
    String codigoIdioma, {
    required bool possuiPreferenciaExplicitaLocal,
  }) {
    if (_descartado) {
      return;
    }
    _pendente = (
      codigo: codigoIdioma,
      explicito: possuiPreferenciaExplicitaLocal,
    );
    _timerDebounce?.cancel();
    _timerDebounce = Timer(_atrasoDebounce, () {
      unawaited(_drenarFila());
    });
  }

  Future<void> _drenarFila() async {
    if (_sincronizando || _descartado) {
      return;
    }
    _sincronizando = true;
    try {
      while (!_descartado && _pendente != null) {
        final item = _pendente!;
        _pendente = null;
        try {
          await _aoSincronizar(
            item.codigo,
            possuiPreferenciaExplicitaLocal: item.explicito,
          );
        } catch (e, stackTrace) {
          _logger.logFalhaSyncOuDownload(
            'Falha ao sincronizar idioma preferido (${item.codigo})',
            error: e,
            stackTrace: stackTrace,
          );
        }
      }
    } finally {
      _sincronizando = false;
    }
  }

  /// Cancela temporizadores pendentes e impede novas execuções após descarte.
  void descartar() {
    _descartado = true;
    _pendente = null;
    _timerDebounce?.cancel();
    _timerDebounce = null;
  }
}

/// Provedor Riverpod do [SincronizadorIdiomaPerfil] conectado ao [AutenticacaoNuvemService].
final sincronizadorIdiomaPerfilProvider = Provider<SincronizadorIdiomaPerfil>((
  ref,
) {
  final autenticacao = ref.watch(autenticacaoNuvemServiceProvider);
  final sincronizador = SincronizadorIdiomaPerfil(
    aoSincronizar: (codigo, {required possuiPreferenciaExplicitaLocal}) {
      return autenticacao.sincronizarIdiomaPreferido(
        codigo,
        possuiPreferenciaExplicitaLocal: possuiPreferenciaExplicitaLocal,
      );
    },
  );
  ref.onDispose(sincronizador.descartar);
  return sincronizador;
});
