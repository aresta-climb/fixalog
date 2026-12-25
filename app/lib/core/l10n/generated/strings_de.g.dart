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
class TranslationsDe extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$de comum = _Translations$comum$de._(_root);
	@override late final _Translations$configuracoes$de configuracoes = _Translations$configuracoes$de._(_root);
	@override late final _Translations$historico$de historico = _Translations$historico$de._(_root);
	@override late final _Translations$identidade$de identidade = _Translations$identidade$de._(_root);
	@override late final _Translations$navegacao$de navegacao = _Translations$navegacao$de._(_root);
	@override late final _Translations$protocolos$de protocolos = _Translations$protocolos$de._(_root);
	@override late final _Translations$relatorios$de relatorios = _Translations$relatorios$de._(_root);
	@override late final _Translations$termos$de termos = _Translations$termos$de._(_root);
	@override late final _Translations$wizard$de wizard = _Translations$wizard$de._(_root);
}

// Path: comum
class _Translations$comum$de extends Translations$comum$pt_BR {
	_Translations$comum$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get sim => 'Ja';
	@override String get nao => 'Nein';
	@override String get cancelar => 'Abbrechen';
	@override String get cancelarCaixaAlta => 'ABBRECHEN';
	@override String get removerCaixaAlta => 'ENTFERNEN';
	@override String get fechar => 'Schließen';
	@override String get fecharCaixaAlta => 'SCHLIESSEN';
	@override String get tentarNovamente => 'Erneut versuchen';
	@override String erro({required Object detalhe}) => 'Fehler: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'Schwerwiegender Fehler beim Lesen der Datenbank: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$de extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Einstellungen';
	@override String get seletorIdiomaTitulo => 'App-Sprache';
	@override String get seletorIdiomaSubtitulo => 'Ändert die Sprache der Benutzeroberfläche, Protokolle und neuen Berichte';
	@override String get secaoIdentidadeTitulo => 'Konto und Kryptografische Identität';
	@override String get rotuloContaOidc => 'OIDC-Konto';
	@override String get contaOidcNaoVinculada => 'Nicht verknüpft (lokaler Modus)';
	@override String get rotuloFingerprintChave => 'ECDSA P-256 Schlüssel';
	@override String get botaoGerenciarIdentidade => 'OIDC-KONTO VERKNÜPFEN / BEARBEITEN';
	@override String get secaoGovernancaTitulo => 'GOVERNANCE UND RECHTLICHE BEDINGUNGEN';
	@override String termosVersaoAceita({required Object versao}) => 'Akzeptierte Version: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'Zustimmung am: ${dataHora}';
	@override String get termosPendente => 'Zustimmung ausstehend';
	@override String get botaoConsultarTermos => 'NUTZUNGSBEDINGUNGEN & DATENSCHUTZ ANSEHEN';
	@override String get secaoComunidadeTitulo => 'SUPPORT, FEEDBACK & COMMUNITY';
	@override String get botaoFeedback => 'PROBLEM ODER VORSCHLAG MELDEN';
	@override String get botaoWhatsapp => 'ARESTA-COMMUNITY AUF WHATSAPP';
	@override String get botaoPortalWeb => 'OFFIZIELLES ARESTA CLIMB PORTAL';
	@override late final _Translations$configuracoes$feedback$de feedback = _Translations$configuracoes$feedback$de._(_root);
}

// Path: historico
class _Translations$historico$de extends Translations$historico$pt_BR {
	_Translations$historico$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Verlauf';
	@override String get subtitulo => 'Ausgefüllte Wartungseinträge';
	@override String get tooltipSincronizar => 'Mit der Cloud synchronisieren';
	@override String get metricaLogsTotais => 'LOGS GESAMT';
	@override String get metricaUltimoLog => 'LETZTES LOG';
	@override String get abaManutencoes => 'WARTUNGEN';
	@override String get abaMateriais => 'MATERIALIEN';
	@override String get vazioRelatorios => 'Keine ausgefüllten Berichte.';
	@override String get vazioMateriais => 'Keine Materialien registriert.';
	@override String get statusEmProgresso => 'IN BEARBEITUNG';
	@override String get statusGerado => 'ERSTELLT';
	@override String get acaoContinuar => 'Eingabe fortsetzen';
	@override String get acaoAbrirRelatorio => 'Bericht öffnen';
	@override String get acaoEditar => 'Bearbeiten';
	@override String get acaoDuplicar => 'Kopie erstellen';
	@override String get acaoExcluir => 'Löschen';
	@override String get dialogoDuplicando => 'Kopie des Berichts wird erstellt...';
	@override String get confirmarExclusaoTitulo => 'Protokoll löschen';
	@override String confirmarExclusaoCorpo({required Object titulo}) => 'Möchten Sie "${titulo}" wirklich dauerhaft löschen?';
	@override String erroCarregarSessao({required Object erro}) => 'Fehler beim Laden der Sitzung: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'Fehler beim Erstellen der Kopie: ${erro}';
	@override String get botaoCarregarMais => 'MEHR LADEN';
	@override String get tituloPadraoProtocolo => 'Protokoll';
}

// Path: identidade
class _Translations$identidade$de extends Translations$identidade$pt_BR {
	_Translations$identidade$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'KRYPTOGRAFISCHES IDENTITÄTSKONTO (PFLICHTFELD)';
	@override String get contaOidcDescricaoGoogleApple => 'Melden Sie sich mit Ihrem Google- oder Apple-Konto an, um Ihre Sachverständigen-Identität zu verknüpfen und Ihr einheitliches Aresta Climb Profil zu laden.';
	@override String get contaOidcDescricaoGoogle => 'Melden Sie sich mit Ihrem Google-Konto an, um Ihre Sachverständigen-Identität zu verknüpfen und Ihr einheitliches Aresta Climb Profil zu laden.';
	@override String get botaoContinuarGoogle => 'Mit Google fortfahren';
	@override String get botaoContinuarApple => 'Mit Apple fortfahren';
	@override String get botaoTrocarConta => 'Wechseln';
	@override String get botaoEscolherFoto => 'Foto auswählen';
	@override String get botaoUsarAvatarPadrao => 'Standard-Avatar verwenden';
	@override String get labelNomePublico => 'ÖFFENTLICHER ANZEIGENAME (ARESTA CLIMB & FIXALOG)';
	@override String get hintNomePublico => 'Z. B. MAX / ALEX HONNOLD';
	@override String get avisoNomePublico => 'Andere Nutzer sehen diesen öffentlichen Namen auf signierten Berichten, Topos und Kommentaren im Aresta Climb Ökosystem.';
	@override String get labelAssociacao => 'KLETTERVEREIN / VERBAND (OPTIONAL)';
	@override String get hintPesquisarClube => 'Verband, Sektion oder Verein suchen...';
	@override String get hintAssociacaoOutro => 'Z. B. DAV / ÖAV';
	@override String get opcaoNaoAssociado => 'Kein Vereinsmitglied';
	@override String get opcaoOutroClube => 'Andere';
	@override String get segurancaHardwareTitulo => 'HARDWARE-SICHERHEIT';
	@override String get segurancaHardwareDescricao => 'Wenn Sie fortfahren, wird im verschlüsselten Schlüsselspeicher dieses Geräts ein privater ECDSA P-256 Schlüssel erzeugt und mit Ihrer Google- oder Apple-Anmeldung (OpenPubkey) verknüpft. Ihre Wartungen werden mit überprüfbarer Urheberschaft digital signiert.';
	@override String get permissoesTitulo => 'GERÄTEBERECHTIGUNGEN';
	@override String get permissaoCamera => 'KAMERAZUGRIFF';
	@override String get permissaoGps => 'STANDORT (GPS)';
	@override String get botaoGerarChavesEntrar => 'SCHLÜSSEL GENERIEREN UND STARTEN';
	@override String get erroProcessarAvatar => 'Das ausgewählte Bild konnte nicht verarbeitet werden.';
	@override String get erroNomeVazio => 'Achtung: Der Name darf nicht leer sein.';
	@override String get erroAutenticacaoObrigatoria => 'Bitte melden Sie sich mit Google oder Apple an, bevor Sie fortfahren.';
	@override String get erroLoginOidc => 'Anmeldung konnte nicht abgeschlossen werden. Bitte erneut versuchen.';
	@override String get erroSemConexaoOidc => 'Keine Internetverbindung. Verbinden Sie sich, um Ihr Konto zu verknüpfen.';
	@override String get erroSemContaDispositivoOidc => 'Kein Google-Konto auf diesem Gerät gefunden. Fügen Sie in den Geräteeinstellungen ein Google-Konto hinzu und versuchen Sie es erneut.';
	@override String get erroSalvarGenerico => 'Identität konnte nicht gespeichert werden. Bitte erneut versuchen.';
	@override late final _Translations$identidade$exclusaoAgendada$de exclusaoAgendada = _Translations$identidade$exclusaoAgendada$de._(_root);
}

// Path: navegacao
class _Translations$navegacao$de extends Translations$navegacao$pt_BR {
	_Translations$navegacao$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'Neues Protokoll';
	@override String get abaHistorico => 'Verlauf';
	@override String get abaConfig => 'Einstellungen';
}

// Path: protocolos
class _Translations$protocolos$de extends Translations$protocolos$pt_BR {
	_Translations$protocolos$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'UNABHÄNGIGER ROUTENWART';
	@override String saudacaoComNome({required Object nome}) => 'Gute Tour, ${nome}.';
	@override String get saudacaoSemNome => 'Gute Tour.';
	@override String get secaoNovoRegistro => 'NEUER WARTUNGSEINTRAG';
	@override String get botaoIniciar => 'STARTEN';
	@override String get tagPreventivo => 'PRÄVENTIVPROTOKOLL';
	@override String get tagTecnico => 'TECHNISCHES PROTOKOLL';
	@override String get tagRegistroLivre => 'FREIER EINTRAG';
	@override String get tagCatalogoInsumos => 'MATERIALKATALOG';
	@override String get cardInspecaoTitulo => 'Sichtprüfung von\nFixpunkten';
	@override String get cardManutencaoTitulo => 'Wartung von\nFixpunkten';
	@override String get cardAberturaTitulo => 'Neutour / Erstbegehung';
	@override String get cardExpressoTitulo => 'Express-Protokoll\n(Fotos + Ort)';
	@override String get cardMaterialTitulo => 'Registrierung von\nMaterialien';
}

// Path: relatorios
class _Translations$relatorios$de extends Translations$relatorios$pt_BR {
	_Translations$relatorios$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'Technischer Bericht';
	@override String get assuntoEpub => 'Technischer Bericht Fixalog (EPUB 3)';
	@override late final _Translations$relatorios$geracao$de geracao = _Translations$relatorios$geracao$de._(_root);
	@override late final _Translations$relatorios$visualizador$de visualizador = _Translations$relatorios$visualizador$de._(_root);
	@override late final _Translations$relatorios$laudo$de laudo = _Translations$relatorios$laudo$de._(_root);
}

// Path: termos
class _Translations$termos$de extends Translations$termos$pt_BR {
	_Translations$termos$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'Nutzungsbedingungen und Technische Prüfung';
	@override String get erroCarregar => 'Die lokalen Nutzungsbedingungen konnten nicht geladen werden. Bitte versuchen Sie es erneut.';
	@override String get botaoTentarNovamente => 'Erneut Versuchen';
	@override String get botaoLerPolitica => 'Datenschutzerklärung Lesen';
	@override String get checkboxDeclaro => 'Ich habe die Nutzungsbedingungen und die Datenschutzerklärung gelesen und stimme ihnen zu.';
	@override String get botaoAceitar => 'Bedingungen Akzeptieren und Fortfahren';
	@override String get politicaPrivacidadeTitulo => 'Datenschutzerklärung - Fixalog';
}

// Path: wizard
class _Translations$wizard$de extends Translations$wizard$pt_BR {
	_Translations$wizard$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'SCHRITT ${numero}';
	@override String get botaoVoltarPasso => 'ZU DIESEM SCHRITT ZURÜCKKEHREN';
	@override String get botaoConcluir => 'ABSCHLIESSEN';
	@override String get botaoSeguinte => 'WEITER';
	@override String get botaoPular => 'ÜBERSPRINGEN';
	@override String botaoConcluirLista({required Object quantidade}) => 'LISTE ABSCHLIESSEN (${quantidade})';
	@override String get avisoCamposObrigatorios => 'Bitte füllen Sie alle Pflichtfelder aus, um fortzufahren.';
	@override String get avisoPassoAnteriorObrigatorio => 'Bitte füllen Sie alle Pflichtfelder des vorherigen Schritts aus, um fortzufahren.';
	@override String get avisoCamposItemObrigatorios => 'Bitte füllen Sie die Pflichtfelder des Elements aus.';
	@override String get botaoAdicionarItem => 'ELEMENT HINZUFÜGEN';
	@override String get botaoAdicionarOutro => 'WEITERES HINZUFÜGEN';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'Mindestens 1 Pflichtelement.',
		other: 'Mindestens ${n} Pflichtelemente.',
	);
	@override String get selecioneTipo => 'TYP AUSWÄHLEN';
	@override String get botaoConfirmarItem => 'ELEMENT BESTÄTIGEN';
	@override String get removerItemTitulo => 'Element entfernen?';
	@override String removerItemCorpo({required Object item}) => '"${item}" entfernen?';
	@override String get hintTexto => 'Hier eingeben...';
	@override String get hintTextoArea => 'Hier eingeben... (unterstützt **fett**, *kursiv*, # Überschrift und Listen)';
	@override String get hintNumeros => 'Nur Zahlen';
	@override String get gpsDesativado => 'Standortdienst deaktiviert.';
	@override String get gpsCapturado => 'KOORDINATEN ERFASST';
	@override String get gpsCapturar => 'GPS-POSITION ERFASSEN';
	@override String get midiaAdicionar => 'MEDIEN HINZUFÜGEN';
	@override String get midiaSubVazio => 'Fotos, Videos oder PDFs';
	@override String get midiaSubMais => 'Weiteres Foto, Video oder PDF hinzufügen';
	@override String get midiaPdfAnexado => 'PDF ANGEHÄNGT';
	@override String get midiaVideoGravado => 'VIDEO AUFGENOMMEN';
	@override String get midiaFotoCapturada => 'FOTO AUFGENOMMEN';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: '${nome} (1 S.)',
		other: '${nome} (${n} S.)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Anhang #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'Medium entfernen';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n,
		one: 'MEDIUM WIRD VERARBEITET...',
		other: '${n} MEDIEN WERDEN VERARBEITET...',
	);
	@override String get midiaProcessandoSub => 'Speichern und Integritätsberechnung im Hintergrund...';
	@override String get midiaModalTitulo => 'MEDIEN HINZUFÜGEN (FOTO, VIDEO ODER PDF)';
	@override String get midiaTirarFoto => 'Foto mit Kamera aufnehmen';
	@override String get midiaGravarVideo => 'Video mit Kamera aufnehmen';
	@override String get midiaEscolherGaleria => 'Aus Galerie auswählen';
	@override String get midiaEscolherGaleriaSub => 'Fotos und Videos';
	@override String get midiaSelecionarPdf => 'PDF-Datei auswählen';
	@override String get refMatVazioCatalogo => 'Noch keine Materialien im Katalog registriert.\nTippen Sie unten, um ein neues Material zu registrieren.';
	@override String get refMatVazioBloco => 'Keine Materialien in Block 1 registriert.\nGehen Sie zurück und fügen Sie zuerst Materialien hinzu.';
	@override String get botaoCadastrarNovoMaterial => 'NEUES MATERIAL REGISTRIEREN';
	@override String get conclusaoTitulo => 'PROTOKOLL ABGESCHLOSSEN';
	@override String get conclusaoSubtitulo => 'Alle Daten wurden offline erfasst.\nDer Eintrag ist bereit zum Signieren und Exportieren.';
	@override String get botaoGerarRelatorio => 'BERICHT ERSTELLEN';
	@override String erroGerarRelatorio({required Object erro}) => 'Fehler beim Erstellen des Berichts: ${erro}';
	@override String get tipoConteudoNaoSuportado => 'Nicht unterstützter Inhaltstyp';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'Nicht implementierter Typ: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Fixalog-Bericht';
	@override String get sufixoCopia => 'Kopie';
	@override late final _Translations$wizard$seletorVideo$de seletorVideo = _Translations$wizard$seletorVideo$de._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$de extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'Worum geht es in Ihrer Rückmeldung?';
	@override String get categoriaProtocolo => 'Protokoll';
	@override String get categoriaAplicativo => 'App';
	@override String get hintDescricao => 'Beschreiben Sie das Problem, die Frage oder den Vorschlag...';
	@override String get avisoOffline => 'Offline gespeichert und automatisch gesendet, sobald Empfang besteht.';
	@override String get botaoEnviar => 'RÜCKMELDUNG SENDEN';
	@override String get sucessoEnvio => 'Rückmeldung gespeichert! Wird bei Verbindung automatisch gesendet.';
	@override String get navegar => 'Navigieren';
	@override String get desenhar => 'Zeichnen';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$de extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Konto zur Löschung vorgemerkt';
	@override String subtitulo({required Object dataHora}) => 'Ihr Konto im Aresta-Ökosystem ist für die endgültige Löschung ab dem ${dataHora} vorgemerkt.';
	@override String get resumoImpacto => 'Solange die Löschung vorgemerkt ist, bleibt der angemeldete Zugriff auf Fixalog gesperrt. Sie können die Löschung jetzt abbrechen oder sich abmelden — Ihre lokalen Berichte und kryptografischen ECDSA-Schlüssel bleiben auf diesem Gerät unverändert erhalten.';
	@override String get botaoCancelar => 'LÖSCHUNG ABBRECHEN UND ZUR APP';
	@override String get botaoSair => 'ABMELDEN';
	@override String get cancelando => 'LÖSCHUNG WIRD ABGEBROCHEN...';
	@override String get contaJaExcluida => 'Dieses Konto wurde bereits endgültig gelöscht und kann nicht mehr reaktiviert werden. Melden Sie sich ab, um auf diesem Gerät fortzufahren.';
	@override String get erroSemConexao => 'Keine Internetverbindung. Verbinden Sie sich, um die Kontolöschung abzubrechen.';
	@override String get erroSessaoExpirada => 'Ihre Sitzung ist abgelaufen oder wurde widerrufen. Melden Sie sich ab und erneut an, um die Löschung abzubrechen.';
	@override String get erroGenerico => 'Die Löschung konnte derzeit nicht abgebrochen werden. Bitte versuchen Sie es gleich erneut.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$de extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Fixalog-Bericht wird versiegelt';
	@override String get tituloConcluido => 'Bericht Bereit';
	@override String get tituloFalha => 'Erstellung Fehlgeschlagen';
	@override String get botaoVisualizar => 'BERICHT ANZEIGEN';
	@override String get statusIniciando => 'Wird gestartet...';
	@override String get statusLendoDados => 'Sitzungsdaten werden gelesen...';
	@override String get statusProcessandoMidias => 'Medien werden verarbeitet...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'Fotos und Videos werden komprimiert (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Videos werden transkodiert (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'PDF-Dokumente werden verarbeitet (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'EPUB 3-Bericht wird erstellt...';
	@override String get statusAssinandoXml => 'Digitale Signatur mit XML-DSig wird erstellt...';
	@override String get statusEmpacotandoEpub => 'EPUB 3-Container wird gepackt...';
	@override String get statusSucesso => 'Bericht erfolgreich erstellt und signiert!';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$de extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'Teilen';
	@override String get tooltipExportarEpub => 'EPUB-Datei exportieren';
	@override String get tooltipAbrirExterno => 'Extern öffnen';
	@override String get botaoCompartilhar => 'TEILEN';
	@override String get carregando => 'Bericht wird geladen...';
	@override String erroCarregar({required Object erro}) => 'Bericht konnte nicht geladen werden:\n${erro}';
	@override String get erroSemCaminho => 'Kein EPUB- oder XHTML-Dateipfad zur Anzeige angegeben.';
	@override String erroCompartilharEpub({required Object erro}) => 'Fehler beim Teilen der EPUB-Datei: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'Fehler beim Öffnen in einer externen App: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Fehler beim Teilen des Weblinks: ${erro}';
	@override String get uploadTituloPublicando => 'Bericht wird auf Fixalog veröffentlicht';
	@override String get uploadTituloSemInternet => 'Keine Internetverbindung';
	@override String get uploadTituloFalha => 'Bericht konnte nicht veröffentlicht werden';
	@override String get uploadDescricaoSemInternet => 'Für die Veröffentlichung des Berichts in der Cloud und die Erstellung des Freigabelinks ist eine Internetverbindung erforderlich. Der Upload wird automatisch im Hintergrund fortgesetzt, sobald wieder Empfang besteht.';
	@override String get uploadErroVerificacaoPadrao => 'Die Überprüfung des Berichts auf dem Server konnte nicht abgeschlossen werden.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Berichtsblöcke werden hochgeladen (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Integrität und Medien werden auf dem Server geprüft (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'UPLOAD ABBRECHEN';
	@override String get uploadBotaoContinuarSegundoPlano => 'IM HINTERGRUND FORTSETZEN';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$de extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'Zur vorherigen Seite zurückkehren';
	@override String get versaoResumidaSufixo => ' (Kurzfassung)';
	@override String get avisoResumoImpresso => 'Dieses Dokument ist eine gedruckte Darstellung. Dieses PDF ist eine Kurzzusammenfassung für den schnellen Ausdruck. Der vollständige Sachverständigenbericht mit hochauflösenden Medien, Videos und digitaler X.509 XML-DSig-Signatur befindet sich in der entsprechenden EPUB 3-Datei.';
	@override String get rotuloSessao => 'SITZUNG';
	@override String get rotuloUrlCanonica => 'Kanonische URL';
	@override String get rotuloNome => 'Name';
	@override String get rotuloAssociacao => 'Verband';
	@override String get secaoAnexoCatalogoTitulo => 'ANHANG — KATALOG DER REFERENZIERTEN MATERIALIEN';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'Original-PDF herunterladen / öffnen (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Seite ${pagina} von ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'Seite ${pagina} von ${nome}';
	@override String get videoNaoSuportado => 'Ihr Viewer unterstützt keine Videowiedergabe.';
	@override String get altFrameInspecao => 'Einzelbild der Inspektion';
	@override String get altQrCodeVideo => 'QR-Code des Videos';
	@override String get legendaQrCodeVideo => 'Scannen, um das Video dieses Fixpunkts online anzusehen';
	@override String get altQrCodeRelatorioOficial => 'QR-Code des offiziellen Berichts';
	@override String get navSumarioTitulo => 'Inhaltsverzeichnis';
	@override String get navSumarioCabecalho => 'Navigationsverzeichnis';
	@override String get navRelatorioVistoria => 'Prüfbericht';
	@override String navItemMaterial({required Object nome}) => 'Material: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$de extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$de._(TranslationsDe root) : this._root = root, super.internal(root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'Videoausschnitt auswählen (max. ${limite}s)';
	@override String descricao({required Object duracao, required Object limite}) => 'Das Video dauert ${duracao}. Wählen Sie einen Abschnitt von bis zu ${limite} Sekunden für den Bericht aus:';
	@override String get botaoConfirmar => 'Ausschnitt bestätigen';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Ja',
			'comum.nao' => 'Nein',
			'comum.cancelar' => 'Abbrechen',
			'comum.cancelarCaixaAlta' => 'ABBRECHEN',
			'comum.removerCaixaAlta' => 'ENTFERNEN',
			'comum.fechar' => 'Schließen',
			'comum.fecharCaixaAlta' => 'SCHLIESSEN',
			'comum.tentarNovamente' => 'Erneut versuchen',
			'comum.erro' => ({required Object detalhe}) => 'Fehler: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Schwerwiegender Fehler beim Lesen der Datenbank: ${erro}',
			'configuracoes.titulo' => 'Einstellungen',
			'configuracoes.seletorIdiomaTitulo' => 'App-Sprache',
			'configuracoes.seletorIdiomaSubtitulo' => 'Ändert die Sprache der Benutzeroberfläche, Protokolle und neuen Berichte',
			'configuracoes.secaoIdentidadeTitulo' => 'Konto und Kryptografische Identität',
			'configuracoes.rotuloContaOidc' => 'OIDC-Konto',
			'configuracoes.contaOidcNaoVinculada' => 'Nicht verknüpft (lokaler Modus)',
			'configuracoes.rotuloFingerprintChave' => 'ECDSA P-256 Schlüssel',
			'configuracoes.botaoGerenciarIdentidade' => 'OIDC-KONTO VERKNÜPFEN / BEARBEITEN',
			'configuracoes.secaoGovernancaTitulo' => 'GOVERNANCE UND RECHTLICHE BEDINGUNGEN',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Akzeptierte Version: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Zustimmung am: ${dataHora}',
			'configuracoes.termosPendente' => 'Zustimmung ausstehend',
			'configuracoes.botaoConsultarTermos' => 'NUTZUNGSBEDINGUNGEN & DATENSCHUTZ ANSEHEN',
			'configuracoes.secaoComunidadeTitulo' => 'SUPPORT, FEEDBACK & COMMUNITY',
			'configuracoes.botaoFeedback' => 'PROBLEM ODER VORSCHLAG MELDEN',
			'configuracoes.botaoWhatsapp' => 'ARESTA-COMMUNITY AUF WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'OFFIZIELLES ARESTA CLIMB PORTAL',
			'configuracoes.feedback.tituloSheet' => 'Worum geht es in Ihrer Rückmeldung?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protokoll',
			'configuracoes.feedback.categoriaAplicativo' => 'App',
			'configuracoes.feedback.hintDescricao' => 'Beschreiben Sie das Problem, die Frage oder den Vorschlag...',
			'configuracoes.feedback.avisoOffline' => 'Offline gespeichert und automatisch gesendet, sobald Empfang besteht.',
			'configuracoes.feedback.botaoEnviar' => 'RÜCKMELDUNG SENDEN',
			'configuracoes.feedback.sucessoEnvio' => 'Rückmeldung gespeichert! Wird bei Verbindung automatisch gesendet.',
			'configuracoes.feedback.navegar' => 'Navigieren',
			'configuracoes.feedback.desenhar' => 'Zeichnen',
			'historico.titulo' => 'Verlauf',
			'historico.subtitulo' => 'Ausgefüllte Wartungseinträge',
			'historico.tooltipSincronizar' => 'Mit der Cloud synchronisieren',
			'historico.metricaLogsTotais' => 'LOGS GESAMT',
			'historico.metricaUltimoLog' => 'LETZTES LOG',
			'historico.abaManutencoes' => 'WARTUNGEN',
			'historico.abaMateriais' => 'MATERIALIEN',
			'historico.vazioRelatorios' => 'Keine ausgefüllten Berichte.',
			'historico.vazioMateriais' => 'Keine Materialien registriert.',
			'historico.statusEmProgresso' => 'IN BEARBEITUNG',
			'historico.statusGerado' => 'ERSTELLT',
			'historico.acaoContinuar' => 'Eingabe fortsetzen',
			'historico.acaoAbrirRelatorio' => 'Bericht öffnen',
			'historico.acaoEditar' => 'Bearbeiten',
			'historico.acaoDuplicar' => 'Kopie erstellen',
			'historico.acaoExcluir' => 'Löschen',
			'historico.dialogoDuplicando' => 'Kopie des Berichts wird erstellt...',
			'historico.confirmarExclusaoTitulo' => 'Protokoll löschen',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'Möchten Sie "${titulo}" wirklich dauerhaft löschen?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Fehler beim Laden der Sitzung: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Fehler beim Erstellen der Kopie: ${erro}',
			'historico.botaoCarregarMais' => 'MEHR LADEN',
			'historico.tituloPadraoProtocolo' => 'Protokoll',
			'identidade.contaOidcTitulo' => 'KRYPTOGRAFISCHES IDENTITÄTSKONTO (PFLICHTFELD)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Melden Sie sich mit Ihrem Google- oder Apple-Konto an, um Ihre Sachverständigen-Identität zu verknüpfen und Ihr einheitliches Aresta Climb Profil zu laden.',
			'identidade.contaOidcDescricaoGoogle' => 'Melden Sie sich mit Ihrem Google-Konto an, um Ihre Sachverständigen-Identität zu verknüpfen und Ihr einheitliches Aresta Climb Profil zu laden.',
			'identidade.botaoContinuarGoogle' => 'Mit Google fortfahren',
			'identidade.botaoContinuarApple' => 'Mit Apple fortfahren',
			'identidade.botaoTrocarConta' => 'Wechseln',
			'identidade.botaoEscolherFoto' => 'Foto auswählen',
			'identidade.botaoUsarAvatarPadrao' => 'Standard-Avatar verwenden',
			'identidade.labelNomePublico' => 'ÖFFENTLICHER ANZEIGENAME (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'Z. B. MAX / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Andere Nutzer sehen diesen öffentlichen Namen auf signierten Berichten, Topos und Kommentaren im Aresta Climb Ökosystem.',
			'identidade.labelAssociacao' => 'KLETTERVEREIN / VERBAND (OPTIONAL)',
			'identidade.hintPesquisarClube' => 'Verband, Sektion oder Verein suchen...',
			'identidade.hintAssociacaoOutro' => 'Z. B. DAV / ÖAV',
			'identidade.opcaoNaoAssociado' => 'Kein Vereinsmitglied',
			'identidade.opcaoOutroClube' => 'Andere',
			'identidade.segurancaHardwareTitulo' => 'HARDWARE-SICHERHEIT',
			'identidade.segurancaHardwareDescricao' => 'Wenn Sie fortfahren, wird im verschlüsselten Schlüsselspeicher dieses Geräts ein privater ECDSA P-256 Schlüssel erzeugt und mit Ihrer Google- oder Apple-Anmeldung (OpenPubkey) verknüpft. Ihre Wartungen werden mit überprüfbarer Urheberschaft digital signiert.',
			'identidade.permissoesTitulo' => 'GERÄTEBERECHTIGUNGEN',
			'identidade.permissaoCamera' => 'KAMERAZUGRIFF',
			'identidade.permissaoGps' => 'STANDORT (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'SCHLÜSSEL GENERIEREN UND STARTEN',
			'identidade.erroProcessarAvatar' => 'Das ausgewählte Bild konnte nicht verarbeitet werden.',
			'identidade.erroNomeVazio' => 'Achtung: Der Name darf nicht leer sein.',
			'identidade.erroAutenticacaoObrigatoria' => 'Bitte melden Sie sich mit Google oder Apple an, bevor Sie fortfahren.',
			'identidade.erroLoginOidc' => 'Anmeldung konnte nicht abgeschlossen werden. Bitte erneut versuchen.',
			'identidade.erroSemConexaoOidc' => 'Keine Internetverbindung. Verbinden Sie sich, um Ihr Konto zu verknüpfen.',
			'identidade.erroSemContaDispositivoOidc' => 'Kein Google-Konto auf diesem Gerät gefunden. Fügen Sie in den Geräteeinstellungen ein Google-Konto hinzu und versuchen Sie es erneut.',
			'identidade.erroSalvarGenerico' => 'Identität konnte nicht gespeichert werden. Bitte erneut versuchen.',
			'identidade.exclusaoAgendada.titulo' => 'Konto zur Löschung vorgemerkt',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Ihr Konto im Aresta-Ökosystem ist für die endgültige Löschung ab dem ${dataHora} vorgemerkt.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'Solange die Löschung vorgemerkt ist, bleibt der angemeldete Zugriff auf Fixalog gesperrt. Sie können die Löschung jetzt abbrechen oder sich abmelden — Ihre lokalen Berichte und kryptografischen ECDSA-Schlüssel bleiben auf diesem Gerät unverändert erhalten.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'LÖSCHUNG ABBRECHEN UND ZUR APP',
			'identidade.exclusaoAgendada.botaoSair' => 'ABMELDEN',
			'identidade.exclusaoAgendada.cancelando' => 'LÖSCHUNG WIRD ABGEBROCHEN...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'Dieses Konto wurde bereits endgültig gelöscht und kann nicht mehr reaktiviert werden. Melden Sie sich ab, um auf diesem Gerät fortzufahren.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'Keine Internetverbindung. Verbinden Sie sich, um die Kontolöschung abzubrechen.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'Ihre Sitzung ist abgelaufen oder wurde widerrufen. Melden Sie sich ab und erneut an, um die Löschung abzubrechen.',
			'identidade.exclusaoAgendada.erroGenerico' => 'Die Löschung konnte derzeit nicht abgebrochen werden. Bitte versuchen Sie es gleich erneut.',
			'navegacao.abaNovo' => 'Neues Protokoll',
			'navegacao.abaHistorico' => 'Verlauf',
			'navegacao.abaConfig' => 'Einstellungen',
			'protocolos.mantenedorIndependente' => 'UNABHÄNGIGER ROUTENWART',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Gute Tour, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Gute Tour.',
			'protocolos.secaoNovoRegistro' => 'NEUER WARTUNGSEINTRAG',
			'protocolos.botaoIniciar' => 'STARTEN',
			'protocolos.tagPreventivo' => 'PRÄVENTIVPROTOKOLL',
			'protocolos.tagTecnico' => 'TECHNISCHES PROTOKOLL',
			'protocolos.tagRegistroLivre' => 'FREIER EINTRAG',
			'protocolos.tagCatalogoInsumos' => 'MATERIALKATALOG',
			'protocolos.cardInspecaoTitulo' => 'Sichtprüfung von\nFixpunkten',
			'protocolos.cardManutencaoTitulo' => 'Wartung von\nFixpunkten',
			'protocolos.cardAberturaTitulo' => 'Neutour / Erstbegehung',
			'protocolos.cardExpressoTitulo' => 'Express-Protokoll\n(Fotos + Ort)',
			'protocolos.cardMaterialTitulo' => 'Registrierung von\nMaterialien',
			'relatorios.tituloPadrao' => 'Technischer Bericht',
			'relatorios.assuntoEpub' => 'Technischer Bericht Fixalog (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Fixalog-Bericht wird versiegelt',
			'relatorios.geracao.tituloConcluido' => 'Bericht Bereit',
			'relatorios.geracao.tituloFalha' => 'Erstellung Fehlgeschlagen',
			'relatorios.geracao.botaoVisualizar' => 'BERICHT ANZEIGEN',
			'relatorios.geracao.statusIniciando' => 'Wird gestartet...',
			'relatorios.geracao.statusLendoDados' => 'Sitzungsdaten werden gelesen...',
			'relatorios.geracao.statusProcessandoMidias' => 'Medien werden verarbeitet...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Fotos und Videos werden komprimiert (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Videos werden transkodiert (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'PDF-Dokumente werden verarbeitet (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'EPUB 3-Bericht wird erstellt...',
			'relatorios.geracao.statusAssinandoXml' => 'Digitale Signatur mit XML-DSig wird erstellt...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'EPUB 3-Container wird gepackt...',
			'relatorios.geracao.statusSucesso' => 'Bericht erfolgreich erstellt und signiert!',
			'relatorios.visualizador.tooltipCompartilhar' => 'Teilen',
			'relatorios.visualizador.tooltipExportarEpub' => 'EPUB-Datei exportieren',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Extern öffnen',
			'relatorios.visualizador.botaoCompartilhar' => 'TEILEN',
			'relatorios.visualizador.carregando' => 'Bericht wird geladen...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'Bericht konnte nicht geladen werden:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'Kein EPUB- oder XHTML-Dateipfad zur Anzeige angegeben.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Fehler beim Teilen der EPUB-Datei: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Fehler beim Öffnen in einer externen App: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Fehler beim Teilen des Weblinks: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Bericht wird auf Fixalog veröffentlicht',
			'relatorios.visualizador.uploadTituloSemInternet' => 'Keine Internetverbindung',
			'relatorios.visualizador.uploadTituloFalha' => 'Bericht konnte nicht veröffentlicht werden',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'Für die Veröffentlichung des Berichts in der Cloud und die Erstellung des Freigabelinks ist eine Internetverbindung erforderlich. Der Upload wird automatisch im Hintergrund fortgesetzt, sobald wieder Empfang besteht.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'Die Überprüfung des Berichts auf dem Server konnte nicht abgeschlossen werden.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Berichtsblöcke werden hochgeladen (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Integrität und Medien werden auf dem Server geprüft (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'UPLOAD ABBRECHEN',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'IM HINTERGRUND FORTSETZEN',
			'relatorios.laudo.voltarPaginaAnterior' => 'Zur vorherigen Seite zurückkehren',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Kurzfassung)',
			'relatorios.laudo.avisoResumoImpresso' => 'Dieses Dokument ist eine gedruckte Darstellung. Dieses PDF ist eine Kurzzusammenfassung für den schnellen Ausdruck. Der vollständige Sachverständigenbericht mit hochauflösenden Medien, Videos und digitaler X.509 XML-DSig-Signatur befindet sich in der entsprechenden EPUB 3-Datei.',
			'relatorios.laudo.rotuloSessao' => 'SITZUNG',
			'relatorios.laudo.rotuloUrlCanonica' => 'Kanonische URL',
			'relatorios.laudo.rotuloNome' => 'Name',
			'relatorios.laudo.rotuloAssociacao' => 'Verband',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'ANHANG — KATALOG DER REFERENZIERTEN MATERIALIEN',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Original-PDF herunterladen / öffnen (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Seite ${pagina} von ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Seite ${pagina} von ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Ihr Viewer unterstützt keine Videowiedergabe.',
			'relatorios.laudo.altFrameInspecao' => 'Einzelbild der Inspektion',
			'relatorios.laudo.altQrCodeVideo' => 'QR-Code des Videos',
			'relatorios.laudo.legendaQrCodeVideo' => 'Scannen, um das Video dieses Fixpunkts online anzusehen',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'QR-Code des offiziellen Berichts',
			'relatorios.laudo.navSumarioTitulo' => 'Inhaltsverzeichnis',
			'relatorios.laudo.navSumarioCabecalho' => 'Navigationsverzeichnis',
			'relatorios.laudo.navRelatorioVistoria' => 'Prüfbericht',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Material: ${nome}',
			'termos.tituloTela' => 'Nutzungsbedingungen und Technische Prüfung',
			'termos.erroCarregar' => 'Die lokalen Nutzungsbedingungen konnten nicht geladen werden. Bitte versuchen Sie es erneut.',
			'termos.botaoTentarNovamente' => 'Erneut Versuchen',
			'termos.botaoLerPolitica' => 'Datenschutzerklärung Lesen',
			'termos.checkboxDeclaro' => 'Ich habe die Nutzungsbedingungen und die Datenschutzerklärung gelesen und stimme ihnen zu.',
			'termos.botaoAceitar' => 'Bedingungen Akzeptieren und Fortfahren',
			'termos.politicaPrivacidadeTitulo' => 'Datenschutzerklärung - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'SCHRITT ${numero}',
			'wizard.botaoVoltarPasso' => 'ZU DIESEM SCHRITT ZURÜCKKEHREN',
			'wizard.botaoConcluir' => 'ABSCHLIESSEN',
			'wizard.botaoSeguinte' => 'WEITER',
			'wizard.botaoPular' => 'ÜBERSPRINGEN',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'LISTE ABSCHLIESSEN (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Bitte füllen Sie alle Pflichtfelder aus, um fortzufahren.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Bitte füllen Sie alle Pflichtfelder des vorherigen Schritts aus, um fortzufahren.',
			'wizard.avisoCamposItemObrigatorios' => 'Bitte füllen Sie die Pflichtfelder des Elements aus.',
			'wizard.botaoAdicionarItem' => 'ELEMENT HINZUFÜGEN',
			'wizard.botaoAdicionarOutro' => 'WEITERES HINZUFÜGEN',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'Mindestens 1 Pflichtelement.', other: 'Mindestens ${n} Pflichtelemente.', ), 
			'wizard.selecioneTipo' => 'TYP AUSWÄHLEN',
			'wizard.botaoConfirmarItem' => 'ELEMENT BESTÄTIGEN',
			'wizard.removerItemTitulo' => 'Element entfernen?',
			'wizard.removerItemCorpo' => ({required Object item}) => '"${item}" entfernen?',
			'wizard.hintTexto' => 'Hier eingeben...',
			'wizard.hintTextoArea' => 'Hier eingeben... (unterstützt **fett**, *kursiv*, # Überschrift und Listen)',
			'wizard.hintNumeros' => 'Nur Zahlen',
			'wizard.gpsDesativado' => 'Standortdienst deaktiviert.',
			'wizard.gpsCapturado' => 'KOORDINATEN ERFASST',
			'wizard.gpsCapturar' => 'GPS-POSITION ERFASSEN',
			'wizard.midiaAdicionar' => 'MEDIEN HINZUFÜGEN',
			'wizard.midiaSubVazio' => 'Fotos, Videos oder PDFs',
			'wizard.midiaSubMais' => 'Weiteres Foto, Video oder PDF hinzufügen',
			'wizard.midiaPdfAnexado' => 'PDF ANGEHÄNGT',
			'wizard.midiaVideoGravado' => 'VIDEO AUFGENOMMEN',
			'wizard.midiaFotoCapturada' => 'FOTO AUFGENOMMEN',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: '${nome} (1 S.)', other: '${nome} (${n} S.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Anhang #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Medium entfernen',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('de'))(n, one: 'MEDIUM WIRD VERARBEITET...', other: '${n} MEDIEN WERDEN VERARBEITET...', ), 
			'wizard.midiaProcessandoSub' => 'Speichern und Integritätsberechnung im Hintergrund...',
			'wizard.midiaModalTitulo' => 'MEDIEN HINZUFÜGEN (FOTO, VIDEO ODER PDF)',
			'wizard.midiaTirarFoto' => 'Foto mit Kamera aufnehmen',
			'wizard.midiaGravarVideo' => 'Video mit Kamera aufnehmen',
			'wizard.midiaEscolherGaleria' => 'Aus Galerie auswählen',
			'wizard.midiaEscolherGaleriaSub' => 'Fotos und Videos',
			'wizard.midiaSelecionarPdf' => 'PDF-Datei auswählen',
			'wizard.refMatVazioCatalogo' => 'Noch keine Materialien im Katalog registriert.\nTippen Sie unten, um ein neues Material zu registrieren.',
			'wizard.refMatVazioBloco' => 'Keine Materialien in Block 1 registriert.\nGehen Sie zurück und fügen Sie zuerst Materialien hinzu.',
			'wizard.botaoCadastrarNovoMaterial' => 'NEUES MATERIAL REGISTRIEREN',
			'wizard.conclusaoTitulo' => 'PROTOKOLL ABGESCHLOSSEN',
			'wizard.conclusaoSubtitulo' => 'Alle Daten wurden offline erfasst.\nDer Eintrag ist bereit zum Signieren und Exportieren.',
			'wizard.botaoGerarRelatorio' => 'BERICHT ERSTELLEN',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Fehler beim Erstellen des Berichts: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Nicht unterstützter Inhaltstyp',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Nicht implementierter Typ: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Fixalog-Bericht',
			'wizard.sufixoCopia' => 'Kopie',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Videoausschnitt auswählen (max. ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'Das Video dauert ${duracao}. Wählen Sie einen Abschnitt von bis zu ${limite} Sekunden für den Bericht aus:',
			'wizard.seletorVideo.botaoConfirmar' => 'Ausschnitt bestätigen',
			_ => null,
		};
	}
}
