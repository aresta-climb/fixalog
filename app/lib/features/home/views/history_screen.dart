// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:fixalog/core/l10n/generated/strings.g.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/features/home/providers/history_provider.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import 'package:fixalog/core/services/servico_telemetria.dart';
import 'package:fixalog/core/services/sincronizador_nuvem_service.dart';
import 'package:fixalog/features/wizard/views/wizard_screen.dart';
import 'package:fixalog/features/wizard/controllers/wizard_state_controller.dart';
import 'package:fixalog/features/pdf_generation/views/visualizador_relatorio_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _limit = 10;
  bool _mostrarMateriais = false;

  String? _localizarCaminhoEpub(SubmissionRecord record) {
    final candidatosEmDisco = <String>[
      if (record.epubPath.isNotEmpty) record.epubPath,
      if (record.protobufPath.endsWith('.epub')) record.protobufPath,
      if (record.protobufPath.isNotEmpty)
        p.join(p.dirname(record.protobufPath), 'relatorio.epub'),
      if (record.pdfPath.isNotEmpty) ...[
        p.join(p.dirname(record.pdfPath), 'relatorio.epub'),
        if (record.pdfPath.endsWith('.pdf'))
          record.pdfPath.replaceAll(RegExp(r'\.pdf$'), '.epub'),
      ],
    ];
    for (final candidato in candidatosEmDisco) {
      if (File(candidato).existsSync()) {
        return candidato;
      }
    }
    final sessaoExisteEmDisco =
        (record.protobufPath.isNotEmpty &&
            File(record.protobufPath).existsSync()) ||
        (record.pdfPath.isNotEmpty && File(record.pdfPath).existsSync());
    if (!sessaoExisteEmDisco) {
      if (record.epubPath.isNotEmpty) {
        return record.epubPath;
      }
      if (record.protobufPath.endsWith('.epub')) {
        return record.protobufPath;
      }
    }
    return null;
  }

  String _obterTituloRegistro(
    SubmissionRecord record, {
    required String padrao,
  }) {
    if (record.tituloExibicao.trim().isNotEmpty) {
      return record.tituloExibicao.trim();
    }
    if (record.nomeProtocolo.trim().isNotEmpty) {
      return record.nomeProtocolo.trim();
    }
    return padrao;
  }

  Future<void> _abrirRelatorio(
    SubmissionRecord record,
    Future<void> Function() loadAndEdit,
    Translations traducoes,
  ) async {
    unawaited(
      ServicoTelemetria.instancia.registrarAcaoHistorico(
        acao: 'abrir_relatorio',
        idProtocolo: record.idProtocolo,
        status: record.status,
      ),
    );
    final caminhoEpub = _localizarCaminhoEpub(record);
    final banco = ref.read(bancoDadosLocalProvider);

    if (caminhoEpub != null) {
      if (record.epubPath != caminhoEpub) {
        record.epubPath = caminhoEpub;
        if (banco != null) {
          await banco.salvarSubmissao(record);
        }
      }
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => VisualizadorRelatorioScreen(
              caminhoEpub: caminhoEpub,
              idSessao: record.idSessao,
              titulo: _obterTituloRegistro(
                record,
                padrao: traducoes.relatorios.tituloPadrao,
              ),
            ),
          ),
        );
      }
      return;
    }

    if (record.pdfPath.isNotEmpty) {
      final arquivoPdf = File(record.pdfPath);
      if (arquivoPdf.existsSync()) {
        arquivoPdf.deleteSync();
      }
    }
    record
      ..status = SubmissionStatus.emProgresso
      ..epubPath = ''
      ..pdfPath = '';
    if (banco != null) {
      await banco.salvarSubmissao(record);
    }
    await loadAndEdit();
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyProvider);
    final traducoes = ResolvedorIdioma.obterTraducoesContexto(context, ref);
    final tHist = traducoes.historico;

    return Stack(
      children: [
        // 1. Gradiente de Base
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0A1F16), Color(0xFF060908)],
            ),
          ),
        ),

        // 2. Blobs de Cor com Gradiente Radial Suave
        Positioned(
          top: -150,
          right: -150,
          child: Container(
            width: 600,
            height: 600,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x801B3D2F), Color(0x001B3D2F)],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          left: -200,
          child: Container(
            width: 800,
            height: 800,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0x661B3D2F), Color(0x001B3D2F)],
              ),
            ),
          ),
        ),

        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header da página
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121416),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: Colors.blueAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'FIXALOG',
                      style: TextStyle(
                        color: Color(0xFFFF6B00),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      key: const Key('botao_sincronizar_nuvem'),
                      tooltip: tHist.tooltipSincronizar,
                      icon: const Icon(
                        Icons.cloud_sync_outlined,
                        color: Color(0xFFFF6B00),
                        size: 22,
                      ),
                      onPressed: () {
                        ref
                            .read(sincronizadorNuvemServiceProvider)
                            .sincronizarPendentes();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                Text(
                  tHist.titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tHist.subtitulo,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 32),

                // Status Grid and History List
                historyAsync.when(
                  data: (history) {
                    final totalLogs = history.length.toString();

                    // Encontrar a data do último log
                    String ultimoLog = '-';
                    if (history.isNotEmpty) {
                      final record =
                          history.first; // Já vem ordenado desc pelo provider
                      ultimoLog =
                          "${record.dataInclusao.day.toString().padLeft(2, '0')}/${record.dataInclusao.month.toString().padLeft(2, '0')}/${record.dataInclusao.year}";
                    }

                    final registrosFiltrados = history
                        .where(
                          (r) =>
                              _mostrarMateriais ? r.isMaterial : r.isManutencao,
                        )
                        .toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                tHist.metricaLogsTotais,
                                totalLogs,
                                Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                tHist.metricaUltimoLog,
                                ultimoLog,
                                Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _buildSeletorCategoria(traducoes),
                        const SizedBox(height: 24),
                        if (registrosFiltrados.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Text(
                                _mostrarMateriais
                                    ? tHist.vazioMateriais
                                    : tHist.vazioRelatorios,
                                style: const TextStyle(color: Colors.white54),
                              ),
                            ),
                          )
                        else ...[
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: registrosFiltrados.length > _limit
                                ? _limit
                                : registrosFiltrados.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final record = registrosFiltrados[index];
                              final dataFormatada =
                                  "${record.dataInclusao.day.toString().padLeft(2, '0')}/${record.dataInclusao.month.toString().padLeft(2, '0')}/${record.dataInclusao.year}";

                              Future<void> loadAndEdit() async {
                                unawaited(
                                  ServicoTelemetria.instancia.registrarAcaoHistorico(
                                    acao: 'editar_rascunho',
                                    idProtocolo: record.idProtocolo,
                                    status: record.status,
                                  ),
                                );
                                try {
                                  final controller = ref.read(
                                    wizardControllerProvider.notifier,
                                  );
                                  await controller.loadSession(record.idSessao);

                                  final state = ref.read(
                                    wizardControllerProvider,
                                  );
                                  final yamlStr = state.protocolRawYaml;

                                  if (context.mounted) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => WizardScreen(
                                          initialYaml: yamlStr,
                                          isEditing: true,
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e, stackTrace) {
                                  RegistroLogger.instancia.logError(
                                    'Falha ao carregar sessão do histórico (${record.idSessao})',
                                    error: e,
                                    stackTrace: stackTrace,
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          tHist.erroCarregarSessao(erro: '$e'),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              }

                              Future<void> duplicateAndEdit() async {
                                if (!context.mounted) return;
                                unawaited(
                                  ServicoTelemetria.instancia.registrarAcaoHistorico(
                                    acao: 'duplicar_submissao',
                                    idProtocolo: record.idProtocolo,
                                    status: record.status,
                                  ),
                                );
                                showDialog<void>(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => AlertDialog(
                                    backgroundColor: const Color(0xFF161A1E),
                                    content: Row(
                                      children: [
                                        const CircularProgressIndicator(
                                          color: Color(0xFFFF6B00),
                                        ),
                                        const SizedBox(width: 20),
                                        Expanded(
                                          child: Text(
                                            tHist.dialogoDuplicando,
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );

                                try {
                                  await Future<void>.delayed(Duration.zero);
                                  final controller = ref.read(
                                    wizardControllerProvider.notifier,
                                  );
                                  await controller.duplicarSessao(
                                    record.idSessao,
                                  );

                                  final state = ref.read(
                                    wizardControllerProvider,
                                  );
                                  final yamlStr = state.protocolRawYaml;

                                  if (context.mounted) {
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pop();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => WizardScreen(
                                          initialYaml: yamlStr,
                                          isEditing: true,
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e, stackTrace) {
                                  RegistroLogger.instancia.logError(
                                    'Falha ao duplicar sessão do histórico (${record.idSessao})',
                                    error: e,
                                    stackTrace: stackTrace,
                                  );
                                  if (context.mounted) {
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          tHist.erroCriarCopia(erro: '$e'),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              }

                              final isEmProgresso = record.isEmProgresso;
                              final tag = isEmProgresso
                                  ? tHist.statusEmProgresso
                                  : tHist.statusGerado;
                              final tagColor = isEmProgresso
                                  ? const Color(0xFFF59E0B).withValues(
                                      alpha: 0.2,
                                    )
                                  : const Color(0xFF10B981).withValues(
                                      alpha: 0.2,
                                    );
                              final textColor = isEmProgresso
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF10B981);
                              final cloudIcon = isEmProgresso
                                  ? Icons.pending_actions_outlined
                                  : (record.enviadoNuvem
                                        ? Icons.cloud_done_outlined
                                        : Icons.cloud_upload_outlined);
                              final cloudIconColor = isEmProgresso
                                  ? const Color(0xFFF59E0B)
                                  : (record.enviadoNuvem
                                        ? const Color(0xFF4F6D44)
                                        : const Color(0xFF9CA3AF));

                              final tituloItem = _obterTituloRegistro(
                                record,
                                padrao: tHist.tituloPadraoProtocolo,
                              );
                              return _buildHistoryItem(
                                title: tituloItem,
                                date: dataFormatada,
                                tag: tag,
                                tagColor: tagColor,
                                textColor: textColor,
                                icon: record.isMaterial
                                    ? Icons.inventory_2_outlined
                                    : Icons.history,
                                cloudIcon: cloudIcon,
                                cloudIconColor: cloudIconColor,
                                isEmProgresso: isEmProgresso,
                                traducoes: traducoes,
                                onTap: () async {
                                  if (!isEmProgresso) {
                                    await _abrirRelatorio(
                                      record,
                                      loadAndEdit,
                                      traducoes,
                                    );
                                  } else {
                                    await loadAndEdit();
                                  }
                                },
                                onEdit: loadAndEdit,
                                onDuplicate: duplicateAndEdit,
                                onViewRelatorio: () async {
                                  await _abrirRelatorio(
                                    record,
                                    loadAndEdit,
                                    traducoes,
                                  );
                                },
                                onDelete: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(
                                        tHist.confirmarExclusaoTitulo,
                                      ),
                                      content: Text(
                                        tHist.confirmarExclusaoCorpo(
                                          titulo: tituloItem,
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, false),
                                          child: Text(traducoes.comum.cancelar),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: Text(tHist.acaoExcluir),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    await ref
                                        .read(historyRepositoryProvider)
                                        .deleteRecord(record);
                                    unawaited(
                                      ServicoTelemetria.instancia.registrarAcaoHistorico(
                                        acao: 'excluir_submissao',
                                        idProtocolo: record.idProtocolo,
                                        status: record.status,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                          if (registrosFiltrados.length > _limit) ...[
                            const SizedBox(height: 24),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _limit += 10;
                                });
                              },
                              child: Text(
                                tHist.botaoCarregarMais,
                                style: const TextStyle(
                                  color: Color(0xFFFF6B00),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: 24),
                      ],
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: Color(0xFFFF6B00)),
                  ),
                  error: (e, st) => Center(
                    child: Text(
                      traducoes.comum.erro(detalhe: '$e'),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeletorCategoria(Translations traducoes) {
    final tHist = traducoes.historico;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF121416),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                if (_mostrarMateriais) {
                  setState(() {
                    _mostrarMateriais = false;
                    _limit = 10;
                  });
                  unawaited(
                    ServicoTelemetria.instancia.registrarAcaoHistorico(
                      acao: 'alternar_filtro',
                      status: 'manutencoes',
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !_mostrarMateriais
                      ? const Color(0xFFFF6B00)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  tHist.abaManutencoes,
                  style: TextStyle(
                    color: !_mostrarMateriais ? Colors.white : Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                if (!_mostrarMateriais) {
                  setState(() {
                    _mostrarMateriais = true;
                    _limit = 10;
                  });
                  unawaited(
                    ServicoTelemetria.instancia.registrarAcaoHistorico(
                      acao: 'alternar_filtro',
                      status: 'materiais',
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _mostrarMateriais
                      ? const Color(0xFFFF6B00)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  tHist.abaMateriais,
                  style: TextStyle(
                    color: _mostrarMateriais ? Colors.white : Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121416),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem({
    required String title,
    required String date,
    required String tag,
    required Color tagColor,
    required Color textColor,
    required IconData icon,
    required IconData cloudIcon,
    required Color cloudIconColor,
    required bool isEmProgresso,
    required Translations traducoes,
    VoidCallback? onTap,
    VoidCallback? onEdit,
    VoidCallback? onDuplicate,
    VoidCallback? onDelete,
    VoidCallback? onViewRelatorio,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF121416),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFFFF6B00),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            date,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tagColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  cloudIcon,
                  color: cloudIconColor,
                  size: 18,
                ),
                const SizedBox(width: 12),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white54),
                  onSelected: (value) {
                    if (value == 'edit' && onEdit != null) onEdit();
                    if (value == 'duplicate' && onDuplicate != null) {
                      onDuplicate();
                    }
                    if (value == 'viewRelatorio' && onViewRelatorio != null) {
                      onViewRelatorio();
                    }
                    if (value == 'delete' && onDelete != null) onDelete();
                  },
                  itemBuilder: (context) => [
                    if (isEmProgresso) ...[
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(traducoes.historico.acaoContinuar),
                      ),
                      PopupMenuItem(
                        value: 'duplicate',
                        child: Text(traducoes.historico.acaoDuplicar),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(traducoes.historico.acaoExcluir),
                      ),
                    ] else ...[
                      PopupMenuItem(
                        value: 'viewRelatorio',
                        child: Text(traducoes.historico.acaoAbrirRelatorio),
                      ),
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(traducoes.historico.acaoEditar),
                      ),
                      PopupMenuItem(
                        value: 'duplicate',
                        child: Text(traducoes.historico.acaoDuplicar),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(traducoes.historico.acaoExcluir),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
