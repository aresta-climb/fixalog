// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:fixalog/features/media/services/seletor_documento_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cliente_seletor_arquivo_fake.dart';

void main() {
  group('ClienteSeletorArquivoFake', () {
    test('registra filtro solicitado e devolve arquivo configurado ou null', () async {
      final fake = ClienteSeletorArquivoFake();

      expect(
        await fake.selecionarArquivo(
          tipo: FileType.custom,
          extensoesPermitidas: const ['pdf'],
        ),
        isNull,
      );
      expect(fake.ultimoTipo, equals(FileType.custom));
      expect(fake.ultimasExtensoes, equals(const ['pdf']));

      final arquivo = ArquivoBrutoSelecionado(
        nome: 'laudo.pdf',
        caminho: '/tmp/laudo.pdf',
        lerBytes: () async => Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
      );
      fake.proximoArquivo = arquivo;

      final selecionado = await fake.selecionarArquivo(
        tipo: FileType.custom,
        extensoesPermitidas: const ['pdf'],
      );
      expect(selecionado, same(arquivo));
      expect(await selecionado!.lerBytes(), equals([0x25, 0x50, 0x44, 0x46]));
    });
  });
}
