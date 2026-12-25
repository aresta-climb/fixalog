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
class TranslationsNl extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsNl({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.nl,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <nl>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsNl _root = this; // ignore: unused_field

	@override 
	TranslationsNl $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsNl(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$nl comum = _Translations$comum$nl._(_root);
	@override late final _Translations$configuracoes$nl configuracoes = _Translations$configuracoes$nl._(_root);
	@override late final _Translations$historico$nl historico = _Translations$historico$nl._(_root);
	@override late final _Translations$identidade$nl identidade = _Translations$identidade$nl._(_root);
	@override late final _Translations$navegacao$nl navegacao = _Translations$navegacao$nl._(_root);
	@override late final _Translations$protocolos$nl protocolos = _Translations$protocolos$nl._(_root);
	@override late final _Translations$relatorios$nl relatorios = _Translations$relatorios$nl._(_root);
	@override late final _Translations$termos$nl termos = _Translations$termos$nl._(_root);
	@override late final _Translations$wizard$nl wizard = _Translations$wizard$nl._(_root);
}

// Path: comum
class _Translations$comum$nl extends Translations$comum$pt_BR {
	_Translations$comum$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get sim => 'Ja';
	@override String get nao => 'Nee';
	@override String get cancelar => 'Annuleren';
	@override String get cancelarCaixaAlta => 'ANNULEREN';
	@override String get removerCaixaAlta => 'VERWIJDEREN';
	@override String get fechar => 'Sluiten';
	@override String get fecharCaixaAlta => 'SLUITEN';
	@override String get tentarNovamente => 'Opnieuw proberen';
	@override String erro({required Object detalhe}) => 'Fout: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'Fatale fout bij lezen van database: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$nl extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Instellingen';
	@override String get seletorIdiomaTitulo => 'Taal van de app';
	@override String get seletorIdiomaSubtitulo => 'Wijzigt de taal van de interface, protocollen en nieuwe rapporten';
	@override String get secaoIdentidadeTitulo => 'Account en Cryptografische Identiteit';
	@override String get rotuloContaOidc => 'OIDC-account';
	@override String get contaOidcNaoVinculada => 'Niet gekoppeld (lokale modus)';
	@override String get rotuloFingerprintChave => 'ECDSA P-256-sleutel';
	@override String get botaoGerenciarIdentidade => 'OIDC-ACCOUNT KOPPELEN / BEWERKEN';
	@override String get secaoGovernancaTitulo => 'GOVERNANCE EN JURIDISCHE VOORWAARDEN';
	@override String termosVersaoAceita({required Object versao}) => 'Geaccepteerde versie: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'Toestemming op: ${dataHora}';
	@override String get termosPendente => 'Nog niet geaccepteerd';
	@override String get botaoConsultarTermos => 'VOORWAARDEN EN PRIVACY BEKIJKEN';
	@override String get secaoComunidadeTitulo => 'ONDERSTEUNING, FEEDBACK EN COMMUNITY';
	@override String get botaoFeedback => 'PROBLEEM OF SUGGESTIE MELDEN';
	@override String get botaoWhatsapp => 'ARESTA-COMMUNITY OP WHATSAPP';
	@override String get botaoPortalWeb => 'OFFICIEEL ARESTA CLIMB-PORTAAL';
	@override late final _Translations$configuracoes$feedback$nl feedback = _Translations$configuracoes$feedback$nl._(_root);
}

// Path: historico
class _Translations$historico$nl extends Translations$historico$pt_BR {
	_Translations$historico$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Geschiedenis';
	@override String get subtitulo => 'Ingevulde onderhoudsregistraties';
	@override String get tooltipSincronizar => 'Synchroniseren met de cloud';
	@override String get metricaLogsTotais => 'TOTAAL LOGS';
	@override String get metricaUltimoLog => 'LAATSTE LOG';
	@override String get abaManutencoes => 'ONDERHOUD';
	@override String get abaMateriais => 'MATERIALEN';
	@override String get vazioRelatorios => 'Nog geen rapporten ingevuld.';
	@override String get vazioMateriais => 'Nog geen materialen geregistreerd.';
	@override String get statusEmProgresso => 'IN UITVOERING';
	@override String get statusGerado => 'GEGENEREERD';
	@override String get acaoContinuar => 'Verder invullen';
	@override String get acaoAbrirRelatorio => 'Rapport openen';
	@override String get acaoEditar => 'Bewerken';
	@override String get acaoDuplicar => 'Kopie maken';
	@override String get acaoExcluir => 'Verwijderen';
	@override String get dialogoDuplicando => 'Kopie van rapport maken...';
	@override String get confirmarExclusaoTitulo => 'Protocol verwijderen';
	@override String confirmarExclusaoCorpo({required Object titulo}) => 'Weet je zeker dat je "${titulo}" definitief wilt verwijderen?';
	@override String erroCarregarSessao({required Object erro}) => 'Fout bij laden van sessie: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'Fout bij maken van kopie: ${erro}';
	@override String get botaoCarregarMais => 'MEER LADEN';
	@override String get tituloPadraoProtocolo => 'Protocol';
}

// Path: identidade
class _Translations$identidade$nl extends Translations$identidade$pt_BR {
	_Translations$identidade$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'CRYPTOGRAFISCH IDENTITEITSACCOUNT (VERPLICHT)';
	@override String get contaOidcDescricaoGoogleApple => 'Log in met je Google- of Apple-account om je technische identiteit te koppelen en je gedeelde Aresta Climb-profiel te laden.';
	@override String get contaOidcDescricaoGoogle => 'Log in met je Google-account om je technische identiteit te koppelen en je gedeelde Aresta Climb-profiel te laden.';
	@override String get botaoContinuarGoogle => 'Doorgaan met Google';
	@override String get botaoContinuarApple => 'Doorgaan met Apple';
	@override String get botaoTrocarConta => 'Wisselen';
	@override String get botaoEscolherFoto => 'Foto kiezen';
	@override String get botaoUsarAvatarPadrao => 'Standaardavatar gebruiken';
	@override String get labelNomePublico => 'OPENBARE WEERGAVENAAM (ARESTA CLIMB & FIXALOG)';
	@override String get hintNomePublico => 'BIJV.: JORGEN / ALEX HONNOLD';
	@override String get avisoNomePublico => 'Andere gebruikers zien deze openbare naam in ondertekende rapporten, topo\'s en opmerkingen binnen het Aresta Climb-ecosysteem.';
	@override String get labelAssociacao => 'KLIMCLUB / KLIMVERENIGING (OPTIONEEL)';
	@override String get hintPesquisarClube => 'Zoek federatie, vereniging of club...';
	@override String get hintAssociacaoOutro => 'BIJV.: NKBV';
	@override String get opcaoNaoAssociado => 'Geen lid';
	@override String get opcaoOutroClube => 'Overig';
	@override String get segurancaHardwareTitulo => 'HARDWAREBEVEILIGING';
	@override String get segurancaHardwareDescricao => 'Als je doorgaat, wordt er een ECDSA P-256-privésleutel gegenereerd in de versleutelde kluis van dit apparaat en gekoppeld aan je Google- of Apple-login (OpenPubkey). Je onderhoudswerkzaamheden worden digitaal ondertekend met verifieerbaar auteurschap.';
	@override String get permissoesTitulo => 'APPARAATMACHTIGINGEN';
	@override String get permissaoCamera => 'CAMERATOEGANG';
	@override String get permissaoGps => 'LOCATIE (GPS)';
	@override String get botaoGerarChavesEntrar => 'SLEUTELS GENEREREN EN INLOGGEN';
	@override String get erroProcessarAvatar => 'De geselecteerde afbeelding kon niet worden verwerkt.';
	@override String get erroNomeVazio => 'Let op. De naam mag niet leeg zijn.';
	@override String get erroAutenticacaoObrigatoria => 'Log eerst in met Google of Apple voordat je doorgaat.';
	@override String get erroLoginOidc => 'Authenticatie kon niet worden voltooid. Probeer het opnieuw.';
	@override String get erroSemConexaoOidc => 'Geen internetverbinding. Maak verbinding om je account te koppelen.';
	@override String get erroSemContaDispositivoOidc => 'Geen Google-account gevonden op dit apparaat. Voeg een Google-account toe in de apparaatinstellingen en probeer het opnieuw.';
	@override String get erroSalvarGenerico => 'De identiteit kon niet worden opgeslagen. Probeer het opnieuw.';
	@override late final _Translations$identidade$exclusaoAgendada$nl exclusaoAgendada = _Translations$identidade$exclusaoAgendada$nl._(_root);
}

// Path: navegacao
class _Translations$navegacao$nl extends Translations$navegacao$pt_BR {
	_Translations$navegacao$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'Nieuw Protocol';
	@override String get abaHistorico => 'Geschiedenis';
	@override String get abaConfig => 'Instellingen';
}

// Path: protocolos
class _Translations$protocolos$nl extends Translations$protocolos$pt_BR {
	_Translations$protocolos$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'ONAFHANKELIJK BEHAKER';
	@override String saudacaoComNome({required Object nome}) => 'Goede dag, ${nome}.';
	@override String get saudacaoSemNome => 'Goede dag.';
	@override String get secaoNovoRegistro => 'NIEUWE ONDERHOUDSREGISTRATIE';
	@override String get botaoIniciar => 'STARTEN';
	@override String get tagPreventivo => 'PREVENTIEF PROTOCOL';
	@override String get tagTecnico => 'TECHNISCH PROTOCOL';
	@override String get tagRegistroLivre => 'VRIJE REGISTRATIE';
	@override String get tagCatalogoInsumos => 'MATERIAALCATALOGUS';
	@override String get cardInspecaoTitulo => 'Visuele Inspectie van\nVaste Zekeringen';
	@override String get cardManutencaoTitulo => 'Onderhoud van\nVaste Zekeringen';
	@override String get cardAberturaTitulo => 'Route-opening';
	@override String get cardExpressoTitulo => 'Snelle Registratie\n(Foto\'s + Locatie)';
	@override String get cardMaterialTitulo => 'Registratie van\nMaterialen';
}

// Path: relatorios
class _Translations$relatorios$nl extends Translations$relatorios$pt_BR {
	_Translations$relatorios$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'Technisch Rapport';
	@override String get assuntoEpub => 'Fixalog Technisch Rapport (EPUB 3)';
	@override late final _Translations$relatorios$geracao$nl geracao = _Translations$relatorios$geracao$nl._(_root);
	@override late final _Translations$relatorios$visualizador$nl visualizador = _Translations$relatorios$visualizador$nl._(_root);
	@override late final _Translations$relatorios$laudo$nl laudo = _Translations$relatorios$laudo$nl._(_root);
}

// Path: termos
class _Translations$termos$nl extends Translations$termos$pt_BR {
	_Translations$termos$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'Gebruiksvoorwaarden en Technische Audit';
	@override String get erroCarregar => 'De lokale gebruiksvoorwaarden konden niet worden geladen. Probeer het opnieuw.';
	@override String get botaoTentarNovamente => 'Opnieuw proberen';
	@override String get botaoLerPolitica => 'Privacybeleid lezen';
	@override String get checkboxDeclaro => 'Ik heb de Gebruiksvoorwaarden en het Privacybeleid gelezen en ga hiermee akkoord.';
	@override String get botaoAceitar => 'Voorwaarden accepteren en doorgaan';
	@override String get politicaPrivacidadeTitulo => 'Privacybeleid - Fixalog';
}

// Path: wizard
class _Translations$wizard$nl extends Translations$wizard$pt_BR {
	_Translations$wizard$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'STAP ${numero}';
	@override String get botaoVoltarPasso => 'TERUG NAAR DEZE STAP';
	@override String get botaoConcluir => 'AFRONDEN';
	@override String get botaoSeguinte => 'VOLGENDE';
	@override String get botaoPular => 'OVERSLAAN';
	@override String botaoConcluirLista({required Object quantidade}) => 'LIJST AFRONDEN (${quantidade})';
	@override String get avisoCamposObrigatorios => 'Vul alle verplichte velden in om door te gaan.';
	@override String get avisoPassoAnteriorObrigatorio => 'Vul alle verplichte velden van de vorige stap in om door te gaan.';
	@override String get avisoCamposItemObrigatorios => 'Vul de verplichte velden van dit item in.';
	@override String get botaoAdicionarItem => 'ITEM TOEVOEGEN';
	@override String get botaoAdicionarOutro => 'NOG EEN TOEVOEGEN';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('nl'))(n,
		one: 'Minimaal 1 item verplicht.',
		other: 'Minimaal ${n} items verplicht.',
	);
	@override String get selecioneTipo => 'SELECTEER TYPE';
	@override String get botaoConfirmarItem => 'ITEM BEVESTIGEN';
	@override String get removerItemTitulo => 'Item verwijderen?';
	@override String removerItemCorpo({required Object item}) => '"${item}" verwijderen?';
	@override String get hintTexto => 'Typ hier...';
	@override String get hintTextoArea => 'Typ hier... (ondersteunt **vet**, *cursief*, # kop en lijsten)';
	@override String get hintNumeros => 'Alleen cijfers';
	@override String get gpsDesativado => 'Locatieservice uitgeschakeld.';
	@override String get gpsCapturado => 'COÖRDINATEN VASTGELEGD';
	@override String get gpsCapturar => 'GPS-POSITIE VASTLEGGEN';
	@override String get midiaAdicionar => 'MEDIA TOEVOEGEN';
	@override String get midiaSubVazio => 'Foto\'s, video\'s of PDF\'s';
	@override String get midiaSubMais => 'Nog een foto, video of PDF toevoegen';
	@override String get midiaPdfAnexado => 'PDF BIJGEVOEGD';
	@override String get midiaVideoGravado => 'VIDEO OPGENOMEN';
	@override String get midiaFotoCapturada => 'FOTO GEMAAKT';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('nl'))(n,
		one: '${nome} (1 pag.)',
		other: '${nome} (${n} pag.)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Bijlage #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'Media verwijderen';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('nl'))(n,
		one: 'MEDIA VERWERKEN...',
		other: '${n} MEDIABESTANDEN VERWERKEN...',
	);
	@override String get midiaProcessandoSub => 'Opslaan en integriteit berekenen op de achtergrond...';
	@override String get midiaModalTitulo => 'MEDIA TOEVOEGEN (FOTO, VIDEO OF PDF)';
	@override String get midiaTirarFoto => 'Foto maken met camera';
	@override String get midiaGravarVideo => 'Video opnemen met camera';
	@override String get midiaEscolherGaleria => 'Kiezen uit galerij';
	@override String get midiaEscolherGaleriaSub => 'Foto\'s en video\'s';
	@override String get midiaSelecionarPdf => 'PDF-bestand selecteren';
	@override String get refMatVazioCatalogo => 'Nog geen materialen geregistreerd in de catalogus.\nTik hieronder om een nieuw materiaal te registreren.';
	@override String get refMatVazioBloco => 'Geen materialen geregistreerd in Blok 1.\nGa terug en voeg eerst materialen toe.';
	@override String get botaoCadastrarNovoMaterial => 'NIEUW MATERIAAL REGISTREREN';
	@override String get conclusaoTitulo => 'PROTOCOL VOLTOOID';
	@override String get conclusaoSubtitulo => 'Alle gegevens zijn offline verzameld.\nDe registratie is klaar om te worden ondertekend en geëxporteerd.';
	@override String get botaoGerarRelatorio => 'RAPPORT GENEREREN';
	@override String erroGerarRelatorio({required Object erro}) => 'Fout bij genereren van rapport: ${erro}';
	@override String get tipoConteudoNaoSuportado => 'Niet-ondersteund inhoudstype';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'Niet-geïmplementeerd type: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Fixalog-rapport';
	@override String get sufixoCopia => 'Kopie';
	@override late final _Translations$wizard$seletorVideo$nl seletorVideo = _Translations$wizard$seletorVideo$nl._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$nl extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'Waar gaat je melding over?';
	@override String get categoriaProtocolo => 'Protocol';
	@override String get categoriaAplicativo => 'App';
	@override String get hintDescricao => 'Beschrijf het probleem, de vraag of de suggestie...';
	@override String get avisoOffline => 'Offline opgeslagen en automatisch verzonden zodra er weer bereik is.';
	@override String get botaoEnviar => 'MELDING VERZENDEN';
	@override String get sucessoEnvio => 'Melding vastgelegd! Deze wordt verzonden zodra er verbinding is.';
	@override String get navegar => 'Navigeren';
	@override String get desenhar => 'Tekenen';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$nl extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Account gepland voor verwijdering';
	@override String subtitulo({required Object dataHora}) => 'Je account van het Aresta-ecosysteem staat gepland voor definitieve verwijdering vanaf ${dataHora}.';
	@override String get resumoImpacto => 'Zolang de verwijdering is gepland, is het geauthenticeerde gebruik van Fixalog opgeschort. Je kunt de verwijdering nu annuleren om de normale toegang te herstellen of uitloggen — je lokale rapporten en ECDSA-cryptografische sleutels blijven intact op dit apparaat.';
	@override String get botaoCancelar => 'VERWIJDERING ANNULEREN EN TERUG NAAR APP';
	@override String get botaoSair => 'UITLOGGEN';
	@override String get cancelando => 'VERWIJDERING ANNULEREN...';
	@override String get contaJaExcluida => 'Dit account is al definitief verwijderd en kan niet meer worden geheractiveerd. Log uit om op dit apparaat verder te gaan.';
	@override String get erroSemConexao => 'Geen internetverbinding. Maak verbinding om het verwijderen van je account te annuleren.';
	@override String get erroSessaoExpirada => 'Je sessie is verlopen of ingetrokken. Log uit en opnieuw in om de verwijdering te annuleren.';
	@override String get erroGenerico => 'De verwijdering kon op dit moment niet worden geannuleerd. Probeer het over enkele ogenblikken opnieuw.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$nl extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Fixalog-rapport verzegelen';
	@override String get tituloConcluido => 'Rapport gereed';
	@override String get tituloFalha => 'Genereren mislukt';
	@override String get botaoVisualizar => 'RAPPORT BEKIJKEN';
	@override String get statusIniciando => 'Starten...';
	@override String get statusLendoDados => 'Sessiegegevens lezen...';
	@override String get statusProcessandoMidias => 'Media verwerken...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'Foto\'s en video\'s comprimeren (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Video\'s transcoderen (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'PDF-documenten verwerken (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'EPUB 3-rapport opbouwen...';
	@override String get statusAssinandoXml => 'Digitaal ondertekenen met XML-DSig...';
	@override String get statusEmpacotandoEpub => 'EPUB 3-container inpakken...';
	@override String get statusSucesso => 'Rapport succesvol gegenereerd en ondertekend!';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$nl extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'Delen';
	@override String get tooltipExportarEpub => 'EPUB-bestand exporteren';
	@override String get tooltipAbrirExterno => 'Extern openen';
	@override String get botaoCompartilhar => 'DELEN';
	@override String get carregando => 'Rapport laden...';
	@override String erroCarregar({required Object erro}) => 'Het rapport kon niet worden geladen:\n${erro}';
	@override String get erroSemCaminho => 'Geen EPUB- of XHTML-bestandspad opgegeven voor weergave.';
	@override String erroCompartilharEpub({required Object erro}) => 'Fout bij delen van EPUB: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'Fout bij openen in externe app: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Fout bij delen van weblink: ${erro}';
	@override String get uploadTituloPublicando => 'Rapport publiceren op Fixalog';
	@override String get uploadTituloSemInternet => 'Geen internetverbinding';
	@override String get uploadTituloFalha => 'Het rapport kon niet worden gepubliceerd';
	@override String get uploadDescricaoSemInternet => 'Een internetverbinding is vereist om het rapport in de cloud te publiceren en de deellink te genereren. Het uploaden gaat automatisch op de achtergrond verder zodra er weer bereik is.';
	@override String get uploadErroVerificacaoPadrao => 'De verificatie van het rapport op de server kon niet worden voltooid.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Rapportblokken verzenden (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Integriteit en media op de server verifiëren (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'VERZENDEN ANNULEREN';
	@override String get uploadBotaoContinuarSegundoPlano => 'DOORGAAN OP ACHTERGROND';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$nl extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'Terug naar vorige pagina';
	@override String get versaoResumidaSufixo => ' (Beknopte versie)';
	@override String get avisoResumoImpresso => 'Dit document is een afgedrukte weergave. Deze PDF is een managementsamenvatting om snel af te drukken. Het volledige deskundigenrapport met media in hoge resolutie, video\'s en digitale handtekening XML-DSig X.509 bevindt zich in het bijbehorende EPUB 3-bestand.';
	@override String get rotuloSessao => 'SESSIE';
	@override String get rotuloUrlCanonica => 'Canonieke URL';
	@override String get rotuloNome => 'Naam';
	@override String get rotuloAssociacao => 'Vereniging';
	@override String get secaoAnexoCatalogoTitulo => 'BIJLAGE — CATALOGUS VAN VERWEZEN MATERIALEN';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'Originele PDF downloaden / openen (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Pagina ${pagina} van ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'Pagina ${pagina} van ${nome}';
	@override String get videoNaoSuportado => 'Je viewer ondersteunt geen videoweergave.';
	@override String get altFrameInspecao => 'Inspectiebeeld';
	@override String get altQrCodeVideo => 'QR-code van video';
	@override String get legendaQrCodeVideo => 'Scan om de video van deze vaste zekering online te bekijken';
	@override String get altQrCodeRelatorioOficial => 'QR-code van officieel rapport';
	@override String get navSumarioTitulo => 'Inhoudsopgave';
	@override String get navSumarioCabecalho => 'Navigatie-inhoudsopgave';
	@override String get navRelatorioVistoria => 'Inspectierapport';
	@override String navItemMaterial({required Object nome}) => 'Materiaal: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$nl extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$nl._(TranslationsNl root) : this._root = root, super.internal(root);

	final TranslationsNl _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'Videofragment selecteren (max. ${limite}s)';
	@override String descricao({required Object duracao, required Object limite}) => 'De video duurt ${duracao}. Selecteer een fragment van maximaal ${limite} seconden om op te nemen in het rapport:';
	@override String get botaoConfirmar => 'Fragment bevestigen';
}

/// The flat map containing all translations for locale <nl>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsNl {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Ja',
			'comum.nao' => 'Nee',
			'comum.cancelar' => 'Annuleren',
			'comum.cancelarCaixaAlta' => 'ANNULEREN',
			'comum.removerCaixaAlta' => 'VERWIJDEREN',
			'comum.fechar' => 'Sluiten',
			'comum.fecharCaixaAlta' => 'SLUITEN',
			'comum.tentarNovamente' => 'Opnieuw proberen',
			'comum.erro' => ({required Object detalhe}) => 'Fout: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Fatale fout bij lezen van database: ${erro}',
			'configuracoes.titulo' => 'Instellingen',
			'configuracoes.seletorIdiomaTitulo' => 'Taal van de app',
			'configuracoes.seletorIdiomaSubtitulo' => 'Wijzigt de taal van de interface, protocollen en nieuwe rapporten',
			'configuracoes.secaoIdentidadeTitulo' => 'Account en Cryptografische Identiteit',
			'configuracoes.rotuloContaOidc' => 'OIDC-account',
			'configuracoes.contaOidcNaoVinculada' => 'Niet gekoppeld (lokale modus)',
			'configuracoes.rotuloFingerprintChave' => 'ECDSA P-256-sleutel',
			'configuracoes.botaoGerenciarIdentidade' => 'OIDC-ACCOUNT KOPPELEN / BEWERKEN',
			'configuracoes.secaoGovernancaTitulo' => 'GOVERNANCE EN JURIDISCHE VOORWAARDEN',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Geaccepteerde versie: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Toestemming op: ${dataHora}',
			'configuracoes.termosPendente' => 'Nog niet geaccepteerd',
			'configuracoes.botaoConsultarTermos' => 'VOORWAARDEN EN PRIVACY BEKIJKEN',
			'configuracoes.secaoComunidadeTitulo' => 'ONDERSTEUNING, FEEDBACK EN COMMUNITY',
			'configuracoes.botaoFeedback' => 'PROBLEEM OF SUGGESTIE MELDEN',
			'configuracoes.botaoWhatsapp' => 'ARESTA-COMMUNITY OP WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'OFFICIEEL ARESTA CLIMB-PORTAAL',
			'configuracoes.feedback.tituloSheet' => 'Waar gaat je melding over?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protocol',
			'configuracoes.feedback.categoriaAplicativo' => 'App',
			'configuracoes.feedback.hintDescricao' => 'Beschrijf het probleem, de vraag of de suggestie...',
			'configuracoes.feedback.avisoOffline' => 'Offline opgeslagen en automatisch verzonden zodra er weer bereik is.',
			'configuracoes.feedback.botaoEnviar' => 'MELDING VERZENDEN',
			'configuracoes.feedback.sucessoEnvio' => 'Melding vastgelegd! Deze wordt verzonden zodra er verbinding is.',
			'configuracoes.feedback.navegar' => 'Navigeren',
			'configuracoes.feedback.desenhar' => 'Tekenen',
			'historico.titulo' => 'Geschiedenis',
			'historico.subtitulo' => 'Ingevulde onderhoudsregistraties',
			'historico.tooltipSincronizar' => 'Synchroniseren met de cloud',
			'historico.metricaLogsTotais' => 'TOTAAL LOGS',
			'historico.metricaUltimoLog' => 'LAATSTE LOG',
			'historico.abaManutencoes' => 'ONDERHOUD',
			'historico.abaMateriais' => 'MATERIALEN',
			'historico.vazioRelatorios' => 'Nog geen rapporten ingevuld.',
			'historico.vazioMateriais' => 'Nog geen materialen geregistreerd.',
			'historico.statusEmProgresso' => 'IN UITVOERING',
			'historico.statusGerado' => 'GEGENEREERD',
			'historico.acaoContinuar' => 'Verder invullen',
			'historico.acaoAbrirRelatorio' => 'Rapport openen',
			'historico.acaoEditar' => 'Bewerken',
			'historico.acaoDuplicar' => 'Kopie maken',
			'historico.acaoExcluir' => 'Verwijderen',
			'historico.dialogoDuplicando' => 'Kopie van rapport maken...',
			'historico.confirmarExclusaoTitulo' => 'Protocol verwijderen',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'Weet je zeker dat je "${titulo}" definitief wilt verwijderen?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Fout bij laden van sessie: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Fout bij maken van kopie: ${erro}',
			'historico.botaoCarregarMais' => 'MEER LADEN',
			'historico.tituloPadraoProtocolo' => 'Protocol',
			'identidade.contaOidcTitulo' => 'CRYPTOGRAFISCH IDENTITEITSACCOUNT (VERPLICHT)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Log in met je Google- of Apple-account om je technische identiteit te koppelen en je gedeelde Aresta Climb-profiel te laden.',
			'identidade.contaOidcDescricaoGoogle' => 'Log in met je Google-account om je technische identiteit te koppelen en je gedeelde Aresta Climb-profiel te laden.',
			'identidade.botaoContinuarGoogle' => 'Doorgaan met Google',
			'identidade.botaoContinuarApple' => 'Doorgaan met Apple',
			'identidade.botaoTrocarConta' => 'Wisselen',
			'identidade.botaoEscolherFoto' => 'Foto kiezen',
			'identidade.botaoUsarAvatarPadrao' => 'Standaardavatar gebruiken',
			'identidade.labelNomePublico' => 'OPENBARE WEERGAVENAAM (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'BIJV.: JORGEN / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Andere gebruikers zien deze openbare naam in ondertekende rapporten, topo\'s en opmerkingen binnen het Aresta Climb-ecosysteem.',
			'identidade.labelAssociacao' => 'KLIMCLUB / KLIMVERENIGING (OPTIONEEL)',
			'identidade.hintPesquisarClube' => 'Zoek federatie, vereniging of club...',
			'identidade.hintAssociacaoOutro' => 'BIJV.: NKBV',
			'identidade.opcaoNaoAssociado' => 'Geen lid',
			'identidade.opcaoOutroClube' => 'Overig',
			'identidade.segurancaHardwareTitulo' => 'HARDWAREBEVEILIGING',
			'identidade.segurancaHardwareDescricao' => 'Als je doorgaat, wordt er een ECDSA P-256-privésleutel gegenereerd in de versleutelde kluis van dit apparaat en gekoppeld aan je Google- of Apple-login (OpenPubkey). Je onderhoudswerkzaamheden worden digitaal ondertekend met verifieerbaar auteurschap.',
			'identidade.permissoesTitulo' => 'APPARAATMACHTIGINGEN',
			'identidade.permissaoCamera' => 'CAMERATOEGANG',
			'identidade.permissaoGps' => 'LOCATIE (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'SLEUTELS GENEREREN EN INLOGGEN',
			'identidade.erroProcessarAvatar' => 'De geselecteerde afbeelding kon niet worden verwerkt.',
			'identidade.erroNomeVazio' => 'Let op. De naam mag niet leeg zijn.',
			'identidade.erroAutenticacaoObrigatoria' => 'Log eerst in met Google of Apple voordat je doorgaat.',
			'identidade.erroLoginOidc' => 'Authenticatie kon niet worden voltooid. Probeer het opnieuw.',
			'identidade.erroSemConexaoOidc' => 'Geen internetverbinding. Maak verbinding om je account te koppelen.',
			'identidade.erroSemContaDispositivoOidc' => 'Geen Google-account gevonden op dit apparaat. Voeg een Google-account toe in de apparaatinstellingen en probeer het opnieuw.',
			'identidade.erroSalvarGenerico' => 'De identiteit kon niet worden opgeslagen. Probeer het opnieuw.',
			'identidade.exclusaoAgendada.titulo' => 'Account gepland voor verwijdering',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Je account van het Aresta-ecosysteem staat gepland voor definitieve verwijdering vanaf ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'Zolang de verwijdering is gepland, is het geauthenticeerde gebruik van Fixalog opgeschort. Je kunt de verwijdering nu annuleren om de normale toegang te herstellen of uitloggen — je lokale rapporten en ECDSA-cryptografische sleutels blijven intact op dit apparaat.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'VERWIJDERING ANNULEREN EN TERUG NAAR APP',
			'identidade.exclusaoAgendada.botaoSair' => 'UITLOGGEN',
			'identidade.exclusaoAgendada.cancelando' => 'VERWIJDERING ANNULEREN...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'Dit account is al definitief verwijderd en kan niet meer worden geheractiveerd. Log uit om op dit apparaat verder te gaan.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'Geen internetverbinding. Maak verbinding om het verwijderen van je account te annuleren.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'Je sessie is verlopen of ingetrokken. Log uit en opnieuw in om de verwijdering te annuleren.',
			'identidade.exclusaoAgendada.erroGenerico' => 'De verwijdering kon op dit moment niet worden geannuleerd. Probeer het over enkele ogenblikken opnieuw.',
			'navegacao.abaNovo' => 'Nieuw Protocol',
			'navegacao.abaHistorico' => 'Geschiedenis',
			'navegacao.abaConfig' => 'Instellingen',
			'protocolos.mantenedorIndependente' => 'ONAFHANKELIJK BEHAKER',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Goede dag, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Goede dag.',
			'protocolos.secaoNovoRegistro' => 'NIEUWE ONDERHOUDSREGISTRATIE',
			'protocolos.botaoIniciar' => 'STARTEN',
			'protocolos.tagPreventivo' => 'PREVENTIEF PROTOCOL',
			'protocolos.tagTecnico' => 'TECHNISCH PROTOCOL',
			'protocolos.tagRegistroLivre' => 'VRIJE REGISTRATIE',
			'protocolos.tagCatalogoInsumos' => 'MATERIAALCATALOGUS',
			'protocolos.cardInspecaoTitulo' => 'Visuele Inspectie van\nVaste Zekeringen',
			'protocolos.cardManutencaoTitulo' => 'Onderhoud van\nVaste Zekeringen',
			'protocolos.cardAberturaTitulo' => 'Route-opening',
			'protocolos.cardExpressoTitulo' => 'Snelle Registratie\n(Foto\'s + Locatie)',
			'protocolos.cardMaterialTitulo' => 'Registratie van\nMaterialen',
			'relatorios.tituloPadrao' => 'Technisch Rapport',
			'relatorios.assuntoEpub' => 'Fixalog Technisch Rapport (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Fixalog-rapport verzegelen',
			'relatorios.geracao.tituloConcluido' => 'Rapport gereed',
			'relatorios.geracao.tituloFalha' => 'Genereren mislukt',
			'relatorios.geracao.botaoVisualizar' => 'RAPPORT BEKIJKEN',
			'relatorios.geracao.statusIniciando' => 'Starten...',
			'relatorios.geracao.statusLendoDados' => 'Sessiegegevens lezen...',
			'relatorios.geracao.statusProcessandoMidias' => 'Media verwerken...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Foto\'s en video\'s comprimeren (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Video\'s transcoderen (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'PDF-documenten verwerken (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'EPUB 3-rapport opbouwen...',
			'relatorios.geracao.statusAssinandoXml' => 'Digitaal ondertekenen met XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'EPUB 3-container inpakken...',
			'relatorios.geracao.statusSucesso' => 'Rapport succesvol gegenereerd en ondertekend!',
			'relatorios.visualizador.tooltipCompartilhar' => 'Delen',
			'relatorios.visualizador.tooltipExportarEpub' => 'EPUB-bestand exporteren',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Extern openen',
			'relatorios.visualizador.botaoCompartilhar' => 'DELEN',
			'relatorios.visualizador.carregando' => 'Rapport laden...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'Het rapport kon niet worden geladen:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'Geen EPUB- of XHTML-bestandspad opgegeven voor weergave.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Fout bij delen van EPUB: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Fout bij openen in externe app: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Fout bij delen van weblink: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Rapport publiceren op Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'Geen internetverbinding',
			'relatorios.visualizador.uploadTituloFalha' => 'Het rapport kon niet worden gepubliceerd',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'Een internetverbinding is vereist om het rapport in de cloud te publiceren en de deellink te genereren. Het uploaden gaat automatisch op de achtergrond verder zodra er weer bereik is.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'De verificatie van het rapport op de server kon niet worden voltooid.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Rapportblokken verzenden (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Integriteit en media op de server verifiëren (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'VERZENDEN ANNULEREN',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'DOORGAAN OP ACHTERGROND',
			'relatorios.laudo.voltarPaginaAnterior' => 'Terug naar vorige pagina',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Beknopte versie)',
			'relatorios.laudo.avisoResumoImpresso' => 'Dit document is een afgedrukte weergave. Deze PDF is een managementsamenvatting om snel af te drukken. Het volledige deskundigenrapport met media in hoge resolutie, video\'s en digitale handtekening XML-DSig X.509 bevindt zich in het bijbehorende EPUB 3-bestand.',
			'relatorios.laudo.rotuloSessao' => 'SESSIE',
			'relatorios.laudo.rotuloUrlCanonica' => 'Canonieke URL',
			'relatorios.laudo.rotuloNome' => 'Naam',
			'relatorios.laudo.rotuloAssociacao' => 'Vereniging',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'BIJLAGE — CATALOGUS VAN VERWEZEN MATERIALEN',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Originele PDF downloaden / openen (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Pagina ${pagina} van ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Pagina ${pagina} van ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Je viewer ondersteunt geen videoweergave.',
			'relatorios.laudo.altFrameInspecao' => 'Inspectiebeeld',
			'relatorios.laudo.altQrCodeVideo' => 'QR-code van video',
			'relatorios.laudo.legendaQrCodeVideo' => 'Scan om de video van deze vaste zekering online te bekijken',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'QR-code van officieel rapport',
			'relatorios.laudo.navSumarioTitulo' => 'Inhoudsopgave',
			'relatorios.laudo.navSumarioCabecalho' => 'Navigatie-inhoudsopgave',
			'relatorios.laudo.navRelatorioVistoria' => 'Inspectierapport',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Materiaal: ${nome}',
			'termos.tituloTela' => 'Gebruiksvoorwaarden en Technische Audit',
			'termos.erroCarregar' => 'De lokale gebruiksvoorwaarden konden niet worden geladen. Probeer het opnieuw.',
			'termos.botaoTentarNovamente' => 'Opnieuw proberen',
			'termos.botaoLerPolitica' => 'Privacybeleid lezen',
			'termos.checkboxDeclaro' => 'Ik heb de Gebruiksvoorwaarden en het Privacybeleid gelezen en ga hiermee akkoord.',
			'termos.botaoAceitar' => 'Voorwaarden accepteren en doorgaan',
			'termos.politicaPrivacidadeTitulo' => 'Privacybeleid - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'STAP ${numero}',
			'wizard.botaoVoltarPasso' => 'TERUG NAAR DEZE STAP',
			'wizard.botaoConcluir' => 'AFRONDEN',
			'wizard.botaoSeguinte' => 'VOLGENDE',
			'wizard.botaoPular' => 'OVERSLAAN',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'LIJST AFRONDEN (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Vul alle verplichte velden in om door te gaan.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Vul alle verplichte velden van de vorige stap in om door te gaan.',
			'wizard.avisoCamposItemObrigatorios' => 'Vul de verplichte velden van dit item in.',
			'wizard.botaoAdicionarItem' => 'ITEM TOEVOEGEN',
			'wizard.botaoAdicionarOutro' => 'NOG EEN TOEVOEGEN',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('nl'))(n, one: 'Minimaal 1 item verplicht.', other: 'Minimaal ${n} items verplicht.', ), 
			'wizard.selecioneTipo' => 'SELECTEER TYPE',
			'wizard.botaoConfirmarItem' => 'ITEM BEVESTIGEN',
			'wizard.removerItemTitulo' => 'Item verwijderen?',
			'wizard.removerItemCorpo' => ({required Object item}) => '"${item}" verwijderen?',
			'wizard.hintTexto' => 'Typ hier...',
			'wizard.hintTextoArea' => 'Typ hier... (ondersteunt **vet**, *cursief*, # kop en lijsten)',
			'wizard.hintNumeros' => 'Alleen cijfers',
			'wizard.gpsDesativado' => 'Locatieservice uitgeschakeld.',
			'wizard.gpsCapturado' => 'COÖRDINATEN VASTGELEGD',
			'wizard.gpsCapturar' => 'GPS-POSITIE VASTLEGGEN',
			'wizard.midiaAdicionar' => 'MEDIA TOEVOEGEN',
			'wizard.midiaSubVazio' => 'Foto\'s, video\'s of PDF\'s',
			'wizard.midiaSubMais' => 'Nog een foto, video of PDF toevoegen',
			'wizard.midiaPdfAnexado' => 'PDF BIJGEVOEGD',
			'wizard.midiaVideoGravado' => 'VIDEO OPGENOMEN',
			'wizard.midiaFotoCapturada' => 'FOTO GEMAAKT',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('nl'))(n, one: '${nome} (1 pag.)', other: '${nome} (${n} pag.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Bijlage #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Media verwijderen',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('nl'))(n, one: 'MEDIA VERWERKEN...', other: '${n} MEDIABESTANDEN VERWERKEN...', ), 
			'wizard.midiaProcessandoSub' => 'Opslaan en integriteit berekenen op de achtergrond...',
			'wizard.midiaModalTitulo' => 'MEDIA TOEVOEGEN (FOTO, VIDEO OF PDF)',
			'wizard.midiaTirarFoto' => 'Foto maken met camera',
			'wizard.midiaGravarVideo' => 'Video opnemen met camera',
			'wizard.midiaEscolherGaleria' => 'Kiezen uit galerij',
			'wizard.midiaEscolherGaleriaSub' => 'Foto\'s en video\'s',
			'wizard.midiaSelecionarPdf' => 'PDF-bestand selecteren',
			'wizard.refMatVazioCatalogo' => 'Nog geen materialen geregistreerd in de catalogus.\nTik hieronder om een nieuw materiaal te registreren.',
			'wizard.refMatVazioBloco' => 'Geen materialen geregistreerd in Blok 1.\nGa terug en voeg eerst materialen toe.',
			'wizard.botaoCadastrarNovoMaterial' => 'NIEUW MATERIAAL REGISTREREN',
			'wizard.conclusaoTitulo' => 'PROTOCOL VOLTOOID',
			'wizard.conclusaoSubtitulo' => 'Alle gegevens zijn offline verzameld.\nDe registratie is klaar om te worden ondertekend en geëxporteerd.',
			'wizard.botaoGerarRelatorio' => 'RAPPORT GENEREREN',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Fout bij genereren van rapport: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Niet-ondersteund inhoudstype',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Niet-geïmplementeerd type: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Fixalog-rapport',
			'wizard.sufixoCopia' => 'Kopie',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Videofragment selecteren (max. ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'De video duurt ${duracao}. Selecteer een fragment van maximaal ${limite} seconden om op te nemen in het rapport:',
			'wizard.seletorVideo.botaoConfirmar' => 'Fragment bevestigen',
			_ => null,
		};
	}
}
