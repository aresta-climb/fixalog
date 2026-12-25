///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$en comum = _Translations$comum$en._(_root);
	@override late final _Translations$configuracoes$en configuracoes = _Translations$configuracoes$en._(_root);
	@override late final _Translations$historico$en historico = _Translations$historico$en._(_root);
	@override late final _Translations$identidade$en identidade = _Translations$identidade$en._(_root);
	@override late final _Translations$navegacao$en navegacao = _Translations$navegacao$en._(_root);
	@override late final _Translations$protocolos$en protocolos = _Translations$protocolos$en._(_root);
	@override late final _Translations$relatorios$en relatorios = _Translations$relatorios$en._(_root);
	@override late final _Translations$termos$en termos = _Translations$termos$en._(_root);
	@override late final _Translations$wizard$en wizard = _Translations$wizard$en._(_root);
}

// Path: comum
class _Translations$comum$en extends Translations$comum$pt_BR {
	_Translations$comum$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get sim => 'Yes';
	@override String get nao => 'No';
	@override String get cancelar => 'Cancel';
	@override String get cancelarCaixaAlta => 'CANCEL';
	@override String get removerCaixaAlta => 'REMOVE';
	@override String get fechar => 'Close';
	@override String get fecharCaixaAlta => 'CLOSE';
	@override String get tentarNovamente => 'Try again';
	@override String erro({required Object detalhe}) => 'Error: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'Fatal error reading database: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$en extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Settings';
	@override String get seletorIdiomaTitulo => 'App Language';
	@override String get seletorIdiomaSubtitulo => 'Changes the language of the interface, protocols, and new reports';
	@override String get secaoIdentidadeTitulo => 'Account and Cryptographic Identity';
	@override String get rotuloContaOidc => 'OIDC Account';
	@override String get contaOidcNaoVinculada => 'Not linked (local mode)';
	@override String get rotuloFingerprintChave => 'ECDSA P-256 Key';
	@override String get botaoGerenciarIdentidade => 'LINK / EDIT OIDC ACCOUNT';
	@override String get secaoGovernancaTitulo => 'GOVERNANCE AND LEGAL TERMS';
	@override String termosVersaoAceita({required Object versao}) => 'Accepted version: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'Consented at: ${dataHora}';
	@override String get termosPendente => 'Acceptance pending';
	@override String get botaoConsultarTermos => 'VIEW TERMS & PRIVACY POLICY';
	@override String get secaoComunidadeTitulo => 'SUPPORT, FEEDBACK & COMMUNITY';
	@override String get botaoFeedback => 'REPORT ISSUE OR SUGGESTION';
	@override String get botaoWhatsapp => 'ARESTA COMMUNITY ON WHATSAPP';
	@override String get botaoPortalWeb => 'OFFICIAL ARESTA CLIMB PORTAL';
	@override late final _Translations$configuracoes$feedback$en feedback = _Translations$configuracoes$feedback$en._(_root);
}

// Path: historico
class _Translations$historico$en extends Translations$historico$pt_BR {
	_Translations$historico$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'History';
	@override String get subtitulo => 'Completed maintenance records';
	@override String get tooltipSincronizar => 'Sync with cloud';
	@override String get metricaLogsTotais => 'TOTAL LOGS';
	@override String get metricaUltimoLog => 'LATEST LOG';
	@override String get abaManutencoes => 'MAINTENANCE';
	@override String get abaMateriais => 'MATERIALS';
	@override String get vazioRelatorios => 'No reports completed.';
	@override String get vazioMateriais => 'No materials registered.';
	@override String get statusEmProgresso => 'IN PROGRESS';
	@override String get statusGerado => 'GENERATED';
	@override String get acaoContinuar => 'Continue filling out';
	@override String get acaoAbrirRelatorio => 'Open Report';
	@override String get acaoEditar => 'Edit';
	@override String get acaoDuplicar => 'Create copy';
	@override String get acaoExcluir => 'Delete';
	@override String get dialogoDuplicando => 'Creating copy of report...';
	@override String get confirmarExclusaoTitulo => 'Delete Protocol';
	@override String confirmarExclusaoCorpo({required Object titulo}) => 'Are you sure you want to permanently delete "${titulo}"?';
	@override String erroCarregarSessao({required Object erro}) => 'Error loading session: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'Error creating copy: ${erro}';
	@override String get botaoCarregarMais => 'LOAD MORE';
	@override String get tituloPadraoProtocolo => 'Protocol';
}

// Path: identidade
class _Translations$identidade$en extends Translations$identidade$pt_BR {
	_Translations$identidade$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'CRYPTOGRAPHIC IDENTITY ACCOUNT (REQUIRED)';
	@override String get contaOidcDescricaoGoogleApple => 'Sign in with your Google or Apple account to link your technical identity and load your unified Aresta Climb profile.';
	@override String get contaOidcDescricaoGoogle => 'Sign in with your Google account to link your technical identity and load your unified Aresta Climb profile.';
	@override String get botaoContinuarGoogle => 'Continue with Google';
	@override String get botaoContinuarApple => 'Continue with Apple';
	@override String get botaoTrocarConta => 'Switch';
	@override String get botaoEscolherFoto => 'Choose photo';
	@override String get botaoUsarAvatarPadrao => 'Use default avatar';
	@override String get labelNomePublico => 'PUBLIC DISPLAY NAME (ARESTA CLIMB & FIXALOG)';
	@override String get hintNomePublico => 'E.G.: TONICO / ALEX HONNOLD';
	@override String get avisoNomePublico => 'Other users will see this public name on signed reports, topos, and comments across the Aresta Climb ecosystem.';
	@override String get labelAssociacao => 'CLIMBING CLUB / ASSOCIATION (OPTIONAL)';
	@override String get hintPesquisarClube => 'Search federation, association, or club...';
	@override String get hintAssociacaoOutro => 'E.G.: AAC / UIAA';
	@override String get opcaoNaoAssociado => 'Not affiliated';
	@override String get opcaoOutroClube => 'Other';
	@override String get segurancaHardwareTitulo => 'HARDWARE SECURITY';
	@override String get segurancaHardwareDescricao => 'By continuing, an ECDSA P-256 private key will be generated in this device\'s encrypted keystore and bound to your Google or Apple sign-in (OpenPubkey). Your maintenance records will be digitally signed with verifiable authorship.';
	@override String get permissoesTitulo => 'DEVICE PERMISSIONS';
	@override String get permissaoCamera => 'CAMERA ACCESS';
	@override String get permissaoGps => 'LOCATION (GPS)';
	@override String get botaoGerarChavesEntrar => 'GENERATE KEYS AND SIGN IN';
	@override String get erroProcessarAvatar => 'Could not process the selected image.';
	@override String get erroNomeVazio => 'Attention. Name cannot be empty.';
	@override String get erroAutenticacaoObrigatoria => 'Sign in with Google or Apple before continuing.';
	@override String get erroLoginOidc => 'Could not complete sign-in. Please try again.';
	@override String get erroSemConexaoOidc => 'No internet connection. Connect to the internet to link your account.';
	@override String get erroSemContaDispositivoOidc => 'No Google account found on this device. Add a Google account in your device settings and try again.';
	@override String get erroSalvarGenerico => 'Could not save your identity. Please try again.';
	@override late final _Translations$identidade$exclusaoAgendada$en exclusaoAgendada = _Translations$identidade$exclusaoAgendada$en._(_root);
}

// Path: navegacao
class _Translations$navegacao$en extends Translations$navegacao$pt_BR {
	_Translations$navegacao$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'New Protocol';
	@override String get abaHistorico => 'History';
	@override String get abaConfig => 'Settings';
}

// Path: protocolos
class _Translations$protocolos$en extends Translations$protocolos$pt_BR {
	_Translations$protocolos$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'INDEPENDENT MAINTAINER';
	@override String saudacaoComNome({required Object nome}) => 'Have a good day out, ${nome}.';
	@override String get saudacaoSemNome => 'Have a good day out.';
	@override String get secaoNovoRegistro => 'NEW MAINTENANCE LOG';
	@override String get botaoIniciar => 'START';
	@override String get tagPreventivo => 'PREVENTIVE PROTOCOL';
	@override String get tagTecnico => 'TECHNICAL PROTOCOL';
	@override String get tagRegistroLivre => 'FREE-FORM LOG';
	@override String get tagCatalogoInsumos => 'MATERIALS CATALOG';
	@override String get cardInspecaoTitulo => 'Visual Inspection of\nFixed Hardware';
	@override String get cardManutencaoTitulo => 'Fixed Hardware\nMaintenance';
	@override String get cardAberturaTitulo => 'Route Opening';
	@override String get cardExpressoTitulo => 'Express Log\n(Photos + Location)';
	@override String get cardMaterialTitulo => 'Material\nRegistration';
}

// Path: relatorios
class _Translations$relatorios$en extends Translations$relatorios$pt_BR {
	_Translations$relatorios$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'Technical Report';
	@override String get assuntoEpub => 'Fixalog Technical Report (EPUB 3)';
	@override late final _Translations$relatorios$geracao$en geracao = _Translations$relatorios$geracao$en._(_root);
	@override late final _Translations$relatorios$visualizador$en visualizador = _Translations$relatorios$visualizador$en._(_root);
	@override late final _Translations$relatorios$laudo$en laudo = _Translations$relatorios$laudo$en._(_root);
}

// Path: termos
class _Translations$termos$en extends Translations$termos$pt_BR {
	_Translations$termos$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'Terms of Use and Technical Audit';
	@override String get erroCarregar => 'Could not load the local terms of use. Please try again.';
	@override String get botaoTentarNovamente => 'Try Again';
	@override String get botaoLerPolitica => 'Read Privacy Policy';
	@override String get checkboxDeclaro => 'I have read and agree to the Terms of Use and Privacy Policy.';
	@override String get botaoAceitar => 'Accept Terms and Continue';
	@override String get politicaPrivacidadeTitulo => 'Privacy Policy - Fixalog';
}

// Path: wizard
class _Translations$wizard$en extends Translations$wizard$pt_BR {
	_Translations$wizard$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'STEP ${numero}';
	@override String get botaoVoltarPasso => 'RETURN TO THIS STEP';
	@override String get botaoConcluir => 'FINISH';
	@override String get botaoSeguinte => 'NEXT';
	@override String get botaoPular => 'SKIP';
	@override String botaoConcluirLista({required Object quantidade}) => 'FINISH LIST (${quantidade})';
	@override String get avisoCamposObrigatorios => 'Fill in all required fields to proceed.';
	@override String get avisoPassoAnteriorObrigatorio => 'Fill in all required fields of the previous step to proceed.';
	@override String get avisoCamposItemObrigatorios => 'Fill in the required fields for this item.';
	@override String get botaoAdicionarItem => 'ADD ITEM';
	@override String get botaoAdicionarOutro => 'ADD ANOTHER';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Minimum 1 required item.',
		other: 'Minimum ${n} required items.',
	);
	@override String get selecioneTipo => 'SELECT TYPE';
	@override String get botaoConfirmarItem => 'CONFIRM ITEM';
	@override String get removerItemTitulo => 'Remove item?';
	@override String removerItemCorpo({required Object item}) => 'Remove "${item}"?';
	@override String get hintTexto => 'Type here...';
	@override String get hintTextoArea => 'Type here... (supports **bold**, *italic*, # heading and lists)';
	@override String get hintNumeros => 'Numbers only';
	@override String get gpsDesativado => 'Location service disabled.';
	@override String get gpsCapturado => 'COORDINATES CAPTURED';
	@override String get gpsCapturar => 'CAPTURE GPS POSITION';
	@override String get midiaAdicionar => 'ADD MEDIA';
	@override String get midiaSubVazio => 'Photos, videos or PDFs';
	@override String get midiaSubMais => 'Add another photo, video or PDF';
	@override String get midiaPdfAnexado => 'ATTACHED PDF';
	@override String get midiaVideoGravado => 'RECORDED VIDEO';
	@override String get midiaFotoCapturada => 'CAPTURED PHOTO';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${nome} (1 p.)',
		other: '${nome} (${n} pp.)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Attachment #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'Remove media';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'PROCESSING MEDIA...',
		other: 'PROCESSING ${n} MEDIA FILES...',
	);
	@override String get midiaProcessandoSub => 'Saving and calculating integrity in background...';
	@override String get midiaModalTitulo => 'ADD MEDIA (PHOTO, VIDEO OR PDF)';
	@override String get midiaTirarFoto => 'Take Photo with Camera';
	@override String get midiaGravarVideo => 'Record Video with Camera';
	@override String get midiaEscolherGaleria => 'Choose from Gallery';
	@override String get midiaEscolherGaleriaSub => 'Photos and videos';
	@override String get midiaSelecionarPdf => 'Select PDF File';
	@override String get refMatVazioCatalogo => 'No materials registered in the catalog yet.\nTap below to register a new material.';
	@override String get refMatVazioBloco => 'No materials registered in Block 1.\nGo back and add materials first.';
	@override String get botaoCadastrarNovoMaterial => 'REGISTER NEW MATERIAL';
	@override String get conclusaoTitulo => 'PROTOCOL COMPLETED';
	@override String get conclusaoSubtitulo => 'All data has been collected offline.\nThe record is ready to be signed and exported.';
	@override String get botaoGerarRelatorio => 'GENERATE REPORT';
	@override String erroGerarRelatorio({required Object erro}) => 'Error generating report: ${erro}';
	@override String get tipoConteudoNaoSuportado => 'Unsupported content type';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'Unimplemented type: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Fixalog Report';
	@override String get sufixoCopia => 'Copy';
	@override late final _Translations$wizard$seletorVideo$en seletorVideo = _Translations$wizard$seletorVideo$en._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$en extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'What is your feedback about?';
	@override String get categoriaProtocolo => 'Protocol';
	@override String get categoriaAplicativo => 'App';
	@override String get hintDescricao => 'Describe the issue, question, or suggestion...';
	@override String get avisoOffline => 'Saved offline and sent automatically when online.';
	@override String get botaoEnviar => 'SEND FEEDBACK';
	@override String get sucessoEnvio => 'Feedback recorded! It will be sent as soon as connected.';
	@override String get navegar => 'Navigate';
	@override String get desenhar => 'Draw';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$en extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Account scheduled for deletion';
	@override String subtitulo({required Object dataHora}) => 'Your Aresta ecosystem account is scheduled for permanent deletion starting on ${dataHora}.';
	@override String get resumoImpacto => 'While deletion is scheduled, authenticated access to Fixalog is paused. You can cancel deletion now to restore normal access or sign out — your local reports and ECDSA cryptographic keys remain intact on this device.';
	@override String get botaoCancelar => 'CANCEL DELETION AND RETURN TO APP';
	@override String get botaoSair => 'SIGN OUT';
	@override String get cancelando => 'CANCELLING DELETION...';
	@override String get contaJaExcluida => 'This account has already been permanently deleted and can no longer be reactivated. Sign out to continue on this device.';
	@override String get erroSemConexao => 'No internet connection. Connect to the internet to cancel account deletion.';
	@override String get erroSessaoExpirada => 'Your session expired or was revoked. Sign out and sign in again to cancel deletion.';
	@override String get erroGenerico => 'Could not cancel deletion right now. Please try again shortly.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$en extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Sealing Fixalog Report';
	@override String get tituloConcluido => 'Report Ready';
	@override String get tituloFalha => 'Generation Failed';
	@override String get botaoVisualizar => 'VIEW REPORT';
	@override String get statusIniciando => 'Starting...';
	@override String get statusLendoDados => 'Reading session data...';
	@override String get statusProcessandoMidias => 'Processing media...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'Compressing photos and videos (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Transcoding videos (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'Processing PDF documents (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'Building EPUB 3 report...';
	@override String get statusAssinandoXml => 'Digitally signing with XML-DSig...';
	@override String get statusEmpacotandoEpub => 'Packaging EPUB 3 container...';
	@override String get statusSucesso => 'Report generated and signed successfully!';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$en extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'Share';
	@override String get tooltipExportarEpub => 'Export EPUB file';
	@override String get tooltipAbrirExterno => 'Open Externally';
	@override String get botaoCompartilhar => 'SHARE';
	@override String get carregando => 'Loading report...';
	@override String erroCarregar({required Object erro}) => 'Could not load the report:\n${erro}';
	@override String get erroSemCaminho => 'No EPUB or XHTML file path provided for viewing.';
	@override String erroCompartilharEpub({required Object erro}) => 'Error sharing EPUB: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'Error opening external app: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Error sharing web link: ${erro}';
	@override String get uploadTituloPublicando => 'Publishing report to Fixalog';
	@override String get uploadTituloSemInternet => 'No internet connection';
	@override String get uploadTituloFalha => 'Could not publish report';
	@override String get uploadDescricaoSemInternet => 'An internet connection is required to publish the report to the cloud and generate a shareable link. The upload will resume automatically in the background once signal returns.';
	@override String get uploadErroVerificacaoPadrao => 'Could not complete report verification on the server.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Uploading report blocks (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Verifying integrity and media on server (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'CANCEL UPLOAD';
	@override String get uploadBotaoContinuarSegundoPlano => 'CONTINUE IN BACKGROUND';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$en extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'Back to previous page';
	@override String get versaoResumidaSufixo => ' (Summary Version)';
	@override String get avisoResumoImpresso => 'This document is a printed representation. This PDF is an executive summary for quick printing. The full forensic report with high-resolution media, videos, and X.509 XML-DSig digital signature is contained in the corresponding EPUB 3 file.';
	@override String get rotuloSessao => 'SESSION';
	@override String get rotuloUrlCanonica => 'Canonical URL';
	@override String get rotuloNome => 'Name';
	@override String get rotuloAssociacao => 'Association';
	@override String get secaoAnexoCatalogoTitulo => 'APPENDIX — REFERENCED MATERIALS CATALOG';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'Download / Open Original PDF (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Page ${pagina} of ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'Page ${pagina} of ${nome}';
	@override String get videoNaoSuportado => 'Your viewer does not support video playback.';
	@override String get altFrameInspecao => 'Inspection frame';
	@override String get altQrCodeVideo => 'Video QR Code';
	@override String get legendaQrCodeVideo => 'Scan to watch the video of this fixed anchor online';
	@override String get altQrCodeRelatorioOficial => 'Official Report QR Code';
	@override String get navSumarioTitulo => 'Table of Contents';
	@override String get navSumarioCabecalho => 'Navigation Contents';
	@override String get navRelatorioVistoria => 'Inspection Report';
	@override String navItemMaterial({required Object nome}) => 'Material: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$en extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'Select video clip (max. ${limite}s)';
	@override String descricao({required Object duracao, required Object limite}) => 'The video is ${duracao} long. Select a segment of up to ${limite} seconds to include in the report:';
	@override String get botaoConfirmar => 'Confirm clip';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Yes',
			'comum.nao' => 'No',
			'comum.cancelar' => 'Cancel',
			'comum.cancelarCaixaAlta' => 'CANCEL',
			'comum.removerCaixaAlta' => 'REMOVE',
			'comum.fechar' => 'Close',
			'comum.fecharCaixaAlta' => 'CLOSE',
			'comum.tentarNovamente' => 'Try again',
			'comum.erro' => ({required Object detalhe}) => 'Error: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Fatal error reading database: ${erro}',
			'configuracoes.titulo' => 'Settings',
			'configuracoes.seletorIdiomaTitulo' => 'App Language',
			'configuracoes.seletorIdiomaSubtitulo' => 'Changes the language of the interface, protocols, and new reports',
			'configuracoes.secaoIdentidadeTitulo' => 'Account and Cryptographic Identity',
			'configuracoes.rotuloContaOidc' => 'OIDC Account',
			'configuracoes.contaOidcNaoVinculada' => 'Not linked (local mode)',
			'configuracoes.rotuloFingerprintChave' => 'ECDSA P-256 Key',
			'configuracoes.botaoGerenciarIdentidade' => 'LINK / EDIT OIDC ACCOUNT',
			'configuracoes.secaoGovernancaTitulo' => 'GOVERNANCE AND LEGAL TERMS',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Accepted version: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Consented at: ${dataHora}',
			'configuracoes.termosPendente' => 'Acceptance pending',
			'configuracoes.botaoConsultarTermos' => 'VIEW TERMS & PRIVACY POLICY',
			'configuracoes.secaoComunidadeTitulo' => 'SUPPORT, FEEDBACK & COMMUNITY',
			'configuracoes.botaoFeedback' => 'REPORT ISSUE OR SUGGESTION',
			'configuracoes.botaoWhatsapp' => 'ARESTA COMMUNITY ON WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'OFFICIAL ARESTA CLIMB PORTAL',
			'configuracoes.feedback.tituloSheet' => 'What is your feedback about?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protocol',
			'configuracoes.feedback.categoriaAplicativo' => 'App',
			'configuracoes.feedback.hintDescricao' => 'Describe the issue, question, or suggestion...',
			'configuracoes.feedback.avisoOffline' => 'Saved offline and sent automatically when online.',
			'configuracoes.feedback.botaoEnviar' => 'SEND FEEDBACK',
			'configuracoes.feedback.sucessoEnvio' => 'Feedback recorded! It will be sent as soon as connected.',
			'configuracoes.feedback.navegar' => 'Navigate',
			'configuracoes.feedback.desenhar' => 'Draw',
			'historico.titulo' => 'History',
			'historico.subtitulo' => 'Completed maintenance records',
			'historico.tooltipSincronizar' => 'Sync with cloud',
			'historico.metricaLogsTotais' => 'TOTAL LOGS',
			'historico.metricaUltimoLog' => 'LATEST LOG',
			'historico.abaManutencoes' => 'MAINTENANCE',
			'historico.abaMateriais' => 'MATERIALS',
			'historico.vazioRelatorios' => 'No reports completed.',
			'historico.vazioMateriais' => 'No materials registered.',
			'historico.statusEmProgresso' => 'IN PROGRESS',
			'historico.statusGerado' => 'GENERATED',
			'historico.acaoContinuar' => 'Continue filling out',
			'historico.acaoAbrirRelatorio' => 'Open Report',
			'historico.acaoEditar' => 'Edit',
			'historico.acaoDuplicar' => 'Create copy',
			'historico.acaoExcluir' => 'Delete',
			'historico.dialogoDuplicando' => 'Creating copy of report...',
			'historico.confirmarExclusaoTitulo' => 'Delete Protocol',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'Are you sure you want to permanently delete "${titulo}"?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Error loading session: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Error creating copy: ${erro}',
			'historico.botaoCarregarMais' => 'LOAD MORE',
			'historico.tituloPadraoProtocolo' => 'Protocol',
			'identidade.contaOidcTitulo' => 'CRYPTOGRAPHIC IDENTITY ACCOUNT (REQUIRED)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Sign in with your Google or Apple account to link your technical identity and load your unified Aresta Climb profile.',
			'identidade.contaOidcDescricaoGoogle' => 'Sign in with your Google account to link your technical identity and load your unified Aresta Climb profile.',
			'identidade.botaoContinuarGoogle' => 'Continue with Google',
			'identidade.botaoContinuarApple' => 'Continue with Apple',
			'identidade.botaoTrocarConta' => 'Switch',
			'identidade.botaoEscolherFoto' => 'Choose photo',
			'identidade.botaoUsarAvatarPadrao' => 'Use default avatar',
			'identidade.labelNomePublico' => 'PUBLIC DISPLAY NAME (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'E.G.: TONICO / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Other users will see this public name on signed reports, topos, and comments across the Aresta Climb ecosystem.',
			'identidade.labelAssociacao' => 'CLIMBING CLUB / ASSOCIATION (OPTIONAL)',
			'identidade.hintPesquisarClube' => 'Search federation, association, or club...',
			'identidade.hintAssociacaoOutro' => 'E.G.: AAC / UIAA',
			'identidade.opcaoNaoAssociado' => 'Not affiliated',
			'identidade.opcaoOutroClube' => 'Other',
			'identidade.segurancaHardwareTitulo' => 'HARDWARE SECURITY',
			'identidade.segurancaHardwareDescricao' => 'By continuing, an ECDSA P-256 private key will be generated in this device\'s encrypted keystore and bound to your Google or Apple sign-in (OpenPubkey). Your maintenance records will be digitally signed with verifiable authorship.',
			'identidade.permissoesTitulo' => 'DEVICE PERMISSIONS',
			'identidade.permissaoCamera' => 'CAMERA ACCESS',
			'identidade.permissaoGps' => 'LOCATION (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'GENERATE KEYS AND SIGN IN',
			'identidade.erroProcessarAvatar' => 'Could not process the selected image.',
			'identidade.erroNomeVazio' => 'Attention. Name cannot be empty.',
			'identidade.erroAutenticacaoObrigatoria' => 'Sign in with Google or Apple before continuing.',
			'identidade.erroLoginOidc' => 'Could not complete sign-in. Please try again.',
			'identidade.erroSemConexaoOidc' => 'No internet connection. Connect to the internet to link your account.',
			'identidade.erroSemContaDispositivoOidc' => 'No Google account found on this device. Add a Google account in your device settings and try again.',
			'identidade.erroSalvarGenerico' => 'Could not save your identity. Please try again.',
			'identidade.exclusaoAgendada.titulo' => 'Account scheduled for deletion',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Your Aresta ecosystem account is scheduled for permanent deletion starting on ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'While deletion is scheduled, authenticated access to Fixalog is paused. You can cancel deletion now to restore normal access or sign out — your local reports and ECDSA cryptographic keys remain intact on this device.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'CANCEL DELETION AND RETURN TO APP',
			'identidade.exclusaoAgendada.botaoSair' => 'SIGN OUT',
			'identidade.exclusaoAgendada.cancelando' => 'CANCELLING DELETION...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'This account has already been permanently deleted and can no longer be reactivated. Sign out to continue on this device.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'No internet connection. Connect to the internet to cancel account deletion.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'Your session expired or was revoked. Sign out and sign in again to cancel deletion.',
			'identidade.exclusaoAgendada.erroGenerico' => 'Could not cancel deletion right now. Please try again shortly.',
			'navegacao.abaNovo' => 'New Protocol',
			'navegacao.abaHistorico' => 'History',
			'navegacao.abaConfig' => 'Settings',
			'protocolos.mantenedorIndependente' => 'INDEPENDENT MAINTAINER',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Have a good day out, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Have a good day out.',
			'protocolos.secaoNovoRegistro' => 'NEW MAINTENANCE LOG',
			'protocolos.botaoIniciar' => 'START',
			'protocolos.tagPreventivo' => 'PREVENTIVE PROTOCOL',
			'protocolos.tagTecnico' => 'TECHNICAL PROTOCOL',
			'protocolos.tagRegistroLivre' => 'FREE-FORM LOG',
			'protocolos.tagCatalogoInsumos' => 'MATERIALS CATALOG',
			'protocolos.cardInspecaoTitulo' => 'Visual Inspection of\nFixed Hardware',
			'protocolos.cardManutencaoTitulo' => 'Fixed Hardware\nMaintenance',
			'protocolos.cardAberturaTitulo' => 'Route Opening',
			'protocolos.cardExpressoTitulo' => 'Express Log\n(Photos + Location)',
			'protocolos.cardMaterialTitulo' => 'Material\nRegistration',
			'relatorios.tituloPadrao' => 'Technical Report',
			'relatorios.assuntoEpub' => 'Fixalog Technical Report (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Sealing Fixalog Report',
			'relatorios.geracao.tituloConcluido' => 'Report Ready',
			'relatorios.geracao.tituloFalha' => 'Generation Failed',
			'relatorios.geracao.botaoVisualizar' => 'VIEW REPORT',
			'relatorios.geracao.statusIniciando' => 'Starting...',
			'relatorios.geracao.statusLendoDados' => 'Reading session data...',
			'relatorios.geracao.statusProcessandoMidias' => 'Processing media...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Compressing photos and videos (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Transcoding videos (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'Processing PDF documents (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'Building EPUB 3 report...',
			'relatorios.geracao.statusAssinandoXml' => 'Digitally signing with XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'Packaging EPUB 3 container...',
			'relatorios.geracao.statusSucesso' => 'Report generated and signed successfully!',
			'relatorios.visualizador.tooltipCompartilhar' => 'Share',
			'relatorios.visualizador.tooltipExportarEpub' => 'Export EPUB file',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Open Externally',
			'relatorios.visualizador.botaoCompartilhar' => 'SHARE',
			'relatorios.visualizador.carregando' => 'Loading report...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'Could not load the report:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'No EPUB or XHTML file path provided for viewing.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Error sharing EPUB: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Error opening external app: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Error sharing web link: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Publishing report to Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'No internet connection',
			'relatorios.visualizador.uploadTituloFalha' => 'Could not publish report',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'An internet connection is required to publish the report to the cloud and generate a shareable link. The upload will resume automatically in the background once signal returns.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'Could not complete report verification on the server.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Uploading report blocks (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Verifying integrity and media on server (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'CANCEL UPLOAD',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'CONTINUE IN BACKGROUND',
			'relatorios.laudo.voltarPaginaAnterior' => 'Back to previous page',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Summary Version)',
			'relatorios.laudo.avisoResumoImpresso' => 'This document is a printed representation. This PDF is an executive summary for quick printing. The full forensic report with high-resolution media, videos, and X.509 XML-DSig digital signature is contained in the corresponding EPUB 3 file.',
			'relatorios.laudo.rotuloSessao' => 'SESSION',
			'relatorios.laudo.rotuloUrlCanonica' => 'Canonical URL',
			'relatorios.laudo.rotuloNome' => 'Name',
			'relatorios.laudo.rotuloAssociacao' => 'Association',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'APPENDIX — REFERENCED MATERIALS CATALOG',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Download / Open Original PDF (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Page ${pagina} of ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Page ${pagina} of ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Your viewer does not support video playback.',
			'relatorios.laudo.altFrameInspecao' => 'Inspection frame',
			'relatorios.laudo.altQrCodeVideo' => 'Video QR Code',
			'relatorios.laudo.legendaQrCodeVideo' => 'Scan to watch the video of this fixed anchor online',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'Official Report QR Code',
			'relatorios.laudo.navSumarioTitulo' => 'Table of Contents',
			'relatorios.laudo.navSumarioCabecalho' => 'Navigation Contents',
			'relatorios.laudo.navRelatorioVistoria' => 'Inspection Report',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Material: ${nome}',
			'termos.tituloTela' => 'Terms of Use and Technical Audit',
			'termos.erroCarregar' => 'Could not load the local terms of use. Please try again.',
			'termos.botaoTentarNovamente' => 'Try Again',
			'termos.botaoLerPolitica' => 'Read Privacy Policy',
			'termos.checkboxDeclaro' => 'I have read and agree to the Terms of Use and Privacy Policy.',
			'termos.botaoAceitar' => 'Accept Terms and Continue',
			'termos.politicaPrivacidadeTitulo' => 'Privacy Policy - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'STEP ${numero}',
			'wizard.botaoVoltarPasso' => 'RETURN TO THIS STEP',
			'wizard.botaoConcluir' => 'FINISH',
			'wizard.botaoSeguinte' => 'NEXT',
			'wizard.botaoPular' => 'SKIP',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'FINISH LIST (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Fill in all required fields to proceed.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Fill in all required fields of the previous step to proceed.',
			'wizard.avisoCamposItemObrigatorios' => 'Fill in the required fields for this item.',
			'wizard.botaoAdicionarItem' => 'ADD ITEM',
			'wizard.botaoAdicionarOutro' => 'ADD ANOTHER',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Minimum 1 required item.', other: 'Minimum ${n} required items.', ), 
			'wizard.selecioneTipo' => 'SELECT TYPE',
			'wizard.botaoConfirmarItem' => 'CONFIRM ITEM',
			'wizard.removerItemTitulo' => 'Remove item?',
			'wizard.removerItemCorpo' => ({required Object item}) => 'Remove "${item}"?',
			'wizard.hintTexto' => 'Type here...',
			'wizard.hintTextoArea' => 'Type here... (supports **bold**, *italic*, # heading and lists)',
			'wizard.hintNumeros' => 'Numbers only',
			'wizard.gpsDesativado' => 'Location service disabled.',
			'wizard.gpsCapturado' => 'COORDINATES CAPTURED',
			'wizard.gpsCapturar' => 'CAPTURE GPS POSITION',
			'wizard.midiaAdicionar' => 'ADD MEDIA',
			'wizard.midiaSubVazio' => 'Photos, videos or PDFs',
			'wizard.midiaSubMais' => 'Add another photo, video or PDF',
			'wizard.midiaPdfAnexado' => 'ATTACHED PDF',
			'wizard.midiaVideoGravado' => 'RECORDED VIDEO',
			'wizard.midiaFotoCapturada' => 'CAPTURED PHOTO',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${nome} (1 p.)', other: '${nome} (${n} pp.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Attachment #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Remove media',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'PROCESSING MEDIA...', other: 'PROCESSING ${n} MEDIA FILES...', ), 
			'wizard.midiaProcessandoSub' => 'Saving and calculating integrity in background...',
			'wizard.midiaModalTitulo' => 'ADD MEDIA (PHOTO, VIDEO OR PDF)',
			'wizard.midiaTirarFoto' => 'Take Photo with Camera',
			'wizard.midiaGravarVideo' => 'Record Video with Camera',
			'wizard.midiaEscolherGaleria' => 'Choose from Gallery',
			'wizard.midiaEscolherGaleriaSub' => 'Photos and videos',
			'wizard.midiaSelecionarPdf' => 'Select PDF File',
			'wizard.refMatVazioCatalogo' => 'No materials registered in the catalog yet.\nTap below to register a new material.',
			'wizard.refMatVazioBloco' => 'No materials registered in Block 1.\nGo back and add materials first.',
			'wizard.botaoCadastrarNovoMaterial' => 'REGISTER NEW MATERIAL',
			'wizard.conclusaoTitulo' => 'PROTOCOL COMPLETED',
			'wizard.conclusaoSubtitulo' => 'All data has been collected offline.\nThe record is ready to be signed and exported.',
			'wizard.botaoGerarRelatorio' => 'GENERATE REPORT',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Error generating report: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Unsupported content type',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Unimplemented type: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Fixalog Report',
			'wizard.sufixoCopia' => 'Copy',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Select video clip (max. ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'The video is ${duracao} long. Select a segment of up to ${limite} seconds to include in the report:',
			'wizard.seletorVideo.botaoConfirmar' => 'Confirm clip',
			_ => null,
		};
	}
}
