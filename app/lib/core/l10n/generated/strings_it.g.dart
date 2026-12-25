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
class TranslationsIt extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsIt({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.it,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <it>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsIt _root = this; // ignore: unused_field

	@override 
	TranslationsIt $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsIt(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$it comum = _Translations$comum$it._(_root);
	@override late final _Translations$configuracoes$it configuracoes = _Translations$configuracoes$it._(_root);
	@override late final _Translations$historico$it historico = _Translations$historico$it._(_root);
	@override late final _Translations$identidade$it identidade = _Translations$identidade$it._(_root);
	@override late final _Translations$navegacao$it navegacao = _Translations$navegacao$it._(_root);
	@override late final _Translations$protocolos$it protocolos = _Translations$protocolos$it._(_root);
	@override late final _Translations$relatorios$it relatorios = _Translations$relatorios$it._(_root);
	@override late final _Translations$termos$it termos = _Translations$termos$it._(_root);
	@override late final _Translations$wizard$it wizard = _Translations$wizard$it._(_root);
}

// Path: comum
class _Translations$comum$it extends Translations$comum$pt_BR {
	_Translations$comum$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get sim => 'Sì';
	@override String get nao => 'No';
	@override String get cancelar => 'Annulla';
	@override String get cancelarCaixaAlta => 'ANNULLA';
	@override String get removerCaixaAlta => 'RIMUOVI';
	@override String get fechar => 'Chiudi';
	@override String get fecharCaixaAlta => 'CHIUDI';
	@override String get tentarNovamente => 'Riprova';
	@override String erro({required Object detalhe}) => 'Errore: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'Errore critico nella lettura del database: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$it extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Impostazioni';
	@override String get seletorIdiomaTitulo => 'Lingua dell\'Applicazione';
	@override String get seletorIdiomaSubtitulo => 'Modifica la lingua dell\'interfaccia, dei protocolli e dei nuovi rapporti';
	@override String get secaoIdentidadeTitulo => 'Account e Identità Crittografica';
	@override String get rotuloContaOidc => 'Account OIDC';
	@override String get contaOidcNaoVinculada => 'Non collegato (modalità locale)';
	@override String get rotuloFingerprintChave => 'Chiave ECDSA P-256';
	@override String get botaoGerenciarIdentidade => 'COLLEGA / MODIFICA ACCOUNT OIDC';
	@override String get secaoGovernancaTitulo => 'GOVERNANCE E TERMINI LEGALI';
	@override String termosVersaoAceita({required Object versao}) => 'Versione accettata: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'Consenso il: ${dataHora}';
	@override String get termosPendente => 'Accettazione in sospeso';
	@override String get botaoConsultarTermos => 'CONSULTA TERMINI E PRIVACY';
	@override String get secaoComunidadeTitulo => 'SUPPORTO, FEEDBACK E COMUNITÀ';
	@override String get botaoFeedback => 'SEGNALA PROBLEMA O SUGGERIMENTO';
	@override String get botaoWhatsapp => 'COMUNITÀ ARESTA SU WHATSAPP';
	@override String get botaoPortalWeb => 'PORTALE UFFICIALE ARESTA CLIMB';
	@override late final _Translations$configuracoes$feedback$it feedback = _Translations$configuracoes$feedback$it._(_root);
}

// Path: historico
class _Translations$historico$it extends Translations$historico$pt_BR {
	_Translations$historico$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Cronologia';
	@override String get subtitulo => 'Registri di manutenzione compilati';
	@override String get tooltipSincronizar => 'Sincronizza con il cloud';
	@override String get metricaLogsTotais => 'LOG TOTALI';
	@override String get metricaUltimoLog => 'ULTIMO LOG';
	@override String get abaManutencoes => 'MANUTENZIONI';
	@override String get abaMateriais => 'MATERIALI';
	@override String get vazioRelatorios => 'Nessun rapporto compilato.';
	@override String get vazioMateriais => 'Nessun materiale registrato.';
	@override String get statusEmProgresso => 'IN CORSO';
	@override String get statusGerado => 'GENERATO';
	@override String get acaoContinuar => 'Continua compilazione';
	@override String get acaoAbrirRelatorio => 'Apri Rapporto';
	@override String get acaoEditar => 'Modifica';
	@override String get acaoDuplicar => 'Crea copia';
	@override String get acaoExcluir => 'Elimina';
	@override String get dialogoDuplicando => 'Creazione copia del rapporto...';
	@override String get confirmarExclusaoTitulo => 'Elimina Protocollo';
	@override String confirmarExclusaoCorpo({required Object titulo}) => 'Sei sicuro di voler eliminare definitivamente "${titulo}"?';
	@override String erroCarregarSessao({required Object erro}) => 'Errore nel caricamento della sessione: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'Errore nella creazione della copia: ${erro}';
	@override String get botaoCarregarMais => 'CARICA ALTRI';
	@override String get tituloPadraoProtocolo => 'Protocollo';
}

// Path: identidade
class _Translations$identidade$it extends Translations$identidade$pt_BR {
	_Translations$identidade$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'ACCOUNT DI IDENTITÀ CRITTOGRAFICA (OBBLIGATORIO)';
	@override String get contaOidcDescricaoGoogleApple => 'Accedi con il tuo account Google o Apple per collegare la tua identità peritale e caricare il tuo profilo unificato Aresta Climb.';
	@override String get contaOidcDescricaoGoogle => 'Accedi con il tuo account Google per collegare la tua identità peritale e caricare il tuo profilo unificato Aresta Climb.';
	@override String get botaoContinuarGoogle => 'Continua con Google';
	@override String get botaoContinuarApple => 'Continua con Apple';
	@override String get botaoTrocarConta => 'Cambia';
	@override String get botaoEscolherFoto => 'Scegli foto';
	@override String get botaoUsarAvatarPadrao => 'Usa avatar predefinito';
	@override String get labelNomePublico => 'NOME PUBBLICO VISUALIZZATO (ARESTA CLIMB & FIXALOG)';
	@override String get hintNomePublico => 'ES: MANOLO / ALEX HONNOLD';
	@override String get avisoNomePublico => 'Gli altri utenti vedranno questo nome pubblico nei rapporti firmati, nei topo e nei commenti dell\'ecosistema Aresta Climb.';
	@override String get labelAssociacao => 'CLUB / ASSOCIAZIONE DI ARRAMPICATA (OPZIONALE)';
	@override String get hintPesquisarClube => 'Cerca federazione, associazione o club...';
	@override String get hintAssociacaoOutro => 'ES: CAI / FASI';
	@override String get opcaoNaoAssociado => 'Non sono iscritto';
	@override String get opcaoOutroClube => 'Altro';
	@override String get segurancaHardwareTitulo => 'SICUREZZA HARDWARE';
	@override String get segurancaHardwareDescricao => 'Procedendo, verrà generata una chiave privata ECDSA P-256 nel caveau crittografato di questo dispositivo e collegata al tuo accesso Google o Apple (OpenPubkey). I tuoi interventi di manutenzione saranno firmati digitalmente con paternità verificabile.';
	@override String get permissoesTitulo => 'AUTORIZZAZIONI DEL DISPOSITIVO';
	@override String get permissaoCamera => 'ACCESSO ALLA FOTOCAMERA';
	@override String get permissaoGps => 'POSIZIONE (GPS)';
	@override String get botaoGerarChavesEntrar => 'GENERA CHIAVI E ACCEDI';
	@override String get erroProcessarAvatar => 'Impossibile elaborare l\'immagine selezionata.';
	@override String get erroNomeVazio => 'Attenzione. Il nome non può essere vuoto.';
	@override String get erroAutenticacaoObrigatoria => 'Autenticati con Google o Apple prima di continuare.';
	@override String get erroLoginOidc => 'Impossibile completare l\'autenticazione. Riprova.';
	@override String get erroSemConexaoOidc => 'Nessuna connessione a Internet. Connettiti per collegare il tuo account.';
	@override String get erroSemContaDispositivoOidc => 'Nessun account Google trovato su questo dispositivo. Aggiungi un account Google nelle impostazioni del dispositivo e riprova.';
	@override String get erroSalvarGenerico => 'Impossibile salvare l\'identità. Riprova.';
	@override late final _Translations$identidade$exclusaoAgendada$it exclusaoAgendada = _Translations$identidade$exclusaoAgendada$it._(_root);
}

// Path: navegacao
class _Translations$navegacao$it extends Translations$navegacao$pt_BR {
	_Translations$navegacao$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'Nuovo Protocollo';
	@override String get abaHistorico => 'Cronologia';
	@override String get abaConfig => 'Impostazioni';
}

// Path: protocolos
class _Translations$protocolos$it extends Translations$protocolos$pt_BR {
	_Translations$protocolos$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'MANUTENTORE INDIPENDENTE';
	@override String saudacaoComNome({required Object nome}) => 'Buona giornata, ${nome}.';
	@override String get saudacaoSemNome => 'Buona giornata.';
	@override String get secaoNovoRegistro => 'NUOVO REGISTRO DI MANUTENZIONE';
	@override String get botaoIniciar => 'AVVIA';
	@override String get tagPreventivo => 'PROTOCOLLO PREVENTIVO';
	@override String get tagTecnico => 'PROTOCOLLO TECNICO';
	@override String get tagRegistroLivre => 'REGISTRO LIBERO';
	@override String get tagCatalogoInsumos => 'CATALOGO MATERIALI';
	@override String get cardInspecaoTitulo => 'Ispezione Visiva di\nProtezioni Fisse';
	@override String get cardManutencaoTitulo => 'Manutenzione di\nProtezioni Fisse';
	@override String get cardAberturaTitulo => 'Apertura di Via';
	@override String get cardExpressoTitulo => 'Registro Rapido\n(Foto + Posizione)';
	@override String get cardMaterialTitulo => 'Registrazione\nMateriali';
}

// Path: relatorios
class _Translations$relatorios$it extends Translations$relatorios$pt_BR {
	_Translations$relatorios$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'Rapporto Tecnico';
	@override String get assuntoEpub => 'Rapporto Tecnico Fixalog (EPUB 3)';
	@override late final _Translations$relatorios$geracao$it geracao = _Translations$relatorios$geracao$it._(_root);
	@override late final _Translations$relatorios$visualizador$it visualizador = _Translations$relatorios$visualizador$it._(_root);
	@override late final _Translations$relatorios$laudo$it laudo = _Translations$relatorios$laudo$it._(_root);
}

// Path: termos
class _Translations$termos$it extends Translations$termos$pt_BR {
	_Translations$termos$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'Termini di Utilizzo e Audit Tecnico';
	@override String get erroCarregar => 'Impossibile caricare i termini di utilizzo locali. Riprova.';
	@override String get botaoTentarNovamente => 'Riprova';
	@override String get botaoLerPolitica => 'Leggi l\'Informativa sulla Privacy';
	@override String get checkboxDeclaro => 'Ho letto e accetto i Termini di Utilizzo e l\'Informativa sulla Privacy.';
	@override String get botaoAceitar => 'Accetta i Termini e Continua';
	@override String get politicaPrivacidadeTitulo => 'Informativa sulla Privacy - Fixalog';
}

// Path: wizard
class _Translations$wizard$it extends Translations$wizard$pt_BR {
	_Translations$wizard$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'PASSAGGIO ${numero}';
	@override String get botaoVoltarPasso => 'TORNA A QUESTO PASSAGGIO';
	@override String get botaoConcluir => 'COMPLETA';
	@override String get botaoSeguinte => 'AVANTI';
	@override String get botaoPular => 'SALTA';
	@override String botaoConcluirLista({required Object quantidade}) => 'COMPLETA ELENCO (${quantidade})';
	@override String get avisoCamposObrigatorios => 'Compila tutti i campi obbligatori per proseguire.';
	@override String get avisoPassoAnteriorObrigatorio => 'Compila tutti i campi obbligatori del passaggio precedente per proseguire.';
	@override String get avisoCamposItemObrigatorios => 'Compila i campi obbligatori dell\'elemento.';
	@override String get botaoAdicionarItem => 'AGGIUNGI ELEMENTO';
	@override String get botaoAdicionarOutro => 'AGGIUNGI UN ALTRO';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'Minimo 1 elemento obbligatorio.',
		other: 'Minimo ${n} elementi obbligatori.',
	);
	@override String get selecioneTipo => 'SELEZIONA IL TIPO';
	@override String get botaoConfirmarItem => 'CONFERMA ELEMENTO';
	@override String get removerItemTitulo => 'Rimuovere elemento?';
	@override String removerItemCorpo({required Object item}) => 'Rimuovere "${item}"?';
	@override String get hintTexto => 'Scrivi qui...';
	@override String get hintTextoArea => 'Scrivi qui... (supporta **grassetto**, *corsivo*, # titolo ed elenchi)';
	@override String get hintNumeros => 'Solo numeri';
	@override String get gpsDesativado => 'Servizio di localizzazione disattivato.';
	@override String get gpsCapturado => 'COORDINATE ACQUISITE';
	@override String get gpsCapturar => 'ACQUISISCI POSIZIONE GPS';
	@override String get midiaAdicionar => 'AGGIUNGI MEDIA';
	@override String get midiaSubVazio => 'Foto, video o PDF';
	@override String get midiaSubMais => 'Aggiungi un\'altra foto, video o PDF';
	@override String get midiaPdfAnexado => 'PDF ALLEGATO';
	@override String get midiaVideoGravado => 'VIDEO REGISTRATO';
	@override String get midiaFotoCapturada => 'FOTO ACQUISITA';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: '${nome} (1 pag.)',
		other: '${nome} (${n} pagg.)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Allegato #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'Rimuovi media';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n,
		one: 'ELABORAZIONE FILE MULTIMEDIALE...',
		other: 'ELABORAZIONE DI ${n} FILE MULTIMEDIALI...',
	);
	@override String get midiaProcessandoSub => 'Salvataggio e calcolo dell\'integrità in background...';
	@override String get midiaModalTitulo => 'AGGIUNGI MEDIA (FOTO, VIDEO O PDF)';
	@override String get midiaTirarFoto => 'Scatta Foto con la Fotocamera';
	@override String get midiaGravarVideo => 'Registra Video con la Fotocamera';
	@override String get midiaEscolherGaleria => 'Scegli dalla Galleria';
	@override String get midiaEscolherGaleriaSub => 'Foto e video';
	@override String get midiaSelecionarPdf => 'Seleziona File PDF';
	@override String get refMatVazioCatalogo => 'Nessun materiale ancora registrato nel catalogo.\nTocca in basso per registrare un nuovo materiale.';
	@override String get refMatVazioBloco => 'Nessun materiale registrato nel Blocco 1.\nTorna indietro e aggiungi prima i materiali.';
	@override String get botaoCadastrarNovoMaterial => 'REGISTRA NUOVO MATERIALE';
	@override String get conclusaoTitulo => 'PROTOCOLLO COMPLETATO';
	@override String get conclusaoSubtitulo => 'Tutti i dati sono stati raccolti offline.\nIl registro è pronto per essere firmato ed esportato.';
	@override String get botaoGerarRelatorio => 'GENERA RAPPORTO';
	@override String erroGerarRelatorio({required Object erro}) => 'Errore nella generazione del rapporto: ${erro}';
	@override String get tipoConteudoNaoSuportado => 'Tipo di contenuto non supportato';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'Tipo non implementato: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Rapporto Fixalog';
	@override String get sufixoCopia => 'Copia';
	@override late final _Translations$wizard$seletorVideo$it seletorVideo = _Translations$wizard$seletorVideo$it._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$it extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'Di cosa tratta la tua segnalazione?';
	@override String get categoriaProtocolo => 'Protocollo';
	@override String get categoriaAplicativo => 'Applicazione';
	@override String get hintDescricao => 'Descrivi il problema, il dubbio o il suggerimento...';
	@override String get avisoOffline => 'Salvato offline e inviato automaticamente quando ci sarà segnale.';
	@override String get botaoEnviar => 'INVIA SEGNALAZIONE';
	@override String get sucessoEnvio => 'Segnalazione registrata! Verrà inviata non appena ci sarà connessione.';
	@override String get navegar => 'Naviga';
	@override String get desenhar => 'Disegna';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$it extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Account programmato per l\'eliminazione';
	@override String subtitulo({required Object dataHora}) => 'Il tuo account dell\'ecosistema Aresta è programmato per l\'eliminazione definitiva a partire da ${dataHora}.';
	@override String get resumoImpacto => 'Finché la programmazione è attiva, l\'utilizzo autenticato su Fixalog è sospeso. Puoi annullare l\'eliminazione ora per ripristinare l\'accesso normale oppure uscire dall\'account: i tuoi rapporti locali e le chiavi crittografiche ECDSA restano intatti su questo dispositivo.';
	@override String get botaoCancelar => 'ANNULLA ELIMINAZIONE E TORNA ALL\'APP';
	@override String get botaoSair => 'ESCI DALL\'ACCOUNT';
	@override String get cancelando => 'ANNULLAMENTO ELIMINAZIONE...';
	@override String get contaJaExcluida => 'Questo account è già stato eliminato definitivamente e non può più essere riattivato. Esci dall\'account per continuare su questo dispositivo.';
	@override String get erroSemConexao => 'Nessuna connessione a Internet. Connettiti per annullare l\'eliminazione dell\'account.';
	@override String get erroSessaoExpirada => 'La tua sessione è scaduta o è stata revocata. Esci e accedi di nuovo per tentare di annullare l\'eliminazione.';
	@override String get erroGenerico => 'Impossibile annullare l\'eliminazione al momento. Riprova tra qualche istante.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$it extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Sigillatura Rapporto Fixalog';
	@override String get tituloConcluido => 'Rapporto Pronto';
	@override String get tituloFalha => 'Generazione Non Riuscita';
	@override String get botaoVisualizar => 'VISUALIZZA RAPPORTO';
	@override String get statusIniciando => 'Avvio...';
	@override String get statusLendoDados => 'Lettura dei dati della sessione...';
	@override String get statusProcessandoMidias => 'Elaborazione dei file multimediali...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'Compressione di foto e video (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Transcodifica dei video (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'Elaborazione dei documenti PDF (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'Creazione del rapporto EPUB 3...';
	@override String get statusAssinandoXml => 'Firma digitale con XML-DSig...';
	@override String get statusEmpacotandoEpub => 'Creazione del contenitore EPUB 3...';
	@override String get statusSucesso => 'Rapporto generato e firmato con successo!';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$it extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'Condividi';
	@override String get tooltipExportarEpub => 'Esporta file EPUB';
	@override String get tooltipAbrirExterno => 'Apri Esternamente';
	@override String get botaoCompartilhar => 'CONDIVIDI';
	@override String get carregando => 'Caricamento del rapporto...';
	@override String erroCarregar({required Object erro}) => 'Impossibile caricare il rapporto:\n${erro}';
	@override String get erroSemCaminho => 'Nessun percorso di file EPUB o XHTML fornito per la visualizzazione.';
	@override String erroCompartilharEpub({required Object erro}) => 'Errore nella condivisione dell\'EPUB: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'Errore nell\'apertura con app esterna: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Errore nella condivisione del link web: ${erro}';
	@override String get uploadTituloPublicando => 'Pubblicazione rapporto su Fixalog';
	@override String get uploadTituloSemInternet => 'Nessuna connessione a Internet';
	@override String get uploadTituloFalha => 'Impossibile pubblicare il rapporto';
	@override String get uploadDescricaoSemInternet => 'È necessaria una connessione a Internet per pubblicare il rapporto nel cloud e generare il link di condivisione. L\'invio riprenderà automaticamente in background non appena ci sarà segnale.';
	@override String get uploadErroVerificacaoPadrao => 'Impossibile completare la verifica del rapporto sul server.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Invio dei blocchi del rapporto (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Verifica dell\'integrità e dei media sul server (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'ANNULLA INVIO';
	@override String get uploadBotaoContinuarSegundoPlano => 'CONTINUA IN BACKGROUND';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$it extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'Torna alla pagina precedente';
	@override String get versaoResumidaSufixo => ' (Versione Sintetica)';
	@override String get avisoResumoImpresso => 'Questo documento è una rappresentazione stampata. Questo PDF è una sintesi esecutiva per la stampa rapida. Il rapporto peritale completo con media ad alta risoluzione, video e firma digitale XML-DSig X.509 è contenuto nel corrispondente file EPUB 3.';
	@override String get rotuloSessao => 'SESSIONE';
	@override String get rotuloUrlCanonica => 'URL Canonico';
	@override String get rotuloNome => 'Nome';
	@override String get rotuloAssociacao => 'Associazione';
	@override String get secaoAnexoCatalogoTitulo => 'ALLEGATO — CATALOGO DEI MATERIALI CITATI';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'Scarica / Apri PDF Originale (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Pagina ${pagina} di ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'Pagina ${pagina} di ${nome}';
	@override String get videoNaoSuportado => 'Il tuo visualizzatore non supporta la riproduzione video.';
	@override String get altFrameInspecao => 'Fotogramma dell\'ispezione';
	@override String get altQrCodeVideo => 'QR Code del Video';
	@override String get legendaQrCodeVideo => 'Scansiona per guardare online il video di questa protezione';
	@override String get altQrCodeRelatorioOficial => 'QR Code del Rapporto Ufficiale';
	@override String get navSumarioTitulo => 'Indice';
	@override String get navSumarioCabecalho => 'Indice di Navigazione';
	@override String get navRelatorioVistoria => 'Rapporto di Ispezione';
	@override String navItemMaterial({required Object nome}) => 'Materiale: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$it extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$it._(TranslationsIt root) : this._root = root, super.internal(root);

	final TranslationsIt _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'Seleziona estratto video (max ${limite}s)';
	@override String descricao({required Object duracao, required Object limite}) => 'Il video dura ${duracao}. Seleziona un intervallo fino a ${limite} secondi da includere nel rapporto:';
	@override String get botaoConfirmar => 'Conferma estratto';
}

/// The flat map containing all translations for locale <it>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsIt {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Sì',
			'comum.nao' => 'No',
			'comum.cancelar' => 'Annulla',
			'comum.cancelarCaixaAlta' => 'ANNULLA',
			'comum.removerCaixaAlta' => 'RIMUOVI',
			'comum.fechar' => 'Chiudi',
			'comum.fecharCaixaAlta' => 'CHIUDI',
			'comum.tentarNovamente' => 'Riprova',
			'comum.erro' => ({required Object detalhe}) => 'Errore: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Errore critico nella lettura del database: ${erro}',
			'configuracoes.titulo' => 'Impostazioni',
			'configuracoes.seletorIdiomaTitulo' => 'Lingua dell\'Applicazione',
			'configuracoes.seletorIdiomaSubtitulo' => 'Modifica la lingua dell\'interfaccia, dei protocolli e dei nuovi rapporti',
			'configuracoes.secaoIdentidadeTitulo' => 'Account e Identità Crittografica',
			'configuracoes.rotuloContaOidc' => 'Account OIDC',
			'configuracoes.contaOidcNaoVinculada' => 'Non collegato (modalità locale)',
			'configuracoes.rotuloFingerprintChave' => 'Chiave ECDSA P-256',
			'configuracoes.botaoGerenciarIdentidade' => 'COLLEGA / MODIFICA ACCOUNT OIDC',
			'configuracoes.secaoGovernancaTitulo' => 'GOVERNANCE E TERMINI LEGALI',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Versione accettata: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Consenso il: ${dataHora}',
			'configuracoes.termosPendente' => 'Accettazione in sospeso',
			'configuracoes.botaoConsultarTermos' => 'CONSULTA TERMINI E PRIVACY',
			'configuracoes.secaoComunidadeTitulo' => 'SUPPORTO, FEEDBACK E COMUNITÀ',
			'configuracoes.botaoFeedback' => 'SEGNALA PROBLEMA O SUGGERIMENTO',
			'configuracoes.botaoWhatsapp' => 'COMUNITÀ ARESTA SU WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'PORTALE UFFICIALE ARESTA CLIMB',
			'configuracoes.feedback.tituloSheet' => 'Di cosa tratta la tua segnalazione?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protocollo',
			'configuracoes.feedback.categoriaAplicativo' => 'Applicazione',
			'configuracoes.feedback.hintDescricao' => 'Descrivi il problema, il dubbio o il suggerimento...',
			'configuracoes.feedback.avisoOffline' => 'Salvato offline e inviato automaticamente quando ci sarà segnale.',
			'configuracoes.feedback.botaoEnviar' => 'INVIA SEGNALAZIONE',
			'configuracoes.feedback.sucessoEnvio' => 'Segnalazione registrata! Verrà inviata non appena ci sarà connessione.',
			'configuracoes.feedback.navegar' => 'Naviga',
			'configuracoes.feedback.desenhar' => 'Disegna',
			'historico.titulo' => 'Cronologia',
			'historico.subtitulo' => 'Registri di manutenzione compilati',
			'historico.tooltipSincronizar' => 'Sincronizza con il cloud',
			'historico.metricaLogsTotais' => 'LOG TOTALI',
			'historico.metricaUltimoLog' => 'ULTIMO LOG',
			'historico.abaManutencoes' => 'MANUTENZIONI',
			'historico.abaMateriais' => 'MATERIALI',
			'historico.vazioRelatorios' => 'Nessun rapporto compilato.',
			'historico.vazioMateriais' => 'Nessun materiale registrato.',
			'historico.statusEmProgresso' => 'IN CORSO',
			'historico.statusGerado' => 'GENERATO',
			'historico.acaoContinuar' => 'Continua compilazione',
			'historico.acaoAbrirRelatorio' => 'Apri Rapporto',
			'historico.acaoEditar' => 'Modifica',
			'historico.acaoDuplicar' => 'Crea copia',
			'historico.acaoExcluir' => 'Elimina',
			'historico.dialogoDuplicando' => 'Creazione copia del rapporto...',
			'historico.confirmarExclusaoTitulo' => 'Elimina Protocollo',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'Sei sicuro di voler eliminare definitivamente "${titulo}"?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Errore nel caricamento della sessione: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Errore nella creazione della copia: ${erro}',
			'historico.botaoCarregarMais' => 'CARICA ALTRI',
			'historico.tituloPadraoProtocolo' => 'Protocollo',
			'identidade.contaOidcTitulo' => 'ACCOUNT DI IDENTITÀ CRITTOGRAFICA (OBBLIGATORIO)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Accedi con il tuo account Google o Apple per collegare la tua identità peritale e caricare il tuo profilo unificato Aresta Climb.',
			'identidade.contaOidcDescricaoGoogle' => 'Accedi con il tuo account Google per collegare la tua identità peritale e caricare il tuo profilo unificato Aresta Climb.',
			'identidade.botaoContinuarGoogle' => 'Continua con Google',
			'identidade.botaoContinuarApple' => 'Continua con Apple',
			'identidade.botaoTrocarConta' => 'Cambia',
			'identidade.botaoEscolherFoto' => 'Scegli foto',
			'identidade.botaoUsarAvatarPadrao' => 'Usa avatar predefinito',
			'identidade.labelNomePublico' => 'NOME PUBBLICO VISUALIZZATO (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'ES: MANOLO / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Gli altri utenti vedranno questo nome pubblico nei rapporti firmati, nei topo e nei commenti dell\'ecosistema Aresta Climb.',
			'identidade.labelAssociacao' => 'CLUB / ASSOCIAZIONE DI ARRAMPICATA (OPZIONALE)',
			'identidade.hintPesquisarClube' => 'Cerca federazione, associazione o club...',
			'identidade.hintAssociacaoOutro' => 'ES: CAI / FASI',
			'identidade.opcaoNaoAssociado' => 'Non sono iscritto',
			'identidade.opcaoOutroClube' => 'Altro',
			'identidade.segurancaHardwareTitulo' => 'SICUREZZA HARDWARE',
			'identidade.segurancaHardwareDescricao' => 'Procedendo, verrà generata una chiave privata ECDSA P-256 nel caveau crittografato di questo dispositivo e collegata al tuo accesso Google o Apple (OpenPubkey). I tuoi interventi di manutenzione saranno firmati digitalmente con paternità verificabile.',
			'identidade.permissoesTitulo' => 'AUTORIZZAZIONI DEL DISPOSITIVO',
			'identidade.permissaoCamera' => 'ACCESSO ALLA FOTOCAMERA',
			'identidade.permissaoGps' => 'POSIZIONE (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'GENERA CHIAVI E ACCEDI',
			'identidade.erroProcessarAvatar' => 'Impossibile elaborare l\'immagine selezionata.',
			'identidade.erroNomeVazio' => 'Attenzione. Il nome non può essere vuoto.',
			'identidade.erroAutenticacaoObrigatoria' => 'Autenticati con Google o Apple prima di continuare.',
			'identidade.erroLoginOidc' => 'Impossibile completare l\'autenticazione. Riprova.',
			'identidade.erroSemConexaoOidc' => 'Nessuna connessione a Internet. Connettiti per collegare il tuo account.',
			'identidade.erroSemContaDispositivoOidc' => 'Nessun account Google trovato su questo dispositivo. Aggiungi un account Google nelle impostazioni del dispositivo e riprova.',
			'identidade.erroSalvarGenerico' => 'Impossibile salvare l\'identità. Riprova.',
			'identidade.exclusaoAgendada.titulo' => 'Account programmato per l\'eliminazione',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Il tuo account dell\'ecosistema Aresta è programmato per l\'eliminazione definitiva a partire da ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'Finché la programmazione è attiva, l\'utilizzo autenticato su Fixalog è sospeso. Puoi annullare l\'eliminazione ora per ripristinare l\'accesso normale oppure uscire dall\'account: i tuoi rapporti locali e le chiavi crittografiche ECDSA restano intatti su questo dispositivo.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'ANNULLA ELIMINAZIONE E TORNA ALL\'APP',
			'identidade.exclusaoAgendada.botaoSair' => 'ESCI DALL\'ACCOUNT',
			'identidade.exclusaoAgendada.cancelando' => 'ANNULLAMENTO ELIMINAZIONE...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'Questo account è già stato eliminato definitivamente e non può più essere riattivato. Esci dall\'account per continuare su questo dispositivo.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'Nessuna connessione a Internet. Connettiti per annullare l\'eliminazione dell\'account.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'La tua sessione è scaduta o è stata revocata. Esci e accedi di nuovo per tentare di annullare l\'eliminazione.',
			'identidade.exclusaoAgendada.erroGenerico' => 'Impossibile annullare l\'eliminazione al momento. Riprova tra qualche istante.',
			'navegacao.abaNovo' => 'Nuovo Protocollo',
			'navegacao.abaHistorico' => 'Cronologia',
			'navegacao.abaConfig' => 'Impostazioni',
			'protocolos.mantenedorIndependente' => 'MANUTENTORE INDIPENDENTE',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Buona giornata, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Buona giornata.',
			'protocolos.secaoNovoRegistro' => 'NUOVO REGISTRO DI MANUTENZIONE',
			'protocolos.botaoIniciar' => 'AVVIA',
			'protocolos.tagPreventivo' => 'PROTOCOLLO PREVENTIVO',
			'protocolos.tagTecnico' => 'PROTOCOLLO TECNICO',
			'protocolos.tagRegistroLivre' => 'REGISTRO LIBERO',
			'protocolos.tagCatalogoInsumos' => 'CATALOGO MATERIALI',
			'protocolos.cardInspecaoTitulo' => 'Ispezione Visiva di\nProtezioni Fisse',
			'protocolos.cardManutencaoTitulo' => 'Manutenzione di\nProtezioni Fisse',
			'protocolos.cardAberturaTitulo' => 'Apertura di Via',
			'protocolos.cardExpressoTitulo' => 'Registro Rapido\n(Foto + Posizione)',
			'protocolos.cardMaterialTitulo' => 'Registrazione\nMateriali',
			'relatorios.tituloPadrao' => 'Rapporto Tecnico',
			'relatorios.assuntoEpub' => 'Rapporto Tecnico Fixalog (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Sigillatura Rapporto Fixalog',
			'relatorios.geracao.tituloConcluido' => 'Rapporto Pronto',
			'relatorios.geracao.tituloFalha' => 'Generazione Non Riuscita',
			'relatorios.geracao.botaoVisualizar' => 'VISUALIZZA RAPPORTO',
			'relatorios.geracao.statusIniciando' => 'Avvio...',
			'relatorios.geracao.statusLendoDados' => 'Lettura dei dati della sessione...',
			'relatorios.geracao.statusProcessandoMidias' => 'Elaborazione dei file multimediali...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Compressione di foto e video (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Transcodifica dei video (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'Elaborazione dei documenti PDF (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'Creazione del rapporto EPUB 3...',
			'relatorios.geracao.statusAssinandoXml' => 'Firma digitale con XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'Creazione del contenitore EPUB 3...',
			'relatorios.geracao.statusSucesso' => 'Rapporto generato e firmato con successo!',
			'relatorios.visualizador.tooltipCompartilhar' => 'Condividi',
			'relatorios.visualizador.tooltipExportarEpub' => 'Esporta file EPUB',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Apri Esternamente',
			'relatorios.visualizador.botaoCompartilhar' => 'CONDIVIDI',
			'relatorios.visualizador.carregando' => 'Caricamento del rapporto...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'Impossibile caricare il rapporto:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'Nessun percorso di file EPUB o XHTML fornito per la visualizzazione.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Errore nella condivisione dell\'EPUB: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Errore nell\'apertura con app esterna: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Errore nella condivisione del link web: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Pubblicazione rapporto su Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'Nessuna connessione a Internet',
			'relatorios.visualizador.uploadTituloFalha' => 'Impossibile pubblicare il rapporto',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'È necessaria una connessione a Internet per pubblicare il rapporto nel cloud e generare il link di condivisione. L\'invio riprenderà automaticamente in background non appena ci sarà segnale.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'Impossibile completare la verifica del rapporto sul server.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Invio dei blocchi del rapporto (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Verifica dell\'integrità e dei media sul server (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'ANNULLA INVIO',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'CONTINUA IN BACKGROUND',
			'relatorios.laudo.voltarPaginaAnterior' => 'Torna alla pagina precedente',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Versione Sintetica)',
			'relatorios.laudo.avisoResumoImpresso' => 'Questo documento è una rappresentazione stampata. Questo PDF è una sintesi esecutiva per la stampa rapida. Il rapporto peritale completo con media ad alta risoluzione, video e firma digitale XML-DSig X.509 è contenuto nel corrispondente file EPUB 3.',
			'relatorios.laudo.rotuloSessao' => 'SESSIONE',
			'relatorios.laudo.rotuloUrlCanonica' => 'URL Canonico',
			'relatorios.laudo.rotuloNome' => 'Nome',
			'relatorios.laudo.rotuloAssociacao' => 'Associazione',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'ALLEGATO — CATALOGO DEI MATERIALI CITATI',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Scarica / Apri PDF Originale (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Pagina ${pagina} di ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Pagina ${pagina} di ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Il tuo visualizzatore non supporta la riproduzione video.',
			'relatorios.laudo.altFrameInspecao' => 'Fotogramma dell\'ispezione',
			'relatorios.laudo.altQrCodeVideo' => 'QR Code del Video',
			'relatorios.laudo.legendaQrCodeVideo' => 'Scansiona per guardare online il video di questa protezione',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'QR Code del Rapporto Ufficiale',
			'relatorios.laudo.navSumarioTitulo' => 'Indice',
			'relatorios.laudo.navSumarioCabecalho' => 'Indice di Navigazione',
			'relatorios.laudo.navRelatorioVistoria' => 'Rapporto di Ispezione',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Materiale: ${nome}',
			'termos.tituloTela' => 'Termini di Utilizzo e Audit Tecnico',
			'termos.erroCarregar' => 'Impossibile caricare i termini di utilizzo locali. Riprova.',
			'termos.botaoTentarNovamente' => 'Riprova',
			'termos.botaoLerPolitica' => 'Leggi l\'Informativa sulla Privacy',
			'termos.checkboxDeclaro' => 'Ho letto e accetto i Termini di Utilizzo e l\'Informativa sulla Privacy.',
			'termos.botaoAceitar' => 'Accetta i Termini e Continua',
			'termos.politicaPrivacidadeTitulo' => 'Informativa sulla Privacy - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'PASSAGGIO ${numero}',
			'wizard.botaoVoltarPasso' => 'TORNA A QUESTO PASSAGGIO',
			'wizard.botaoConcluir' => 'COMPLETA',
			'wizard.botaoSeguinte' => 'AVANTI',
			'wizard.botaoPular' => 'SALTA',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'COMPLETA ELENCO (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Compila tutti i campi obbligatori per proseguire.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Compila tutti i campi obbligatori del passaggio precedente per proseguire.',
			'wizard.avisoCamposItemObrigatorios' => 'Compila i campi obbligatori dell\'elemento.',
			'wizard.botaoAdicionarItem' => 'AGGIUNGI ELEMENTO',
			'wizard.botaoAdicionarOutro' => 'AGGIUNGI UN ALTRO',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'Minimo 1 elemento obbligatorio.', other: 'Minimo ${n} elementi obbligatori.', ), 
			'wizard.selecioneTipo' => 'SELEZIONA IL TIPO',
			'wizard.botaoConfirmarItem' => 'CONFERMA ELEMENTO',
			'wizard.removerItemTitulo' => 'Rimuovere elemento?',
			'wizard.removerItemCorpo' => ({required Object item}) => 'Rimuovere "${item}"?',
			'wizard.hintTexto' => 'Scrivi qui...',
			'wizard.hintTextoArea' => 'Scrivi qui... (supporta **grassetto**, *corsivo*, # titolo ed elenchi)',
			'wizard.hintNumeros' => 'Solo numeri',
			'wizard.gpsDesativado' => 'Servizio di localizzazione disattivato.',
			'wizard.gpsCapturado' => 'COORDINATE ACQUISITE',
			'wizard.gpsCapturar' => 'ACQUISISCI POSIZIONE GPS',
			'wizard.midiaAdicionar' => 'AGGIUNGI MEDIA',
			'wizard.midiaSubVazio' => 'Foto, video o PDF',
			'wizard.midiaSubMais' => 'Aggiungi un\'altra foto, video o PDF',
			'wizard.midiaPdfAnexado' => 'PDF ALLEGATO',
			'wizard.midiaVideoGravado' => 'VIDEO REGISTRATO',
			'wizard.midiaFotoCapturada' => 'FOTO ACQUISITA',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: '${nome} (1 pag.)', other: '${nome} (${n} pagg.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Allegato #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Rimuovi media',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('it'))(n, one: 'ELABORAZIONE FILE MULTIMEDIALE...', other: 'ELABORAZIONE DI ${n} FILE MULTIMEDIALI...', ), 
			'wizard.midiaProcessandoSub' => 'Salvataggio e calcolo dell\'integrità in background...',
			'wizard.midiaModalTitulo' => 'AGGIUNGI MEDIA (FOTO, VIDEO O PDF)',
			'wizard.midiaTirarFoto' => 'Scatta Foto con la Fotocamera',
			'wizard.midiaGravarVideo' => 'Registra Video con la Fotocamera',
			'wizard.midiaEscolherGaleria' => 'Scegli dalla Galleria',
			'wizard.midiaEscolherGaleriaSub' => 'Foto e video',
			'wizard.midiaSelecionarPdf' => 'Seleziona File PDF',
			'wizard.refMatVazioCatalogo' => 'Nessun materiale ancora registrato nel catalogo.\nTocca in basso per registrare un nuovo materiale.',
			'wizard.refMatVazioBloco' => 'Nessun materiale registrato nel Blocco 1.\nTorna indietro e aggiungi prima i materiali.',
			'wizard.botaoCadastrarNovoMaterial' => 'REGISTRA NUOVO MATERIALE',
			'wizard.conclusaoTitulo' => 'PROTOCOLLO COMPLETATO',
			'wizard.conclusaoSubtitulo' => 'Tutti i dati sono stati raccolti offline.\nIl registro è pronto per essere firmato ed esportato.',
			'wizard.botaoGerarRelatorio' => 'GENERA RAPPORTO',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Errore nella generazione del rapporto: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Tipo di contenuto non supportato',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Tipo non implementato: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Rapporto Fixalog',
			'wizard.sufixoCopia' => 'Copia',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Seleziona estratto video (max ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'Il video dura ${duracao}. Seleziona un intervallo fino a ${limite} secondi da includere nel rapporto:',
			'wizard.seletorVideo.botaoConfirmar' => 'Conferma estratto',
			_ => null,
		};
	}
}
