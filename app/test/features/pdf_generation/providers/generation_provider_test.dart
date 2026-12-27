// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixalog/core/l10n/resolvedor_idioma.dart';
import 'package:fixalog/core/models/local/app_config_record.dart';
import 'package:fixalog/core/models/local/submission_record.dart';
import 'package:fixalog/core/models/proto/protos/registro.pb.dart';
import 'package:fixalog/core/services/banco_dados_local.dart';
import 'package:fixalog/core/services/crypto_service.dart';
import 'package:fixalog/core/services/epub_document_builder.dart';
import 'package:fixalog/core/services/epub_packager_service.dart';
import 'package:fixalog/core/services/providers.dart';
import 'package:fixalog/core/services/registro_logger.dart';
import 'package:fixalog/core/services/session_bundle_manager.dart';
import 'package:fixalog/core/services/sincronizador_nuvem_service.dart';
import 'package:fixalog/core/services/xml_dsig_signer.dart';
import 'package:fixalog/features/media/services/media_compressor_service.dart';
import 'package:fixalog/features/pdf_generation/providers/generation_provider.dart';
import 'package:fixalog/features/pdf_generation/services/generation_recovery_service.dart';
import '../../../core/services/autenticacao_nuvem_service_fake.dart';
import '../../../core/services/sincronizador_nuvem_service_fake.dart';
import '../../../fakes/registro_logger_fake.dart';

const String kYamlProtocoloManut = '''
id: "manutencao_ferragens"
versao: "2.0.0"
nome: "Manutenção de Ferragens"
descricao: "Protocolo de manutenção"

blocos:
  - id: "bloco_1"
    titulo: "Bloco 1 — Identificação e Mídias"
    steps:
      - id: "step_1"
        conteudos:
          - id: "titulo_inspecao"
            campo_simples:
              label: "Título da Inspeção"
              tipo: "TEXT"
          - id: "via_nome"
            campo_simples:
              label: "Nome da Via"
              tipo: "TEXT"
          - id: "foto"
            campo_simples:
              label: "Foto Principal"
              tipo: "IMAGE"
          - id: "video"
            campo_simples:
              label: "Vídeo Principal"
              tipo: "VIDEO"
          - id: "lista_materiais_c"
            ref_materiais:
              label: "Materiais do Catálogo"
              multipla_escolha: true
              origem_catalogo: true
          - id: "lista_acoes_via_c"
            lista_acoes:
              label: "Ações na Via"
              tipos_disponiveis:
                - id: "grampo"
                  label: "Grampo"
                  steps:
                    - id: "s_g"
                      conteudos:
                        - id: "ref_mat_grampo"
                          ref_materiais:
                            label: "Material do Grampo"
                            origem_catalogo: true
''';

const String kYamlProtocoloMaterial = '''
id: "cadastro_material"
versao: "1.4.0"
nome: "Cadastro de Material"
descricao: "Ficha técnica de material"

blocos:
  - id: "bloco_mat"
    titulo: "Bloco 1 — Conjunto"
    steps:
      - id: "step_mat"
        conteudos:
          - id: "mat_nome"
            campo_simples:
              label: "Nome do Conjunto"
              tipo: "TEXT"
          - id: "mat_codigo_associacao"
            campo_simples:
              label: "Código de Lote"
              tipo: "TEXT"
          - id: "etapa_midias"
            campo_simples:
              label: "Mídias do Conjunto"
              tipo: "IMAGE"
          - id: "lista_materiais_cadastro"
            lista_acoes:
              label: "Itens do Conjunto"
              tipos_disponiveis:
                - id: "chumbador_mecanico"
                  label: "Chumbador Mecânico"
                  steps:
                    - id: "s_cm"
                      conteudos:
                        - id: "mat_nota_fiscal"
                          campo_simples:
                            label: "Nota Fiscal (PDF)"
                            tipo: "IMAGE"
''';

class _FakeGenerationRecoveryService extends GenerationRecoveryService {
  final Directory workspaceDir;
  final bool falharAoIniciar;
  bool processando = false;

  _FakeGenerationRecoveryService(
    this.workspaceDir, {
    this.falharAoIniciar = false,
  }) : super(tempDirGetter: () async => workspaceDir);

  @override
  Future<Directory> getWorkspaceDir() async => workspaceDir;

  @override
  Future<void> markAsProcessing(bool isProcessing) async {
    if (isProcessing && falharAoIniciar) {
      throw Exception('Falha catastrófica de inicialização');
    }
    processando = isProcessing;
  }

  @override
  Future<bool> wasInterrupted() async => processando;
}

class _FakeMediaCompressorService extends MediaCompressorService {
  final Map<String, File> imagensComprimidas;
  final Map<String, ({File? video, File? poster})> videosTranscodificados;
  final Map<String, List<File>> documentosRasterizados;
  final List<String> fotosSolicitadas = [];
  final List<String> videosSolicitados = [];
  final List<String> documentosSolicitados = [];

  _FakeMediaCompressorService({
    this.imagensComprimidas = const {},
    this.videosTranscodificados = const {},
    this.documentosRasterizados = const {},
  });

  @override
  Future<File?> comprimirImagemSessao({
    required SessionBundleManager sessionManager,
    required String sessionId,
    required String mediaUuid,
  }) async {
    fotosSolicitadas.add(mediaUuid);
    return imagensComprimidas[mediaUuid];
  }

  @override
  Future<({File? video, File? poster})> transcodificarVideoSessao({
    required SessionBundleManager sessionManager,
    required String sessionId,
    required String mediaUuid,
    double? inicioSegundos,
    double? duracaoSegundos,
  }) async {
    videosSolicitados.add(mediaUuid);
    return videosTranscodificados[mediaUuid] ?? (video: null, poster: null);
  }

  @override
  Future<List<File>> rasterizarDocumentoPdfSessao({
    required SessionBundleManager sessionManager,
    required String sessionId,
    required String mediaUuid,
    double dpi = 150,
  }) async {
    documentosSolicitados.add(mediaUuid);
    return documentosRasterizados[mediaUuid] ?? const [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late BancoDadosLocal banco;
  late SessionBundleManager sessionManager;
  late _FakeGenerationRecoveryService recoveryService;
  late _FakeMediaCompressorService mediaService;
  late CryptoService cryptoService;
  late EpubDocumentBuilder epubBuilder;
  late EpubPackagerService epubPackager;
  late XmlDsigSigner xmlSigner;
  late GenerationNotifier notifier;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tempDir = Directory.systemTemp.createTempSync('fixalog_gen_provider_test_');
    banco = await BancoDadosLocal.abrirEmMemoria();
    sessionManager = SessionBundleManager(
      baseDirectoryGetter: () async => tempDir,
    );
    recoveryService = _FakeGenerationRecoveryService(tempDir);
    mediaService = _FakeMediaCompressorService();
    cryptoService = CryptoService();
    epubBuilder = const EpubDocumentBuilder();
    epubPackager = EpubPackagerService();
    xmlSigner = XmlDsigSigner();

    notifier = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
    );
  });

  tearDown(() async {
    await banco.fechar();
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } catch (_) {}
  });

  test('Deve processar manifest e gerar relatório canônico em EPUB 3 assinado sem chamada síncrona de PDF', () async {
    final clienteHttpFake = ClienteHttpFixalogNuvemFake();
    final sincronizadorNuvem = SincronizadorNuvemService(
      banco: banco,
      autenticacaoService: AutenticacaoNuvemServiceFake(crypto: cryptoService),
      clienteHttp: clienteHttpFake,
    );
    final notifierComSincronizador = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
      sincronizadorNuvem,
    );

    final registro = Registro()
      ..idProtocolo = 'manutencao_ferragens'
      ..yamlConteudo = kYamlProtocoloManut
      ..respostas['via_nome'] = (Resposta()..texto = 'Via Teste');
    await sessionManager.saveManifest(
      sessionId: '123',
      binarypb: Uint8List.fromList(registro.writeToBuffer()),
    );

    final outPath = '${tempDir.path}/output.epub';
    await notifierComSincronizador.startGeneration('Teste', outPath, sessionId: '123');

    expect(notifierComSincronizador.state.isComplete, isTrue);
    expect(notifierComSincronizador.state.hasError, isFalse);
    expect(notifierComSincronizador.state.progress, 1.0);
    expect(notifierComSincronizador.state.epubPath, isNotNull);
    expect(File(notifierComSincronizador.state.epubPath!).existsSync(), isTrue);
    expect(notifierComSincronizador.state.pdfPath, isNull);
    expect(notifierComSincronizador.state.sessionId, equals('123'));
    expect(notifierComSincronizador.state.title, equals('Via Teste'));
  });

  test('Deve gravar um SubmissionRecord no banco local SQLite extraindo tituloExibicao genericamente pelo protocolo YAML, padronizando epubPath e invalidando PDF antigo', () async {
    final registro = Registro()
      ..idProtocolo = 'manutencao_ferragens'
      ..yamlConteudo = kYamlProtocoloManut
      ..respostas['titulo_inspecao'] = (Resposta()..texto = 'Inspeção Estrutural Setor Norte');
    await sessionManager.saveManifest(
      sessionId: '123',
      binarypb: Uint8List.fromList(registro.writeToBuffer()),
    );

    // Simula um registro anterior com PDF antigo em cache que deve ser invalidado e excluído na re-geração
    final pdfAntigo = File('${tempDir.path}/pdf_antigo_cache.pdf')
      ..writeAsBytesSync([1, 2, 3]);
    final pdfSessaoAntigo = File(
      await sessionManager.getReportFilePath(sessionId: '123'),
    )..writeAsBytesSync([4, 5, 6]);
    await banco.salvarSubmissao(
      SubmissionRecord()
        ..idSessao = '123'
        ..idProtocolo = 'manutencao_ferragens'
        ..nomeProtocolo = 'Teste Protocolo'
        ..status = SubmissionStatus.gerado
        ..pdfPath = pdfAntigo.path
        ..protobufPath = '${tempDir.path}/sessoes/123/registro.yaml'
        ..enviadoNuvem = true,
    );

    final outPath = '${tempDir.path}/output_final.pdf';
    await notifier.startGeneration('Teste Protocolo', outPath, sessionId: '123');

    final savedRecord = await banco.obterSubmissaoPorIdSessao('123');
    expect(savedRecord, isNotNull);
    expect(savedRecord!.nomeProtocolo, 'Teste Protocolo');
    expect(savedRecord.tituloExibicao, 'Inspeção Estrutural Setor Norte');
    expect(savedRecord.pdfPath, '');
    expect(savedRecord.idSessao, '123');
    expect(savedRecord.epubPath, endsWith('sessoes${Platform.pathSeparator}123${Platform.pathSeparator}relatorio.epub'));
    expect(savedRecord.protobufPath, endsWith('registro.yaml'));
    expect(savedRecord.enviadoNuvem, isFalse);
    expect(savedRecord.status, SubmissionStatus.gerado);
    expect(notifier.state.pdfPath, isNull);
    expect(pdfAntigo.existsSync(), isFalse);
    expect(pdfSessaoAntigo.existsSync(), isFalse);
  });

  test('Deve processar fotos e vídeos referenciados no Registro empacotando poster em .jpg', () async {
    final fotoFile = File('${tempDir.path}/foto.webp')..writeAsBytesSync([1, 2]);
    final videoFile = File('${tempDir.path}/video.mp4')..writeAsBytesSync([3, 4]);
    final posterFile = File('${tempDir.path}/poster.jpg')..writeAsBytesSync([5, 6]);

    mediaService = _FakeMediaCompressorService(
      imagensComprimidas: {'uuid-foto': fotoFile},
      videosTranscodificados: {
        'uuid-video': (video: videoFile, poster: posterFile),
      },
    );
    notifier = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
    );

    final registroComMidias = Registro()
      ..idProtocolo = 'manutencao_ferragens'
      ..yamlConteudo = kYamlProtocoloManut
      ..respostas['foto'] = (Resposta()
        ..midia = (ReferenciaMidia()
          ..imagem = (ArquivoImagem()..uuid = 'uuid-foto')))
      ..respostas['video'] = (Resposta()
        ..midia = (ReferenciaMidia()
          ..video = (ArquivoVideo()..uuid = 'uuid-video')));

    await sessionManager.saveManifest(
      sessionId: 'sessao-midia',
      binarypb: Uint8List.fromList(registroComMidias.writeToBuffer()),
    );

    final kf10Path = await sessionManager.getMediaFilePath(
      sessionId: 'sessao-midia',
      mediaUuid: 'uuid-video_kf_10s',
      extension: '.jpg',
    );
    File(kf10Path).writeAsBytesSync([7, 8, 9]);
    final kf20Path = await sessionManager.getMediaFilePath(
      sessionId: 'sessao-midia',
      mediaUuid: 'uuid-video_kf_20s',
      extension: '.jpg',
    );
    File(kf20Path).writeAsBytesSync([10, 11, 12]);

    final outPath = '${tempDir.path}/relatorio.epub';
    await notifier.startGeneration(
      'Via com Fotos e Vídeos',
      outPath,
      sessionId: 'sessao-midia',
    );

    expect(notifier.state.isComplete, isTrue);
    expect(notifier.state.hasError, isFalse);
    expect(mediaService.fotosSolicitadas, contains('uuid-foto'));
    expect(mediaService.videosSolicitados, contains('uuid-video'));

    final zip = ZipDecoder().decodeBytes(File(outPath).readAsBytesSync());
    final nomes = zip.files.map((f) => f.name).toSet();
    expect(nomes, contains('OEBPS/midias/uuid-video_poster.jpg'));
    expect(nomes, contains('OEBPS/midias/uuid-video_kf_10s.jpg'));
    expect(nomes, contains('OEBPS/midias/uuid-video_kf_20s.jpg'));
  });

  test('Deve empacotar documento PDF original bit-a-bit e páginas WebP rasterizadas no EPUB 3 com assinatura XML-DSig válida', () async {
    final bytesPdfAssinadoGovBr = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D, 0x31, 0x2E, 0x37, 0xAA, 0xBB]);
    await sessionManager.saveOriginalMedia(
      sessionId: 'sessao-doc-pdf',
      mediaUuid: 'uuid-nf-pdf',
      extension: '.pdf',
      bytes: bytesPdfAssinadoGovBr,
    );

    final pag1File = File('${tempDir.path}/p1.webp')..writeAsBytesSync([10, 11, 12]);
    final pag2File = File('${tempDir.path}/p2.webp')..writeAsBytesSync([20, 21, 22]);

    mediaService = _FakeMediaCompressorService(
      documentosRasterizados: {
        'uuid-nf-pdf': [pag1File, pag2File],
      },
    );
    notifier = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
    );

    final grupoMat = GrupoRepetido()
      ..idLista = 'lista_materiais_cadastro'
      ..idItem = 'item_mat_1'
      ..idTipo = 'chumbador_mecanico'
      ..respostasItem['mat_nota_fiscal'] = (Resposta()
        ..midia = (ReferenciaMidia()
          ..documento = (ArquivoDocumento()
            ..uuid = 'uuid-nf-pdf'
            ..tipoOriginal = 'application/pdf'
            ..nomeOriginal = 'nota_fiscal_govbr.pdf'
            ..quantidadePaginas = 0)));

    final registroComPdf = Registro()
      ..idProtocolo = 'cadastro_material'
      ..yamlConteudo = kYamlProtocoloMaterial
      ..respostas['mat_nome'] = (Resposta()..texto = 'Chumbador com NF em PDF')
      ..listas.add(grupoMat);

    await sessionManager.saveManifest(
      sessionId: 'sessao-doc-pdf',
      binarypb: Uint8List.fromList(registroComPdf.writeToBuffer()),
    );

    final outPath = '${tempDir.path}/relatorio_com_pdf.epub';
    await notifier.startGeneration(
      'Cadastro de Material',
      outPath,
      sessionId: 'sessao-doc-pdf',
    );

    expect(notifier.state.isComplete, isTrue);
    expect(notifier.state.hasError, isFalse);
    expect(mediaService.documentosSolicitados, contains('uuid-nf-pdf'));

    final zip = ZipDecoder().decodeBytes(File(outPath).readAsBytesSync());
    final mapaArquivos = <String, List<int>>{};
    for (final f in zip.files) {
      if (f.isFile) {
        mapaArquivos[f.name] = f.content as List<int>;
      }
    }

    // Verifica preservação bit-a-bit do PDF original e das páginas WebP
    expect(mapaArquivos['OEBPS/midias/uuid-nf-pdf.pdf'], equals(bytesPdfAssinadoGovBr));
    expect(mapaArquivos['OEBPS/midias/uuid-nf-pdf_p1.webp'], equals([10, 11, 12]));
    expect(mapaArquivos['OEBPS/midias/uuid-nf-pdf_p2.webp'], equals([20, 21, 22]));

    // Verifica declaração no content.opf
    final opfXml = utf8.decode(mapaArquivos['OEBPS/content.opf']!);
    expect(opfXml, contains('href="midias/uuid-nf-pdf.pdf" media-type="application/pdf"'));
    expect(opfXml, contains('href="midias/uuid-nf-pdf_p1.webp" media-type="image/webp"'));
    expect(opfXml, contains('href="midias/uuid-nf-pdf_p2.webp" media-type="image/webp"'));

    // Verifica que o relatorio.xhtml referencia o PDF original e ambas as páginas
    final xhtml = utf8.decode(mapaArquivos['OEBPS/relatorio.xhtml']!);
    expect(xhtml, contains('href="midias/uuid-nf-pdf.pdf" download="nota_fiscal_govbr.pdf"'));
    expect(xhtml, contains('src="midias/uuid-nf-pdf_p1.webp"'));
    expect(xhtml, contains('src="midias/uuid-nf-pdf_p2.webp"'));

    // Verifica que a assinatura XML-DSig cobre o PDF e as páginas WebP
    final publicKeyPem = await cryptoService.getPublicKeyPem();
    final sigXml = utf8.decode(mapaArquivos['META-INF/signatures.xml']!);
    expect(sigXml, contains('URI="OEBPS/midias/uuid-nf-pdf.pdf"'));
    expect(sigXml, contains('URI="OEBPS/midias/uuid-nf-pdf_p1.webp"'));
    expect(sigXml, contains('URI="OEBPS/midias/uuid-nf-pdf_p2.webp"'));
    expect(
      xmlSigner.verificarAssinatura(
        signaturesXml: sigXml,
        arquivos: mapaArquivos,
        publicKeyPem: publicKeyPem,
      ),
      isTrue,
    );
  });

  test('Deve incorporar materiais assinados em OEBPS/materiais/<uuid>/, exibir seus títulos reais no nav.xhtml, validar ambas as assinaturas XML-DSig, atualizar na re-geração e manter fallback se removido do catálogo', () async {
    // 1. Gerar e assinar um material v1 no catálogo
    final registroMatV1 = Registro()
      ..idProtocolo = 'cadastro_material'
      ..yamlConteudo = kYamlProtocoloMaterial
      ..respostas['mat_nome'] = (Resposta()..texto = 'Chumbador Químico Inox 316 v1')
      ..respostas['mat_codigo_associacao'] = (Resposta()..texto = 'LOTE-001');
    await sessionManager.saveManifest(
      sessionId: 'uuid-mat-inox',
      binarypb: Uint8List.fromList(registroMatV1.writeToBuffer()),
    );

    final caminhoEpubMat = '${tempDir.path}/mat_inox.epub';
    await notifier.startGeneration(
      'Cadastro de Material',
      caminhoEpubMat,
      sessionId: 'uuid-mat-inox',
    );
    expect(notifier.state.isComplete, isTrue);

    final matRecordV1 = await banco.obterSubmissaoPorIdSessao('uuid-mat-inox');
    expect(matRecordV1, isNotNull);
    expect(matRecordV1!.isMaterial, isTrue);
    expect(matRecordV1.tituloExibicao, 'Chumbador Químico Inox 316 v1');

    // 2. Gerar relatório de manutenção que utiliza 'uuid-mat-inox'
    final grupoAcao = GrupoRepetido()
      ..idLista = 'lista_acoes_via_c'
      ..idItem = 'item_acao_1'
      ..idTipo = 'grampo'
      ..respostasItem['ref_mat_grampo'] = (Resposta()..texto = 'uuid-mat-inox');

    final registroManut = Registro()
      ..idProtocolo = 'manutencao_ferragens'
      ..yamlConteudo = kYamlProtocoloManut
      ..respostas['via_nome'] = (Resposta()..texto = 'Via Paredão Sul')
      ..respostas['lista_materiais_c'] = (Resposta()..texto = 'uuid-mat-inox')
      ..listas.add(grupoAcao);

    await sessionManager.saveManifest(
      sessionId: 'sessao-manut-1',
      binarypb: Uint8List.fromList(registroManut.writeToBuffer()),
    );

    final caminhoEpubManut = '${tempDir.path}/manut_1.epub';
    await notifier.startGeneration(
      'Manutenção de Ferragens',
      caminhoEpubManut,
      sessionId: 'sessao-manut-1',
    );
    expect(notifier.state.isComplete, isTrue);

    // 3. Verificar estrutura do EPUB da manutenção e validade das assinaturas XML-DSig
    final publicKeyPem = await cryptoService.getPublicKeyPem();
    final zipManut1 = ZipDecoder().decodeBytes(File(caminhoEpubManut).readAsBytesSync());
    final mapaArquivosManut1 = <String, List<int>>{};
    for (final f in zipManut1.files) {
      if (f.isFile) {
        mapaArquivosManut1[f.name] = f.content as List<int>;
      }
    }

    // Verifica que o material v1 está em OEBPS/materiais/uuid-mat-inox/ com registro.yaml e schemas .proto
    expect(
      mapaArquivosManut1.containsKey('OEBPS/materiais/uuid-mat-inox/META-INF/signatures.xml'),
      isTrue,
    );
    expect(
      mapaArquivosManut1.containsKey('OEBPS/materiais/uuid-mat-inox/OEBPS/dados/registro.yaml'),
      isTrue,
    );
    expect(
      mapaArquivosManut1.containsKey('OEBPS/materiais/uuid-mat-inox/OEBPS/dados/registro.proto'),
      isTrue,
    );
    expect(
      mapaArquivosManut1.containsKey('OEBPS/materiais/uuid-mat-inox/OEBPS/dados/wizard.proto'),
      isTrue,
    );
    expect(
      mapaArquivosManut1.containsKey('OEBPS/dados/registro.yaml'),
      isTrue,
    );
    expect(
      mapaArquivosManut1.containsKey('OEBPS/dados/registro.proto'),
      isTrue,
    );
    expect(
      mapaArquivosManut1.containsKey('OEBPS/dados/wizard.proto'),
      isTrue,
    );
    final xhtmlMatEmbutidoV1 = utf8.decode(
      mapaArquivosManut1['OEBPS/materiais/uuid-mat-inox/OEBPS/relatorio.xhtml']!,
    );
    expect(xhtmlMatEmbutidoV1, contains('Chumbador Químico Inox 316 v1'));

    // Verifica que o nav.xhtml e o relatorio.xhtml da manutenção apontam para materiais/uuid-mat-inox/OEBPS/relatorio.xhtml com o título real
    final navManut1 = utf8.decode(mapaArquivosManut1['OEBPS/nav.xhtml']!);
    expect(navManut1, contains('Chumbador Químico Inox 316 v1'));
    final xhtmlManut1 = utf8.decode(mapaArquivosManut1['OEBPS/relatorio.xhtml']!);
    expect(
      xhtmlManut1,
      contains('href="materiais/uuid-mat-inox/OEBPS/relatorio.xhtml"'),
    );
    expect(xhtmlManut1, contains('Chumbador Químico Inox 316 v1'));

    // Valida assinatura XML-DSig principal da manutenção
    final sigManutXml = utf8.decode(mapaArquivosManut1['META-INF/signatures.xml']!);
    expect(
      xmlSigner.verificarAssinatura(
        signaturesXml: sigManutXml,
        arquivos: mapaArquivosManut1,
        publicKeyPem: publicKeyPem,
      ),
      isTrue,
    );

    // Valida assinatura XML-DSig original do material isoladamente a partir da subpasta OEBPS/materiais/uuid-mat-inox/
    const prefixoSubpasta = 'OEBPS/materiais/uuid-mat-inox/';
    final arquivosSubpastaMat = <String, List<int>>{};
    for (final entrada in mapaArquivosManut1.entries) {
      if (entrada.key.startsWith(prefixoSubpasta)) {
        arquivosSubpastaMat[entrada.key.substring(prefixoSubpasta.length)] =
            entrada.value;
      }
    }
    final sigMatOriginalXml = utf8.decode(
      arquivosSubpastaMat['META-INF/signatures.xml']!,
    );
    expect(
      xmlSigner.verificarAssinatura(
        signaturesXml: sigMatOriginalXml,
        arquivos: arquivosSubpastaMat,
        publicKeyPem: publicKeyPem,
      ),
      isTrue,
    );

    // 4. Editar e re-assinar o material no catálogo (v2) e re-gerar a manutenção -> deve atualizar para v2!
    final registroMatV2 = Registro()
      ..idProtocolo = 'cadastro_material'
      ..yamlConteudo = kYamlProtocoloMaterial
      ..respostas['mat_nome'] = (Resposta()..texto = 'Chumbador Químico Inox 316 v2 Repassivado')
      ..respostas['mat_codigo_associacao'] = (Resposta()..texto = 'LOTE-002');
    await sessionManager.saveManifest(
      sessionId: 'uuid-mat-inox',
      binarypb: Uint8List.fromList(registroMatV2.writeToBuffer()),
    );
    await notifier.startGeneration(
      'Cadastro de Material',
      caminhoEpubMat,
      sessionId: 'uuid-mat-inox',
    );

    // Re-gerar a manutenção
    await notifier.startGeneration(
      'Manutenção de Ferragens',
      caminhoEpubManut,
      sessionId: 'sessao-manut-1',
    );

    final zipManut2 = ZipDecoder().decodeBytes(File(caminhoEpubManut).readAsBytesSync());
    final xhtmlMatEmbutidoV2 = utf8.decode(
      zipManut2.files
          .firstWhere((f) => f.name == 'OEBPS/materiais/uuid-mat-inox/OEBPS/relatorio.xhtml')
          .content as List<int>,
    );
    expect(xhtmlMatEmbutidoV2, contains('Chumbador Químico Inox 316 v2 Repassivado'));

    // 5. Excluir o material do catálogo local e re-gerar a manutenção -> deve manter fallback da cópia v2 já embutida!
    await banco.deletarSubmissaoPorIdSessao('uuid-mat-inox');
    File(caminhoEpubMat).deleteSync();

    await notifier.startGeneration(
      'Manutenção de Ferragens',
      caminhoEpubManut,
      sessionId: 'sessao-manut-1',
    );
    expect(notifier.state.isComplete, isTrue);

    final zipManut3 = ZipDecoder().decodeBytes(File(caminhoEpubManut).readAsBytesSync());
    final xhtmlMatFallback = utf8.decode(
      zipManut3.files
          .firstWhere((f) => f.name == 'OEBPS/materiais/uuid-mat-inox/OEBPS/relatorio.xhtml')
          .content as List<int>,
    );
    expect(xhtmlMatFallback, contains('Chumbador Químico Inox 316 v2 Repassivado'));
  });

  test('Deve registrar estado de erro quando ocorre falha durante a esteira', () async {
    final recoveryComFalha = _FakeGenerationRecoveryService(
      tempDir,
      falharAoIniciar: true,
    );
    final notifierFalha = GenerationNotifier(
      mediaService,
      recoveryComFalha,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
    );

    final loggerFake = RegistroLoggerFake();
    RegistroLogger.instancia = loggerFake;
    addTearDown(RegistroLogger.resetarParaTestes);

    await notifierFalha.startGeneration(
      'Teste Falha',
      '${tempDir.path}/invalida/teste.pdf',
      sessionId: 'sessao-falha',
    );

    expect(notifierFalha.state.hasError, isTrue);
    expect(notifierFalha.state.isComplete, isFalse);
    expect(notifierFalha.state.errorMessage, contains('Falha catastrófica'));
    expect(loggerFake.errosRegistrados, hasLength(1));
  });

  test('GenerationState copyWith atualiza todos os campos corretamente', () {
    final estado = GenerationState();
    final atualizado = estado.copyWith(
      progress: 0.5,
      status: 'Status teste',
      isComplete: true,
      hasError: true,
      errorMessage: 'Erro teste',
      outputPath: '/saida.pdf',
      epubPath: '/saida.epub',
      pdfPath: '/saida.pdf',
      sessionId: 'sessao_99',
      title: 'Título Teste',
    );

    expect(atualizado.progress, 0.5);
    expect(atualizado.status, 'Status teste');
    expect(atualizado.isComplete, isTrue);
    expect(atualizado.hasError, isTrue);
    expect(atualizado.errorMessage, 'Erro teste');
    expect(atualizado.outputPath, '/saida.pdf');
    expect(atualizado.epubPath, '/saida.epub');
    expect(atualizado.pdfPath, '/saida.pdf');
    expect(atualizado.sessionId, 'sessao_99');
    expect(atualizado.title, 'Título Teste');
  });

  test('startGeneration sem yamlConteudo recusa geração e registra FormatException no estado', () async {
    final outPath = '${tempDir.path}/relatorio_sem_sessao.pdf';
    await notifier.startGeneration('Vistoria sem Sessao', outPath);
    expect(notifier.state.hasError, isTrue);
    expect(notifier.state.isComplete, isFalse);
  });

  test('GenerationNotifier aceita estadoInicial opcional para renderização determinística sem mocks', () {
    final inicial = GenerationState(
      progress: 0.75,
      status: 'Empacotando EPUB...',
      sessionId: 'sessao_inicial',
      title: 'Via Agulha',
    );
    final notifierInicial = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      inicial,
    );
    expect(notifierInicial.state.progress, equals(0.75));
    expect(notifierInicial.state.status, equals('Empacotando EPUB...'));
    expect(notifierInicial.state.sessionId, equals('sessao_inicial'));
    expect(notifierInicial.state.title, equals('Via Agulha'));
  });

  test('GenerationNotifier pode ser instanciado com construtor padrão sem parâmetros opcionais', () {
    final n = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
    );
    expect(n, isNotNull);
  });

  test('Providers do generation_provider provêm instâncias válidas', () {
    final container = ProviderContainer(
      overrides: [
        generationRecoveryProvider.overrideWithValue(recoveryService),
        mediaCompressorProvider.overrideWithValue(mediaService),
        cryptoServiceProvider.overrideWithValue(cryptoService),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(mediaCompressorProvider), isNotNull);
    expect(container.read(generationRecoveryProvider), isNotNull);
    expect(container.read(epubDocumentBuilderProvider), isNotNull);
    expect(container.read(epubPackagerServiceProvider), isNotNull);
    expect(container.read(xmlDsigSignerProvider), isNotNull);
    expect(container.read(generationProvider), isA<GenerationState>());
  });

  test('Deve processar múltiplas mídias (fotos, vídeos e PDFs) contidas na mesma Resposta.lista', () async {
    final fotoFile = File('${tempDir.path}/foto_multi.webp')..writeAsBytesSync([1, 2]);
    final videoFile = File('${tempDir.path}/video_multi.mp4')..writeAsBytesSync([3, 4]);
    final posterFile = File('${tempDir.path}/poster_multi.webp')..writeAsBytesSync([5, 6]);
    final pag1File = File('${tempDir.path}/doc_multi_p1.webp')..writeAsBytesSync([7, 8]);

    await sessionManager.saveOriginalMedia(
      sessionId: 'sessao-multi-midia',
      mediaUuid: 'uuid-doc-multi',
      extension: '.pdf',
      bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
    );

    mediaService = _FakeMediaCompressorService(
      imagensComprimidas: {'uuid-foto-multi': fotoFile},
      videosTranscodificados: {
        'uuid-video-multi': (video: videoFile, poster: posterFile),
      },
      documentosRasterizados: {
        'uuid-doc-multi': [pag1File],
      },
    );
    notifier = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
    );

    final respostaMulti = Resposta(
      lista: ListaRespostas(
        valores: [
          Resposta(
            midia: ReferenciaMidia(
              imagem: ArquivoImagem(uuid: 'uuid-foto-multi'),
            ),
          ),
          Resposta(
            midia: ReferenciaMidia(
              video: ArquivoVideo(uuid: 'uuid-video-multi'),
            ),
          ),
          Resposta(
            midia: ReferenciaMidia(
              documento: ArquivoDocumento(
                uuid: 'uuid-doc-multi',
                nomeOriginal: 'ensaios.pdf',
                quantidadePaginas: 1,
              ),
            ),
          ),
        ],
      ),
    );

    final registroMulti = Registro()
      ..idProtocolo = 'cadastro_material'
      ..yamlConteudo = kYamlProtocoloMaterial
      ..respostas['etapa_midias'] = respostaMulti;

    await sessionManager.saveManifest(
      sessionId: 'sessao-multi-midia',
      binarypb: Uint8List.fromList(registroMulti.writeToBuffer()),
    );

    final outPath = '${tempDir.path}/relatorio_multi.epub';
    await notifier.startGeneration(
      'Cadastro Multi Mídias',
      outPath,
      sessionId: 'sessao-multi-midia',
    );

    expect(notifier.state.isComplete, isTrue);
    expect(mediaService.fotosSolicitadas, contains('uuid-foto-multi'));
    expect(mediaService.videosSolicitados, contains('uuid-video-multi'));
    expect(mediaService.documentosSolicitados, contains('uuid-doc-multi'));
  });

  test('Deve gerar EPUB 3 localizado no idioma preferido do banco com fontes Noto Sans assinadas no META-INF/signatures.xml', () async {
    await banco.salvarConfiguracao(
      AppConfigRecord()..idiomaPreferido = 'ja',
    );

    final yamlInspecao = File('assets/protocols/inspecao_visual.yaml').readAsStringSync();
    final registro = Registro()
      ..idProtocolo = 'inspecao_visual'
      ..versaoProtocolo = '2'
      ..yamlConteudo = yamlInspecao
      ..respostas['via_nome'] = (Resposta()..texto = 'Fuji North Ridge')
      ..respostas['avaliacao_condicao'] = (Resposta()..texto = 'liberada');

    await sessionManager.saveManifest(
      sessionId: 'sessao-ja-1',
      binarypb: Uint8List.fromList(registro.writeToBuffer()),
    );

    final outPath = '${tempDir.path}/relatorio_ja.epub';
    await notifier.startGeneration(
      'Inspeção Visual',
      outPath,
      sessionId: 'sessao-ja-1',
    );

    expect(notifier.state.isComplete, isTrue);
    final zip = ZipDecoder().decodeBytes(File(outPath).readAsBytesSync());
    final mapaArquivos = <String, List<int>>{};
    for (final f in zip.files) {
      if (f.isFile) {
        mapaArquivos[f.name] = f.content as List<int>;
      }
    }

    expect(mapaArquivos.containsKey('OEBPS/fonts/NotoSans-Regular.ttf'), isTrue);
    expect(mapaArquivos.containsKey('OEBPS/fonts/NotoSansJP-Regular.ttf'), isTrue);
    expect(mapaArquivos.containsKey('OEBPS/fonts/NotoSansArabic-Regular.ttf'), isFalse);

    final opfXml = utf8.decode(mapaArquivos['OEBPS/content.opf']!);
    expect(opfXml, contains('<dc:language>ja</dc:language>'));
    expect(opfXml, contains('href="fonts/NotoSansJP-Regular.ttf" media-type="font/ttf"'));

    final xhtml = utf8.decode(mapaArquivos['OEBPS/relatorio.xhtml']!);
    expect(xhtml, contains('lang="ja"'));
    expect(xhtml, contains('固定支点の目視点検'));
    expect(xhtml, contains('登攀可能（開放）'));

    final sigXml = utf8.decode(mapaArquivos['META-INF/signatures.xml']!);
    expect(sigXml, contains('URI="OEBPS/fonts/NotoSans-Regular.ttf"'));
    expect(sigXml, contains('URI="OEBPS/fonts/NotoSansJP-Regular.ttf"'));

    final publicKeyPem = await cryptoService.getPublicKeyPem();
    expect(
      xmlSigner.verificarAssinatura(
        signaturesXml: sigXml,
        arquivos: mapaArquivos,
        publicKeyPem: publicKeyPem,
      ),
      isTrue,
    );
  });

  test('Quando idiomaPreferido é nulo no banco, resolve o idioma ativo via provedor de locale (it e ar) sem cair em pt-BR', () async {
    final yamlInspecao = File('assets/protocols/inspecao_visual.yaml').readAsStringSync();
    final registro = Registro()
      ..idProtocolo = 'inspecao_visual'
      ..versaoProtocolo = '2'
      ..yamlConteudo = yamlInspecao
      ..respostas['via_nome'] = (Resposta()..texto = 'Via Dolomiti')
      ..respostas['avaliacao_condicao'] = (Resposta()..texto = 'liberada');

    await sessionManager.saveManifest(
      sessionId: 'sessao-it-auto',
      binarypb: Uint8List.fromList(registro.writeToBuffer()),
    );

    final containerIt = ProviderContainer(
      overrides: [
        bancoDadosLocalProvider.overrideWithValue(banco),
        localesSistemaProvider.overrideWithValue(const [Locale('it', 'IT')]),
        generationRecoveryProvider.overrideWithValue(recoveryService),
        mediaCompressorProvider.overrideWithValue(mediaService),
        sessionBundleManagerProvider.overrideWithValue(sessionManager),
        cryptoServiceProvider.overrideWithValue(cryptoService),
      ],
    );
    addTearDown(containerIt.dispose);

    final outIt = '${tempDir.path}/relatorio_it_auto.epub';
    final notifierIt = containerIt.read(generationProvider.notifier);
    await notifierIt.startGeneration(
      'Ispezione Visiva',
      outIt,
      sessionId: 'sessao-it-auto',
    );
    expect(notifierIt.state.isComplete, isTrue);

    final zipIt = ZipDecoder().decodeBytes(File(outIt).readAsBytesSync());
    final opfIt = utf8.decode(
      zipIt.files.firstWhere((f) => f.name == 'OEBPS/content.opf').content as List<int>,
    );
    final xhtmlIt = utf8.decode(
      zipIt.files.firstWhere((f) => f.name == 'OEBPS/relatorio.xhtml').content as List<int>,
    );
    expect(opfIt, contains('<dc:language>it</dc:language>'));
    expect(xhtmlIt, contains('lang="it"'));
    expect(xhtmlIt, contains('Ispezione Visiva delle Protezioni Fisse'));

    // Também testa árabe (RTL + NotoSansArabic) com idiomaPreferido nulo
    await sessionManager.saveManifest(
      sessionId: 'sessao-ar-auto',
      binarypb: Uint8List.fromList(registro.writeToBuffer()),
    );
    final notifierAr = GenerationNotifier(
      mediaService,
      recoveryService,
      sessionManager,
      banco,
      epubBuilder,
      epubPackager,
      xmlSigner,
      cryptoService,
      null,
      () => const Locale('ar'),
    );
    final outAr = '${tempDir.path}/relatorio_ar_auto.epub';
    await notifierAr.startGeneration(
      'الفحص البصري',
      outAr,
      sessionId: 'sessao-ar-auto',
    );
    expect(notifierAr.state.isComplete, isTrue);

    final zipAr = ZipDecoder().decodeBytes(File(outAr).readAsBytesSync());
    final nomesAr = zipAr.files.map((f) => f.name).toSet();
    expect(nomesAr, contains('OEBPS/fonts/NotoSansArabic-Regular.ttf'));
    final xhtmlAr = utf8.decode(
      zipAr.files.firstWhere((f) => f.name == 'OEBPS/relatorio.xhtml').content as List<int>,
    );
    expect(xhtmlAr, contains('lang="ar" dir="rtl"'));
  });

  test(
    'Sem idiomaPreferido no banco, resolve pela lista ordenada de localesSistemaProvider e usa PlatformDispatcher.instance.locales quando sem provedorLocaleAtivo',
    () async {
      final yamlInspecao = File(
        'assets/protocols/inspecao_visual.yaml',
      ).readAsStringSync();
      final registro = Registro()
        ..idProtocolo = 'inspecao_visual'
        ..versaoProtocolo = '2'
        ..yamlConteudo = yamlInspecao
        ..respostas['via_nome'] = (Resposta()..texto = 'Route Oranje')
        ..respostas['avaliacao_condicao'] = (Resposta()..texto = 'liberada');

      await sessionManager.saveManifest(
        sessionId: 'sessao-nl-locales-so',
        binarypb: Uint8List.fromList(registro.writeToBuffer()),
      );

      final containerNl = ProviderContainer(
        overrides: [
          bancoDadosLocalProvider.overrideWithValue(banco),
          localesSistemaProvider.overrideWithValue(const [
            Locale('ko', 'KR'),
            Locale('nl', 'NL'),
          ]),
          generationRecoveryProvider.overrideWithValue(recoveryService),
          mediaCompressorProvider.overrideWithValue(mediaService),
          sessionBundleManagerProvider.overrideWithValue(sessionManager),
          cryptoServiceProvider.overrideWithValue(cryptoService),
        ],
      );
      addTearDown(containerNl.dispose);

      final outNl = '${tempDir.path}/relatorio_nl_locales_so.epub';
      final notifierNl = containerNl.read(generationProvider.notifier);
      await notifierNl.startGeneration(
        'Visuele Inspectie',
        outNl,
        sessionId: 'sessao-nl-locales-so',
      );
      expect(notifierNl.state.isComplete, isTrue);

      final zipNl = ZipDecoder().decodeBytes(File(outNl).readAsBytesSync());
      final opfNl = utf8.decode(
        zipNl.files.firstWhere((f) => f.name == 'OEBPS/content.opf').content
            as List<int>,
      );
      final xhtmlNl = utf8.decode(
        zipNl.files.firstWhere((f) => f.name == 'OEBPS/relatorio.xhtml').content
            as List<int>,
      );
      expect(opfNl, contains('<dc:language>nl</dc:language>'));
      expect(xhtmlNl, contains('lang="nl"'));

      // Também exercita diretamente o caminho sem provedorLocaleAtivo (PlatformDispatcher.instance.locales)
      await sessionManager.saveManifest(
        sessionId: 'sessao-platform-dispatcher-locales',
        binarypb: Uint8List.fromList(registro.writeToBuffer()),
      );
      final notifierDireto = GenerationNotifier(
        mediaService,
        recoveryService,
        sessionManager,
        banco,
        epubBuilder,
        epubPackager,
        xmlSigner,
        cryptoService,
      );
      final outDireto = '${tempDir.path}/relatorio_platform_locales.epub';
      await notifierDireto.startGeneration(
        'Inspection',
        outDireto,
        sessionId: 'sessao-platform-dispatcher-locales',
      );
      expect(notifierDireto.state.isComplete, isTrue);

      final esperadoBcp47 = ResolvedorIdioma.obterTagBcp47Laudo(
        ResolvedorIdioma.resolver(
          localesSistema: PlatformDispatcher.instance.locales,
        ).languageCode,
      );
      final zipDireto = ZipDecoder().decodeBytes(
        File(outDireto).readAsBytesSync(),
      );
      final opfDireto = utf8.decode(
        zipDireto.files.firstWhere((f) => f.name == 'OEBPS/content.opf').content
            as List<int>,
      );
      expect(opfDireto, contains('<dc:language>$esperadoBcp47</dc:language>'));
    },
  );
}
