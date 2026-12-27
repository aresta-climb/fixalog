// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dados de um documento PDF selecionado pelo usuário.
class DocumentoSelecionado {
  /// Nome original do arquivo (ex: `nota_fiscal.pdf`).
  final String nome;

  /// Caminho local do arquivo selecionado, quando disponível.
  final String? caminho;

  /// Conteúdo binário completo do arquivo PDF.
  final Uint8List bytes;

  /// Cria uma instância imutável com nome, caminho opcional e bytes do documento.
  const DocumentoSelecionado({
    required this.nome,
    this.caminho,
    required this.bytes,
  });
}

/// Metadados brutos e leitor assíncrono de bytes retornados pela fronteira nativa de seleção.
class ArquivoBrutoSelecionado {
  /// Nome do arquivo retornado pelo sistema operacional.
  final String nome;

  /// Caminho local no sistema de arquivos, quando disponível.
  final String? caminho;

  /// Função assíncrona que lê os bytes completos do arquivo selecionado.
  final Future<Uint8List> Function() lerBytes;

  /// Cria um descritor de arquivo bruto selecionado pela plataforma.
  const ArquivoBrutoSelecionado({
    required this.nome,
    this.caminho,
    required this.lerBytes,
  });
}

/// Fronteira fina de seleção nativa de arquivos no sistema operacional.
abstract interface class ClienteSeletorArquivo {
  /// Abre o seletor nativo filtrando por [tipo] e [extensoesPermitidas].
  Future<ArquivoBrutoSelecionado?> selecionarArquivo({
    required FileType tipo,
    required List<String> extensoesPermitidas,
  });
}

/// Implementação de produção de [ClienteSeletorArquivo] sobre [FilePicker].
class ClienteSeletorArquivoFilePicker implements ClienteSeletorArquivo {
  /// Cria o adaptador de produção sobre o plugin `file_picker`.
  const ClienteSeletorArquivoFilePicker();

  @override
  Future<ArquivoBrutoSelecionado?> selecionarArquivo({
    required FileType tipo,
    required List<String> extensoesPermitidas,
  }) async {
    final arquivo = await FilePicker.pickFile(
      type: tipo,
      allowedExtensions: extensoesPermitidas,
    );
    if (arquivo == null) return null;
    return ArquivoBrutoSelecionado(
      nome: arquivo.name,
      caminho: arquivo.path,
      lerBytes: arquivo.readAsBytes,
    );
  }
}

/// Assinatura de função para seleção customizada de PDF (permite injeção determinística em testes).
typedef FuncaoSelecaoPdf = Future<DocumentoSelecionado?> Function();

/// Serviço responsável por selecionar documentos PDF do sistema de arquivos do dispositivo.
class SeletorDocumentoService {
  final FuncaoSelecaoPdf? _seletorCustomizado;
  final ClienteSeletorArquivo _clienteSeletor;

  /// Cria o serviço aceitando [clienteSeletor] tipado ou [seletorCustomizado].
  SeletorDocumentoService({
    FuncaoSelecaoPdf? seletorCustomizado,
    ClienteSeletorArquivo? clienteSeletor,
  }) : _seletorCustomizado = seletorCustomizado,
       _clienteSeletor =
           clienteSeletor ?? const ClienteSeletorArquivoFilePicker();

  /// Abre o seletor de arquivos filtrando por extensão `.pdf` e retorna os bytes e metadados do arquivo.
  ///
  /// Retorna `null` caso o usuário cancele a seleção ou o arquivo esteja vazio/ilegível.
  Future<DocumentoSelecionado?> selecionarPdf() async {
    if (_seletorCustomizado != null) {
      return _seletorCustomizado();
    }

    final arquivo = await _clienteSeletor.selecionarArquivo(
      tipo: FileType.custom,
      extensoesPermitidas: const ['pdf'],
    );
    if (arquivo == null) return null;

    try {
      final bytes = await arquivo.lerBytes();
      if (bytes.isEmpty) return null;
      return DocumentoSelecionado(
        nome: arquivo.nome,
        caminho: arquivo.caminho,
        bytes: bytes,
      );
    } catch (_) {
      return null;
    }
  }
}

final seletorDocumentoServiceProvider = Provider<SeletorDocumentoService>((
  ref,
) {
  return SeletorDocumentoService();
});
