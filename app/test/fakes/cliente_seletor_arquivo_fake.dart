// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:file_picker/file_picker.dart';
import 'package:fixalog/features/media/services/seletor_documento_service.dart';

/// Fake determinístico em memória de [ClienteSeletorArquivo] para testes do
/// seletor de documentos sem mutar `FilePickerPlatform.instance`.
class ClienteSeletorArquivoFake implements ClienteSeletorArquivo {
  /// Próximo arquivo a ser devolvido em [selecionarArquivo] (`null` simula cancelamento).
  ArquivoBrutoSelecionado? proximoArquivo;

  /// Último [FileType] solicitado.
  FileType? ultimoTipo;

  /// Última lista de extensões permitidas solicitada.
  List<String>? ultimasExtensoes;

  /// Cria uma instância de [ClienteSeletorArquivoFake].
  ClienteSeletorArquivoFake({this.proximoArquivo});

  @override
  Future<ArquivoBrutoSelecionado?> selecionarArquivo({
    required FileType tipo,
    required List<String> extensoesPermitidas,
  }) async {
    ultimoTipo = tipo;
    ultimasExtensoes = List<String>.unmodifiable(extensoesPermitidas);
    return proximoArquivo;
  }
}
