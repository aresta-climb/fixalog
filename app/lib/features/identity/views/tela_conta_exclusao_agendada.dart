// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/generated/strings.g.dart';
import '../../../core/l10n/resolvedor_idioma.dart';
import '../../../core/utils/formatador_data_exclusao.dart';
import '../viewmodels/conta_exclusao_agendada_view_model.dart';

/// Tela bloqueante exibida na raiz do Fixalog enquanto a conta autenticada
/// estiver na carência reversível de 7 dias para exclusão definitiva (PEA-0036).
///
/// Utiliza layout rolável e botões com altura mínima flexível (`minHeight: 56`)
/// para suportar ampliação tipográfica (`1.25x` global * `1.5x` acessibilidade) e RTL.
class TelaContaExclusaoAgendada extends ConsumerWidget {
  final DateTime exclusaoAgendadaEm;

  const TelaContaExclusaoAgendada({
    super.key,
    required this.exclusaoAgendadaEm,
  });

  String _mensagemErro(
    Translations traducoes,
    TipoErroCancelamentoExclusao tipo,
  ) {
    final tExc = traducoes.identidade.exclusaoAgendada;
    switch (tipo) {
      case TipoErroCancelamentoExclusao.semConexao:
        return tExc.erroSemConexao;
      case TipoErroCancelamentoExclusao.sessaoExpirada:
        return tExc.erroSessaoExpirada;
      case TipoErroCancelamentoExclusao.generico:
        return tExc.erroGenerico;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ResolvedorIdioma.obterLocaleEfetivo(context, ref);
    final traducoes = ResolvedorIdioma.obterTraducoes(locale);
    final tExc = traducoes.identidade.exclusaoAgendada;
    final estado = ref.watch(contaExclusaoAgendadaViewModelProvider);
    final notifier = ref.read(contaExclusaoAgendadaViewModelProvider.notifier);
    final dataFormatada = formatarDataHoraExclusaoLocal(
      exclusaoAgendadaEm,
      locale,
    );

    return Scaffold(
      key: const Key('tela_conta_exclusao_agendada'),
      backgroundColor: const Color(0xFF121416),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.hourglass_bottom_rounded,
                            size: 56,
                            color: Color(0xFFFF6B00),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          tExc.titulo,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tExc.subtitulo(dataHora: dataFormatada),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: const Color(0xFFFFB693),
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          tExc.resumoImpacto,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                height: 1.5,
                              ),
                        ),
                        if (estado.contaJaExcluida) ...[
                          const SizedBox(height: 20),
                          Container(
                            key: const Key('aviso_conta_ja_excluida'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A1A1A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFCF6679),
                              ),
                            ),
                            child: Text(
                              tExc.contaJaExcluida,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                        if (estado.tipoErro != null) ...[
                          const SizedBox(height: 20),
                          Container(
                            key: const Key('banner_erro_cancelamento_exclusao'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A2416),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFFF6B00),
                              ),
                            ),
                            child: Text(
                              _mensagemErro(traducoes, estado.tipoErro!),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: ElevatedButton(
                            key: const Key('botao_cancelar_exclusao_conta'),
                            onPressed: estado.podeCancelar
                                ? () => notifier.cancelarExclusao()
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6B00),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              estado.cancelando
                                  ? tExc.cancelando
                                  : tExc.botaoCancelar,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: OutlinedButton(
                            key: const Key('botao_sair_conta_carencia'),
                            onPressed: estado.podeSair
                                ? () => notifier.sairDaConta()
                                : null,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              tExc.botaoSair,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
