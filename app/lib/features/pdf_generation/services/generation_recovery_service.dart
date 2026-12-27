// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:fixalog/core/services/registro_logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gerencia o estado de recuperação e limpeza de diretórios temporários de geração de laudos.
class GenerationRecoveryService {
  static const _processingFlagKey = 'is_generating_pdf';
  static const _tempDirName = 'fixalog_temp_media';

  final Future<Directory> Function() _obterDiretorioTemporario;
  final RegistroLogger? _logger;
  final void Function(Directory diretorio) _removedorDiretorio;

  /// Cria o serviço de recuperação com resolução opcional de diretório temporário,
  /// logger de observabilidade e removedor de diretório para testes determinísticos.
  GenerationRecoveryService({
    Future<Directory> Function()? tempDirGetter,
    RegistroLogger? logger,
    void Function(Directory diretorio)? removedorDiretorio,
  }) : _obterDiretorioTemporario = tempDirGetter ?? getTemporaryDirectory,
       _logger = logger,
       _removedorDiretorio =
           removedorDiretorio ?? ((dir) => dir.deleteSync(recursive: true));

  /// Marca no armazenamento local que o processamento começou ou foi encerrado.
  Future<void> markAsProcessing(bool isProcessing) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_processingFlagKey, isProcessing);
  }

  /// Verifica se houve interrupção no último processamento de geração.
  Future<bool> wasInterrupted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_processingFlagKey) ?? false;
  }

  /// Limpa arquivos temporários gerados durante uma sessão interrompida preservando originais.
  Future<void> garbageCollect() async {
    final interrupted = await wasInterrupted();
    if (!interrupted) {
      return;
    }

    final cacheDir = await _obterDiretorioTemporario();
    final targetDir = Directory(p.join(cacheDir.path, _tempDirName));

    if (targetDir.existsSync()) {
      try {
        _removedorDiretorio(targetDir);
      } catch (erro, stackTrace) {
        (_logger ?? RegistroLogger.instancia).logError(
          'GenerationRecoveryService: falha ao remover diretório temporário de geração interrompida (${targetDir.path})',
          error: erro,
          stackTrace: stackTrace,
        );
      }
    }

    await markAsProcessing(false);
  }

  /// Retorna o diretório de trabalho temporário seguro, criando-o se ainda não existir.
  Future<Directory> getWorkspaceDir() async {
    final cacheDir = await _obterDiretorioTemporario();
    final targetDir = Directory(p.join(cacheDir.path, _tempDirName));
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }
    return targetDir;
  }
}
