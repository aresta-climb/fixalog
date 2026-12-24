// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/agendador_sincronizacao_background.dart';
import '../../../core/services/autenticacao_nuvem_service.dart';
import '../../../core/services/coordenador_carencia_exclusao.dart';

/// Classificação localizada dos erros exibidos na tela de conta agendada para exclusão.
enum TipoErroCancelamentoExclusao {
  semConexao,
  sessaoExpirada,
  generico,
}

/// Estado imutável da tela bloqueante de carência de exclusão de conta.
class EstadoContaExclusaoAgendada {
  final bool cancelando;
  final bool saindo;
  final bool contaJaExcluida;
  final TipoErroCancelamentoExclusao? tipoErro;

  const EstadoContaExclusaoAgendada({
    this.cancelando = false,
    this.saindo = false,
    this.contaJaExcluida = false,
    this.tipoErro,
  });

  /// Permite acionar **Cancelar exclusão** apenas quando ocioso e a conta não foi purgada.
  bool get podeCancelar => !cancelando && !saindo && !contaJaExcluida;

  /// Mantém **Sair da conta** sempre acionável mesmo durante um cancelamento lento.
  bool get podeSair => !saindo;

  EstadoContaExclusaoAgendada copiarCom({
    bool? cancelando,
    bool? saindo,
    bool? contaJaExcluida,
    TipoErroCancelamentoExclusao? tipoErro,
    bool limparErro = false,
  }) {
    return EstadoContaExclusaoAgendada(
      cancelando: cancelando ?? this.cancelando,
      saindo: saindo ?? this.saindo,
      contaJaExcluida: contaJaExcluida ?? this.contaJaExcluida,
      tipoErro: limparErro ? null : (tipoErro ?? this.tipoErro),
    );
  }
}

/// ViewModel da [TelaContaExclusaoAgendada], mantendo `_cancelando` e `_saindo`
/// independentes para que o usuário nunca fique preso se o cancelamento travar na rede.
class ContaExclusaoAgendadaViewModel
    extends StateNotifier<EstadoContaExclusaoAgendada> {
  final AutenticacaoNuvemService _autenticacaoService;
  final Future<void> Function()? _aoRetomarSincronizacao;

  ContaExclusaoAgendadaViewModel(
    this._autenticacaoService, {
    Future<void> Function()? aoRetomarSincronizacao,
  }) : _aoRetomarSincronizacao = aoRetomarSincronizacao,
       super(
         EstadoContaExclusaoAgendada(
           contaJaExcluida:
               _autenticacaoService.contaJaExcluidaListenable.value,
         ),
       ) {
    _autenticacaoService.contaJaExcluidaListenable.addListener(
      _aoAlterarContaJaExcluida,
    );
  }

  void _aoAlterarContaJaExcluida() {
    if (!mounted) {
      return;
    }
    final jaExcluida = _autenticacaoService.contaJaExcluidaListenable.value;
    if (state.contaJaExcluida != jaExcluida) {
      state = state.copiarCom(contaJaExcluida: jaExcluida, limparErro: true);
    }
  }

  /// Cancela o agendamento de exclusão no Supabase e retoma o monitoramento de laudos em 204.
  Future<bool> cancelarExclusao() async {
    if (!state.podeCancelar) {
      return false;
    }
    state = state.copiarCom(cancelando: true, limparErro: true);
    final resultado = await _autenticacaoService.cancelarExclusaoConta();
    if (!mounted) {
      return resultado == ResultadoCancelamentoExclusao.cancelado;
    }
    switch (resultado) {
      case ResultadoCancelamentoExclusao.cancelado:
        state = state.copiarCom(
          cancelando: false,
          contaJaExcluida: false,
          limparErro: true,
        );
        final retomar = _aoRetomarSincronizacao;
        if (retomar != null) {
          unawaited(retomar());
        }
        return true;
      case ResultadoCancelamentoExclusao.contaJaExcluida:
        state = state.copiarCom(
          cancelando: false,
          contaJaExcluida: true,
          limparErro: true,
        );
        return false;
      case ResultadoCancelamentoExclusao.sessaoRevogada:
        state = state.copiarCom(
          cancelando: false,
          tipoErro: TipoErroCancelamentoExclusao.sessaoExpirada,
        );
        return false;
      case ResultadoCancelamentoExclusao.semConexao:
        state = state.copiarCom(
          cancelando: false,
          tipoErro: TipoErroCancelamentoExclusao.semConexao,
        );
        return false;
      case ResultadoCancelamentoExclusao.erroTecnico:
        state = state.copiarCom(
          cancelando: false,
          tipoErro: TipoErroCancelamentoExclusao.generico,
        );
        return false;
    }
  }

  /// Encerra apenas a sessão na nuvem preservando laudos locais no SQLite e chaves ECDSA.
  Future<void> sairDaConta() async {
    if (!state.podeSair) {
      return;
    }
    state = state.copiarCom(saindo: true, limparErro: true);
    try {
      await _autenticacaoService.encerrarSessao();
    } finally {
      if (mounted) {
        state = state.copiarCom(saindo: false);
      }
    }
  }

  @override
  void dispose() {
    _autenticacaoService.contaJaExcluidaListenable.removeListener(
      _aoAlterarContaJaExcluida,
    );
    super.dispose();
  }
}

/// Provedor Riverpod do [ContaExclusaoAgendadaViewModel].
final contaExclusaoAgendadaViewModelProvider =
    StateNotifierProvider.autoDispose<
      ContaExclusaoAgendadaViewModel,
      EstadoContaExclusaoAgendada
    >((ref) {
      final autenticacao = ref.watch(autenticacaoNuvemServiceProvider);
      final agendador = ref.watch(agendadorSincronizacaoBackgroundProvider);
      return ContaExclusaoAgendadaViewModel(
        autenticacao,
        aoRetomarSincronizacao: () async {
          await agendador.iniciarMonitoramento();
        },
      );
    });
