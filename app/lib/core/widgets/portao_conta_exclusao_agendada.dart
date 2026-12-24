// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/identity/views/tela_conta_exclusao_agendada.dart';
import '../services/autenticacao_nuvem_service.dart';

/// Portão bloqueante raiz montado sobre a interface principal do Fixalog enquanto
/// a conta autenticada estiver agendada para exclusão (`exclusaoAgendadaEm != null`).
///
/// Mantém o [child] preservado sob [Offstage] + [TickerMode] + [ExcludeFocus] +
/// [ExcludeSemantics] + [AbsorbPointer], fecha modais raiz via `popUntil` e oculta
/// o overlay externo do [BetterFeedback] na transição para carência, bloqueia o
/// botão voltar (`PopScope(canPop: false)`) e reconcilia em `resumed` com rate-limit.
class PortaoContaExclusaoAgendada extends ConsumerStatefulWidget {
  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;
  final bool reconciliarAutomaticamente;
  final Duration intervaloMinimoReconciliacao;
  final DateTime Function()? relogio;
  final void Function(BuildContext context)? aoFecharOverlayFeedback;

  const PortaoContaExclusaoAgendada({
    super.key,
    required this.child,
    this.navigatorKey,
    this.reconciliarAutomaticamente = true,
    this.intervaloMinimoReconciliacao = const Duration(seconds: 15),
    this.relogio,
    this.aoFecharOverlayFeedback,
  });

  @override
  ConsumerState<PortaoContaExclusaoAgendada> createState() =>
      _PortaoContaExclusaoAgendadaState();
}

class _PortaoContaExclusaoAgendadaState
    extends ConsumerState<PortaoContaExclusaoAgendada>
    with WidgetsBindingObserver {
  AutenticacaoNuvemService? _servicoAuth;
  SessaoUsuarioNuvem? _sessaoAtual;
  bool _estavaBloqueado = false;
  DateTime? _ultimaReconciliacao;

  DateTime _agora() => (widget.relogio ?? DateTime.now)();

  void _fecharOverlayFeedbackPadrao(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BetterFeedback>() != null) {
      BetterFeedback.of(context).hide();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _vincularServico(ref.read(autenticacaoNuvemServiceProvider));
    unawaited(_inicializarSessaoEReconciliar());
  }

  void _vincularServico(AutenticacaoNuvemService novoServico) {
    if (identical(_servicoAuth, novoServico)) {
      return;
    }
    _servicoAuth?.sessaoListenable.removeListener(_aoAlterarSessao);
    _servicoAuth = novoServico;
    _sessaoAtual = novoServico.sessaoListenable.value;
    _estavaBloqueado = _sessaoAtual?.estaEmCarenciaExclusao ?? false;
    novoServico.sessaoListenable.addListener(_aoAlterarSessao);
  }

  Future<void> _inicializarSessaoEReconciliar() async {
    final servico = _servicoAuth;
    if (servico == null) {
      return;
    }
    final sessao = await servico.carregarSessaoInicial();
    if (!mounted) {
      return;
    }
    _aplicarSessao(sessao);
    if (widget.reconciliarAutomaticamente && sessao != null) {
      _ultimaReconciliacao = _agora();
      await servico.reconciliarSessaoEPerfil();
    }
  }

  void _aoAlterarSessao() {
    if (!mounted) {
      return;
    }
    _aplicarSessao(_servicoAuth?.sessaoListenable.value);
  }

  void _aplicarSessao(SessaoUsuarioNuvem? novaSessao) {
    final bloqueadoAgora = novaSessao?.estaEmCarenciaExclusao ?? false;
    final entrouEmCarencia = !_estavaBloqueado && bloqueadoAgora;
    _estavaBloqueado = bloqueadoAgora;
    setState(() {
      _sessaoAtual = novaSessao;
    });
    if (entrouEmCarencia) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        widget.navigatorKey?.currentState?.popUntil((route) => route.isFirst);
        final fecharFeedback =
            widget.aoFecharOverlayFeedback ?? _fecharOverlayFeedbackPadrao;
        fecharFeedback(context);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed ||
        !widget.reconciliarAutomaticamente) {
      return;
    }
    final servico = _servicoAuth;
    if (servico == null || _sessaoAtual == null) {
      return;
    }
    final agora = _agora();
    final ultima = _ultimaReconciliacao;
    if (ultima != null &&
        agora.difference(ultima) < widget.intervaloMinimoReconciliacao) {
      return;
    }
    _ultimaReconciliacao = agora;
    unawaited(servico.reconciliarSessaoEPerfil());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _servicoAuth?.sessaoListenable.removeListener(_aoAlterarSessao);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servicoAtual = ref.watch(autenticacaoNuvemServiceProvider);
    _vincularServico(servicoAtual);

    final sessao = _sessaoAtual;
    final bloqueado = sessao != null && sessao.estaEmCarenciaExclusao;

    return PopScope(
      canPop: !bloqueado,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: bloqueado,
            child: TickerMode(
              enabled: !bloqueado,
              child: ExcludeFocus(
                excluding: bloqueado,
                child: ExcludeSemantics(
                  excluding: bloqueado,
                  child: AbsorbPointer(
                    absorbing: bloqueado,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
          if (bloqueado)
            TelaContaExclusaoAgendada(
              exclusaoAgendadaEm: sessao.exclusaoAgendadaEm!,
            ),
        ],
      ),
    );
  }
}
