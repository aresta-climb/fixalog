// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';

import 'package:fixalog/features/pdf_generation/services/generation_recovery_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/registro_logger_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late RegistroLoggerFake loggerFake;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('fixalog_recovery_test_');
    loggerFake = RegistroLoggerFake();
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('GenerationRecoveryService — Recuperação de Geração Interrompida', () {
    test('markAsProcessing grava e limpa a flag consultada por wasInterrupted', () async {
      final service = GenerationRecoveryService(
        tempDirGetter: () async => tempDir,
        logger: loggerFake,
      );

      expect(await service.wasInterrupted(), isFalse);

      await service.markAsProcessing(true);
      expect(await service.wasInterrupted(), isTrue);

      await service.markAsProcessing(false);
      expect(await service.wasInterrupted(), isFalse);
    });

    test('getWorkspaceDir cria diretório temporário fixalog_temp_media e reutiliza quando já existe', () async {
      final service = GenerationRecoveryService(
        tempDirGetter: () async => tempDir,
        logger: loggerFake,
      );

      final workspace = await service.getWorkspaceDir();
      expect(workspace.existsSync(), isTrue);
      expect(workspace.path, equals(p.join(tempDir.path, 'fixalog_temp_media')));

      final marcador = File(p.join(workspace.path, 'parcial.tmp'))
        ..writeAsBytesSync([1, 2, 3]);

      final workspaceReutilizado = await service.getWorkspaceDir();
      expect(workspaceReutilizado.path, equals(workspace.path));
      expect(marcador.existsSync(), isTrue);
    });

    test('garbageCollect não remove arquivos quando a última execução não foi interrompida', () async {
      final service = GenerationRecoveryService(
        tempDirGetter: () async => tempDir,
        logger: loggerFake,
      );

      final workspace = await service.getWorkspaceDir();
      final arquivoTemp = File(p.join(workspace.path, 'midia_temp.webp'))
        ..writeAsBytesSync([9, 8, 7]);

      await service.garbageCollect();

      expect(arquivoTemp.existsSync(), isTrue);
      expect(await service.wasInterrupted(), isFalse);
    });

    test('garbageCollect remove arquivos temporários preservando originais fora do workspace e limpa flag', () async {
      final service = GenerationRecoveryService(
        tempDirGetter: () async => tempDir,
        logger: loggerFake,
      );

      final arquivoOriginal = File(p.join(tempDir.path, 'foto_original.jpg'))
        ..writeAsBytesSync([10, 20, 30]);
      final workspace = await service.getWorkspaceDir();
      final arquivoTemp = File(p.join(workspace.path, 'comprimido.tmp'))
        ..writeAsBytesSync([40, 50, 60]);

      await service.markAsProcessing(true);
      await service.garbageCollect();

      expect(arquivoTemp.existsSync(), isFalse);
      expect(workspace.existsSync(), isFalse);
      expect(arquivoOriginal.existsSync(), isTrue);
      expect(await service.wasInterrupted(), isFalse);
      expect(loggerFake.errosRegistrados, isEmpty);
    });

    test('garbageCollect limpa flag sem falhar quando o diretório temporário não existe', () async {
      final service = GenerationRecoveryService(
        tempDirGetter: () async => tempDir,
        logger: loggerFake,
      );

      await service.markAsProcessing(true);
      await service.garbageCollect();

      expect(await service.wasInterrupted(), isFalse);
      expect(loggerFake.errosRegistrados, isEmpty);
    });

    test('garbageCollect reporta erro de remoção ao RegistroLogger com StackTrace e ainda limpa flag', () async {
      final service = GenerationRecoveryService(
        tempDirGetter: () async => tempDir,
        logger: loggerFake,
        removedorDiretorio: (_) =>
            throw const FileSystemException('Permissão negada ao remover temporários'),
      );

      await service.getWorkspaceDir();
      await service.markAsProcessing(true);

      await service.garbageCollect();

      expect(await service.wasInterrupted(), isFalse);
      expect(loggerFake.errosRegistrados, hasLength(1));
      expect(
        loggerFake.errosRegistrados.single.erro,
        isA<FileSystemException>(),
      );
      expect(
        loggerFake.errosRegistrados.single.mensagemContexto,
        contains('GenerationRecoveryService'),
      );
    });
  });
}
