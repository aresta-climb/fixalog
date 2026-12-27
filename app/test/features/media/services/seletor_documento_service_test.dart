// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/features/media/services/seletor_documento_service.dart';
import '../../../fakes/cliente_seletor_arquivo_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ClienteSeletorArquivoFake fakeCliente;

  setUp(() {
    fakeCliente = ClienteSeletorArquivoFake();
  });

  group('SeletorDocumentoService — Seleção de Documentos PDF', () {
    test('selecionarPdf utiliza seletorCustomizado quando fornecido', () async {
      final bytesEsperados = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);
      final servico = SeletorDocumentoService(
        seletorCustomizado: () async => DocumentoSelecionado(
          nome: 'nota_fiscal.pdf',
          caminho: '/tmp/nota_fiscal.pdf',
          bytes: bytesEsperados,
        ),
      );

      final doc = await servico.selecionarPdf();

      expect(doc, isNotNull);
      expect(doc!.nome, equals('nota_fiscal.pdf'));
      expect(doc.caminho, equals('/tmp/nota_fiscal.pdf'));
      expect(doc.bytes, equals(bytesEsperados));
    });

    test('selecionarPdf via ClienteSeletorArquivo filtra por extensão pdf e retorna bytes lidos', () async {
      final pdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D, 0x31]);
      fakeCliente.proximoArquivo = ArquivoBrutoSelecionado(
        nome: 'laudo_tracao.pdf',
        caminho: '/tmp/laudo_tracao.pdf',
        lerBytes: () async => pdfBytes,
      );

      final servico = SeletorDocumentoService(clienteSeletor: fakeCliente);
      final doc = await servico.selecionarPdf();

      expect(fakeCliente.ultimoTipo, equals(FileType.custom));
      expect(fakeCliente.ultimasExtensoes, equals(['pdf']));
      expect(doc, isNotNull);
      expect(doc!.nome, equals('laudo_tracao.pdf'));
      expect(doc.caminho, equals('/tmp/laudo_tracao.pdf'));
      expect(doc.bytes, equals(pdfBytes));
    });

    test('selecionarPdf retorna null quando usuário cancela, arquivo está vazio ou leitura falha', () async {
      final servico = SeletorDocumentoService(clienteSeletor: fakeCliente);

      fakeCliente.proximoArquivo = null;
      expect(await servico.selecionarPdf(), isNull);

      fakeCliente.proximoArquivo = ArquivoBrutoSelecionado(
        nome: 'vazio.pdf',
        lerBytes: () async => Uint8List(0),
      );
      expect(await servico.selecionarPdf(), isNull);

      fakeCliente.proximoArquivo = ArquivoBrutoSelecionado(
        nome: 'erro.pdf',
        lerBytes: () async => throw Exception('Falha ao ler arquivo'),
      );
      expect(await servico.selecionarPdf(), isNull);
    });

    test('seletorDocumentoServiceProvider provê instância funcional', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final servico = container.read(seletorDocumentoServiceProvider);
      expect(servico, isA<SeletorDocumentoService>());
    });
  });
}
