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
class TranslationsFr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fr>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsFr _root = this; // ignore: unused_field

	@override 
	TranslationsFr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$fr comum = _Translations$comum$fr._(_root);
	@override late final _Translations$configuracoes$fr configuracoes = _Translations$configuracoes$fr._(_root);
	@override late final _Translations$historico$fr historico = _Translations$historico$fr._(_root);
	@override late final _Translations$identidade$fr identidade = _Translations$identidade$fr._(_root);
	@override late final _Translations$navegacao$fr navegacao = _Translations$navegacao$fr._(_root);
	@override late final _Translations$protocolos$fr protocolos = _Translations$protocolos$fr._(_root);
	@override late final _Translations$relatorios$fr relatorios = _Translations$relatorios$fr._(_root);
	@override late final _Translations$termos$fr termos = _Translations$termos$fr._(_root);
	@override late final _Translations$wizard$fr wizard = _Translations$wizard$fr._(_root);
}

// Path: comum
class _Translations$comum$fr extends Translations$comum$pt_BR {
	_Translations$comum$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get sim => 'Oui';
	@override String get nao => 'Non';
	@override String get cancelar => 'Annuler';
	@override String get cancelarCaixaAlta => 'ANNULER';
	@override String get removerCaixaAlta => 'SUPPRIMER';
	@override String get fechar => 'Fermer';
	@override String get fecharCaixaAlta => 'FERMER';
	@override String get tentarNovamente => 'Réessayer';
	@override String erro({required Object detalhe}) => 'Erreur : ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'Erreur fatale lors de la lecture de la base de données : ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$fr extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Paramètres';
	@override String get seletorIdiomaTitulo => 'Langue de l\'Application';
	@override String get seletorIdiomaSubtitulo => 'Modifie la langue de l\'interface, des protocoles et des nouveaux rapports';
	@override String get secaoIdentidadeTitulo => 'Compte et Identité Cryptographique';
	@override String get rotuloContaOidc => 'Compte OIDC';
	@override String get contaOidcNaoVinculada => 'Non lié (mode local)';
	@override String get rotuloFingerprintChave => 'Clé ECDSA P-256';
	@override String get botaoGerenciarIdentidade => 'LIER / MODIFIER LE COMPTE OIDC';
	@override String get secaoGovernancaTitulo => 'GOUVERNANCE ET CONDITIONS LÉGALES';
	@override String termosVersaoAceita({required Object versao}) => 'Version acceptée : v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'Consentement le : ${dataHora}';
	@override String get termosPendente => 'Acceptation en attente';
	@override String get botaoConsultarTermos => 'CONSULTER CONDITIONS ET CONFIDENTIALITÉ';
	@override String get secaoComunidadeTitulo => 'SUPPORT, RETOURS ET COMMUNAUTÉ';
	@override String get botaoFeedback => 'SIGNALER UN PROBLÈME OU UNE SUGGESTION';
	@override String get botaoWhatsapp => 'COMMUNAUTÉ ARESTA SUR WHATSAPP';
	@override String get botaoPortalWeb => 'PORTAIL OFFICIEL ARESTA CLIMB';
	@override late final _Translations$configuracoes$feedback$fr feedback = _Translations$configuracoes$feedback$fr._(_root);
}

// Path: historico
class _Translations$historico$fr extends Translations$historico$pt_BR {
	_Translations$historico$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Historique';
	@override String get subtitulo => 'Enregistrements de maintenance remplis';
	@override String get tooltipSincronizar => 'Synchroniser avec le cloud';
	@override String get metricaLogsTotais => 'TOTAL DES LOGS';
	@override String get metricaUltimoLog => 'DERNIER LOG';
	@override String get abaManutencoes => 'MAINTENANCES';
	@override String get abaMateriais => 'MATÉRIELS';
	@override String get vazioRelatorios => 'Aucun rapport rempli.';
	@override String get vazioMateriais => 'Aucun matériel enregistré.';
	@override String get statusEmProgresso => 'EN COURS';
	@override String get statusGerado => 'GÉNÉRÉ';
	@override String get acaoContinuar => 'Continuer la saisie';
	@override String get acaoAbrirRelatorio => 'Ouvrir le Rapport';
	@override String get acaoEditar => 'Modifier';
	@override String get acaoDuplicar => 'Créer une copie';
	@override String get acaoExcluir => 'Supprimer';
	@override String get dialogoDuplicando => 'Création d\'une copie du rapport...';
	@override String get confirmarExclusaoTitulo => 'Supprimer le Protocole';
	@override String confirmarExclusaoCorpo({required Object titulo}) => 'Voulez-vous vraiment supprimer définitivement "${titulo}" ?';
	@override String erroCarregarSessao({required Object erro}) => 'Erreur lors du chargement de la session : ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'Erreur lors de la création de la copie : ${erro}';
	@override String get botaoCarregarMais => 'CHARGER PLUS';
	@override String get tituloPadraoProtocolo => 'Protocole';
}

// Path: identidade
class _Translations$identidade$fr extends Translations$identidade$pt_BR {
	_Translations$identidade$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'COMPTE D\'IDENTITÉ CRYPTOGRAPHIQUE (OBLIGATOIRE)';
	@override String get contaOidcDescricaoGoogleApple => 'Connectez-vous avec votre compte Google ou Apple pour lier votre identité d\'expertise et charger votre profil unifié Aresta Climb.';
	@override String get contaOidcDescricaoGoogle => 'Connectez-vous avec votre compte Google pour lier votre identité d\'expertise et charger votre profil unifié Aresta Climb.';
	@override String get botaoContinuarGoogle => 'Continuer avec Google';
	@override String get botaoContinuarApple => 'Continuer avec Apple';
	@override String get botaoTrocarConta => 'Changer';
	@override String get botaoEscolherFoto => 'Choisir une photo';
	@override String get botaoUsarAvatarPadrao => 'Utiliser l\'avatar par défaut';
	@override String get labelNomePublico => 'NOM D\'AFFICHAGE PUBLIC (ARESTA CLIMB & FIXALOG)';
	@override String get hintNomePublico => 'EX : JEAN / ALEX HONNOLD';
	@override String get avisoNomePublico => 'Les autres utilisateurs verront ce nom public sur les rapports signés, les topos et les commentaires de l\'écosystème Aresta Climb.';
	@override String get labelAssociacao => 'CLUB / ASSOCIATION D\'ESCALADE (OPTIONNEL)';
	@override String get hintPesquisarClube => 'Rechercher une fédération, une association ou un club...';
	@override String get hintAssociacaoOutro => 'EX : FFME / FFCAM';
	@override String get opcaoNaoAssociado => 'Non affilié';
	@override String get opcaoOutroClube => 'Autre';
	@override String get segurancaHardwareTitulo => 'SÉCURITÉ MATÉRIELLE';
	@override String get segurancaHardwareDescricao => 'En continuant, une clé privée ECDSA P-256 sera générée dans le coffre-fort chiffré de cet appareil et liée à votre connexion Google ou Apple (OpenPubkey). Vos opérations de maintenance seront signées numériquement avec un auteur vérifiable.';
	@override String get permissoesTitulo => 'AUTORISATIONS DE L\'APPAREIL';
	@override String get permissaoCamera => 'ACCÈS À L\'APPAREIL PHOTO';
	@override String get permissaoGps => 'LOCALISATION (GPS)';
	@override String get botaoGerarChavesEntrar => 'GÉNÉRER LES CLÉS ET ENTRER';
	@override String get erroProcessarAvatar => 'Impossible de traiter l\'image sélectionnée.';
	@override String get erroNomeVazio => 'Attention. Le nom ne peut pas être vide.';
	@override String get erroAutenticacaoObrigatoria => 'Authentifiez-vous avec Google ou Apple avant de continuer.';
	@override String get erroLoginOidc => 'Impossible de terminer l\'authentification. Veuillez réessayer.';
	@override String get erroSemConexaoOidc => 'Aucune connexion Internet. Connectez-vous pour lier votre compte.';
	@override String get erroSemContaDispositivoOidc => 'Aucun compte Google trouvé sur cet appareil. Ajoutez un compte Google dans les paramètres de l\'appareil et réessayez.';
	@override String get erroSalvarGenerico => 'Impossible d\'enregistrer l\'identité. Veuillez réessayer.';
	@override late final _Translations$identidade$exclusaoAgendada$fr exclusaoAgendada = _Translations$identidade$exclusaoAgendada$fr._(_root);
}

// Path: navegacao
class _Translations$navegacao$fr extends Translations$navegacao$pt_BR {
	_Translations$navegacao$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'Nouveau Protocole';
	@override String get abaHistorico => 'Historique';
	@override String get abaConfig => 'Paramètres';
}

// Path: protocolos
class _Translations$protocolos$fr extends Translations$protocolos$pt_BR {
	_Translations$protocolos$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'ÉQUIPEUR INDÉPENDANT';
	@override String saudacaoComNome({required Object nome}) => 'Bonne sortie, ${nome}.';
	@override String get saudacaoSemNome => 'Bonne sortie.';
	@override String get secaoNovoRegistro => 'NOUVEL ENREGISTREMENT DE MAINTENANCE';
	@override String get botaoIniciar => 'DÉMARRER';
	@override String get tagPreventivo => 'PROTOCOLE PRÉVENTIF';
	@override String get tagTecnico => 'PROTOCOLE TECHNIQUE';
	@override String get tagRegistroLivre => 'ENREGISTREMENT LIBRE';
	@override String get tagCatalogoInsumos => 'CATALOGUE DE MATÉRIEL';
	@override String get cardInspecaoTitulo => 'Inspection Visuelle\nd\'Ancrages Fixes';
	@override String get cardManutencaoTitulo => 'Maintenance\nd\'Ancrages Fixes';
	@override String get cardAberturaTitulo => 'Ouverture de Voie';
	@override String get cardExpressoTitulo => 'Journal Express\n(Photos + Lieu)';
	@override String get cardMaterialTitulo => 'Enregistrement\nde Matériel';
}

// Path: relatorios
class _Translations$relatorios$fr extends Translations$relatorios$pt_BR {
	_Translations$relatorios$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'Rapport Technique';
	@override String get assuntoEpub => 'Rapport Technique Fixalog (EPUB 3)';
	@override late final _Translations$relatorios$geracao$fr geracao = _Translations$relatorios$geracao$fr._(_root);
	@override late final _Translations$relatorios$visualizador$fr visualizador = _Translations$relatorios$visualizador$fr._(_root);
	@override late final _Translations$relatorios$laudo$fr laudo = _Translations$relatorios$laudo$fr._(_root);
}

// Path: termos
class _Translations$termos$fr extends Translations$termos$pt_BR {
	_Translations$termos$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'Conditions d\'Utilisation et Audit Technique';
	@override String get erroCarregar => 'Impossible de charger les conditions d\'utilisation locales. Veuillez réessayer.';
	@override String get botaoTentarNovamente => 'Réessayer';
	@override String get botaoLerPolitica => 'Lire la Politique de Confidentialité';
	@override String get checkboxDeclaro => 'J\'ai lu et j\'accepte les Conditions d\'Utilisation et la Politique de Confidentialité.';
	@override String get botaoAceitar => 'Accepter les Conditions et Continuer';
	@override String get politicaPrivacidadeTitulo => 'Politique de Confidentialité - Fixalog';
}

// Path: wizard
class _Translations$wizard$fr extends Translations$wizard$pt_BR {
	_Translations$wizard$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'ÉTAPE ${numero}';
	@override String get botaoVoltarPasso => 'REVENIR À CETTE ÉTAPE';
	@override String get botaoConcluir => 'TERMINER';
	@override String get botaoSeguinte => 'SUIVANT';
	@override String get botaoPular => 'PASSER';
	@override String botaoConcluirLista({required Object quantidade}) => 'TERMINER LA LISTE (${quantidade})';
	@override String get avisoCamposObrigatorios => 'Veuillez remplir tous les champs obligatoires pour continuer.';
	@override String get avisoPassoAnteriorObrigatorio => 'Veuillez remplir tous les champs obligatoires de l\'étape précédente pour continuer.';
	@override String get avisoCamposItemObrigatorios => 'Veuillez remplir les champs obligatoires de l\'élément.';
	@override String get botaoAdicionarItem => 'AJOUTER UN ÉLÉMENT';
	@override String get botaoAdicionarOutro => 'AJOUTER UN AUTRE';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'Minimum 1 élément obligatoire.',
		other: 'Minimum ${n} éléments obligatoires.',
	);
	@override String get selecioneTipo => 'SÉLECTIONNEZ LE TYPE';
	@override String get botaoConfirmarItem => 'CONFIRMER L\'ÉLÉMENT';
	@override String get removerItemTitulo => 'Supprimer l\'élément ?';
	@override String removerItemCorpo({required Object item}) => 'Supprimer "${item}" ?';
	@override String get hintTexto => 'Saisissez ici...';
	@override String get hintTextoArea => 'Saisissez ici... (prend en charge **gras**, *italique*, # titre et listes)';
	@override String get hintNumeros => 'Chiffres uniquement';
	@override String get gpsDesativado => 'Service de localisation désactivé.';
	@override String get gpsCapturado => 'COORDONNÉES CAPTURÉES';
	@override String get gpsCapturar => 'CAPTURER LA POSITION GPS';
	@override String get midiaAdicionar => 'AJOUTER UN MÉDIA';
	@override String get midiaSubVazio => 'Photos, vidéos ou PDF';
	@override String get midiaSubMais => 'Ajouter une autre photo, vidéo ou PDF';
	@override String get midiaPdfAnexado => 'PDF JOINT';
	@override String get midiaVideoGravado => 'VIDÉO ENREGISTRÉE';
	@override String get midiaFotoCapturada => 'PHOTO CAPTURÉE';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: '${nome} (1 p.)',
		other: '${nome} (${n} p.)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Pièce jointe #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'Supprimer le média';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n,
		one: 'TRAITEMENT DU MÉDIA...',
		other: 'TRAITEMENT DE ${n} MÉDIAS...',
	);
	@override String get midiaProcessandoSub => 'Enregistrement et calcul d\'intégrité en arrière-plan...';
	@override String get midiaModalTitulo => 'AJOUTER UN MÉDIA (PHOTO, VIDÉO OU PDF)';
	@override String get midiaTirarFoto => 'Prendre une Photo';
	@override String get midiaGravarVideo => 'Enregistrer une Vidéo';
	@override String get midiaEscolherGaleria => 'Choisir dans la Galerie';
	@override String get midiaEscolherGaleriaSub => 'Photos et vidéos';
	@override String get midiaSelecionarPdf => 'Sélectionner un Fichier PDF';
	@override String get refMatVazioCatalogo => 'Aucun matériel enregistré dans le catalogue.\nAppuyez ci-dessous pour enregistrer un nouveau matériel.';
	@override String get refMatVazioBloco => 'Aucun matériel enregistré dans le Bloc 1.\nRevenez en arrière et ajoutez d\'abord le matériel.';
	@override String get botaoCadastrarNovoMaterial => 'ENREGISTRER UN NOUVEAU MATÉRIEL';
	@override String get conclusaoTitulo => 'PROTOCOLE TERMINÉ';
	@override String get conclusaoSubtitulo => 'Toutes les données ont été collectées hors ligne.\nL\'enregistrement est prêt à être signé et exporté.';
	@override String get botaoGerarRelatorio => 'GÉNÉRER LE RAPPORT';
	@override String erroGerarRelatorio({required Object erro}) => 'Erreur lors de la génération du rapport : ${erro}';
	@override String get tipoConteudoNaoSuportado => 'Type de contenu non pris en charge';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'Type non implémenté : ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Rapport Fixalog';
	@override String get sufixoCopia => 'Copie';
	@override late final _Translations$wizard$seletorVideo$fr seletorVideo = _Translations$wizard$seletorVideo$fr._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$fr extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'Sur quoi porte votre signalement ?';
	@override String get categoriaProtocolo => 'Protocole';
	@override String get categoriaAplicativo => 'Application';
	@override String get hintDescricao => 'Décrivez le problème, la question ou la suggestion...';
	@override String get avisoOffline => 'Enregistré hors ligne et envoyé automatiquement dès le retour du réseau.';
	@override String get botaoEnviar => 'ENVOYER LE SIGNALEMENT';
	@override String get sucessoEnvio => 'Signalement enregistré ! Il sera envoyé dès la reconnexion.';
	@override String get navegar => 'Naviguer';
	@override String get desenhar => 'Dessiner';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$fr extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Compte programmé pour suppression';
	@override String subtitulo({required Object dataHora}) => 'Votre compte de l\'écosystème Aresta est programmé pour une suppression définitive à partir du ${dataHora}.';
	@override String get resumoImpacto => 'Tant que la suppression est programmée, l\'accès authentifié à Fixalog est suspendu. Vous pouvez annuler la suppression maintenant pour retrouver votre accès ou vous déconnecter — vos rapports locaux et clés cryptographiques ECDSA restent intacts sur cet appareil.';
	@override String get botaoCancelar => 'ANNULER LA SUPPRESSION ET REVENIR À L\'APP';
	@override String get botaoSair => 'SE DÉCONNECTER';
	@override String get cancelando => 'ANNULATION DE LA SUPPRESSION...';
	@override String get contaJaExcluida => 'Ce compte a déjà été supprimé définitivement et ne peut plus être réactivé. Déconnectez-vous pour continuer sur cet appareil.';
	@override String get erroSemConexao => 'Aucune connexion Internet. Connectez-vous pour annuler la suppression du compte.';
	@override String get erroSessaoExpirada => 'Votre session a expiré ou a été révoquée. Déconnectez-vous et reconnectez-vous pour annuler la suppression.';
	@override String get erroGenerico => 'Impossible d\'annuler la suppression pour le moment. Veuillez réessayer dans un instant.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$fr extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Scellement du Rapport Fixalog';
	@override String get tituloConcluido => 'Rapport Prêt';
	@override String get tituloFalha => 'Échec de la Génération';
	@override String get botaoVisualizar => 'AFFICHER LE RAPPORT';
	@override String get statusIniciando => 'Initialisation...';
	@override String get statusLendoDados => 'Lecture des données de la session...';
	@override String get statusProcessandoMidias => 'Traitement des médias...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'Compression des photos et vidéos (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Transcodage des vidéos (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'Traitement des documents PDF (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'Construction du rapport EPUB 3...';
	@override String get statusAssinandoXml => 'Signature numérique avec XML-DSig...';
	@override String get statusEmpacotandoEpub => 'Empaquetage du conteneur EPUB 3...';
	@override String get statusSucesso => 'Rapport généré et signé avec succès !';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$fr extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'Partager';
	@override String get tooltipExportarEpub => 'Exporter le fichier EPUB';
	@override String get tooltipAbrirExterno => 'Ouvrir en Externe';
	@override String get botaoCompartilhar => 'PARTAGER';
	@override String get carregando => 'Chargement du rapport...';
	@override String erroCarregar({required Object erro}) => 'Impossible de charger le rapport :\n${erro}';
	@override String get erroSemCaminho => 'Aucun chemin de fichier EPUB ou XHTML indiqué pour l\'affichage.';
	@override String erroCompartilharEpub({required Object erro}) => 'Erreur lors du partage de l\'EPUB : ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'Erreur lors de l\'ouverture dans une application externe : ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Erreur lors du partage du lien web : ${erro}';
	@override String get uploadTituloPublicando => 'Publication du rapport sur Fixalog';
	@override String get uploadTituloSemInternet => 'Aucune connexion Internet';
	@override String get uploadTituloFalha => 'Impossible de publier le rapport';
	@override String get uploadDescricaoSemInternet => 'Une connexion Internet est nécessaire pour publier le rapport dans le cloud et générer le lien de partage. L\'envoi reprendra automatiquement en arrière-plan dès le retour du réseau.';
	@override String get uploadErroVerificacaoPadrao => 'Impossible de terminer la vérification du rapport sur le serveur.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Envoi des blocs du rapport (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Vérification de l\'intégrité et des médias sur le serveur (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'ANNULER L\'ENVOI';
	@override String get uploadBotaoContinuarSegundoPlano => 'CONTINUER EN ARRIÈRE-PLAN';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$fr extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'Revenir à la page précédente';
	@override String get versaoResumidaSufixo => ' (Version Abrégée)';
	@override String get avisoResumoImpresso => 'Ce document est une représentation imprimée. Ce PDF est un résumé exécutif pour impression rapide. Le rapport d\'expertise complet avec médias haute résolution, vidéos et signature numérique XML-DSig X.509 se trouve dans le fichier EPUB 3 correspondant.';
	@override String get rotuloSessao => 'SESSION';
	@override String get rotuloUrlCanonica => 'URL Canonique';
	@override String get rotuloNome => 'Nom';
	@override String get rotuloAssociacao => 'Association';
	@override String get secaoAnexoCatalogoTitulo => 'ANNEXE — CATALOGUE DES MATÉRIELS RÉFÉRENCÉS';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'Télécharger / Ouvrir le PDF Original (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Page ${pagina} sur ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'Page ${pagina} de ${nome}';
	@override String get videoNaoSuportado => 'Votre lecteur ne prend pas en charge la lecture vidéo.';
	@override String get altFrameInspecao => 'Image de l\'inspection';
	@override String get altQrCodeVideo => 'Code QR de la Vidéo';
	@override String get legendaQrCodeVideo => 'Scannez pour regarder la vidéo de cet ancrage en ligne';
	@override String get altQrCodeRelatorioOficial => 'Code QR du Rapport Officiel';
	@override String get navSumarioTitulo => 'Sommaire';
	@override String get navSumarioCabecalho => 'Sommaire de Navigation';
	@override String get navRelatorioVistoria => 'Rapport d\'Inspection';
	@override String navItemMaterial({required Object nome}) => 'Matériel : ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$fr extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$fr._(TranslationsFr root) : this._root = root, super.internal(root);

	final TranslationsFr _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'Sélectionner un extrait vidéo (max. ${limite}s)';
	@override String descricao({required Object duracao, required Object limite}) => 'La vidéo dure ${duracao}. Sélectionnez un extrait de ${limite} secondes maximum à inclure dans le rapport :';
	@override String get botaoConfirmar => 'Confirmer l\'extrait';
}

/// The flat map containing all translations for locale <fr>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Oui',
			'comum.nao' => 'Non',
			'comum.cancelar' => 'Annuler',
			'comum.cancelarCaixaAlta' => 'ANNULER',
			'comum.removerCaixaAlta' => 'SUPPRIMER',
			'comum.fechar' => 'Fermer',
			'comum.fecharCaixaAlta' => 'FERMER',
			'comum.tentarNovamente' => 'Réessayer',
			'comum.erro' => ({required Object detalhe}) => 'Erreur : ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Erreur fatale lors de la lecture de la base de données : ${erro}',
			'configuracoes.titulo' => 'Paramètres',
			'configuracoes.seletorIdiomaTitulo' => 'Langue de l\'Application',
			'configuracoes.seletorIdiomaSubtitulo' => 'Modifie la langue de l\'interface, des protocoles et des nouveaux rapports',
			'configuracoes.secaoIdentidadeTitulo' => 'Compte et Identité Cryptographique',
			'configuracoes.rotuloContaOidc' => 'Compte OIDC',
			'configuracoes.contaOidcNaoVinculada' => 'Non lié (mode local)',
			'configuracoes.rotuloFingerprintChave' => 'Clé ECDSA P-256',
			'configuracoes.botaoGerenciarIdentidade' => 'LIER / MODIFIER LE COMPTE OIDC',
			'configuracoes.secaoGovernancaTitulo' => 'GOUVERNANCE ET CONDITIONS LÉGALES',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Version acceptée : v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Consentement le : ${dataHora}',
			'configuracoes.termosPendente' => 'Acceptation en attente',
			'configuracoes.botaoConsultarTermos' => 'CONSULTER CONDITIONS ET CONFIDENTIALITÉ',
			'configuracoes.secaoComunidadeTitulo' => 'SUPPORT, RETOURS ET COMMUNAUTÉ',
			'configuracoes.botaoFeedback' => 'SIGNALER UN PROBLÈME OU UNE SUGGESTION',
			'configuracoes.botaoWhatsapp' => 'COMMUNAUTÉ ARESTA SUR WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'PORTAIL OFFICIEL ARESTA CLIMB',
			'configuracoes.feedback.tituloSheet' => 'Sur quoi porte votre signalement ?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protocole',
			'configuracoes.feedback.categoriaAplicativo' => 'Application',
			'configuracoes.feedback.hintDescricao' => 'Décrivez le problème, la question ou la suggestion...',
			'configuracoes.feedback.avisoOffline' => 'Enregistré hors ligne et envoyé automatiquement dès le retour du réseau.',
			'configuracoes.feedback.botaoEnviar' => 'ENVOYER LE SIGNALEMENT',
			'configuracoes.feedback.sucessoEnvio' => 'Signalement enregistré ! Il sera envoyé dès la reconnexion.',
			'configuracoes.feedback.navegar' => 'Naviguer',
			'configuracoes.feedback.desenhar' => 'Dessiner',
			'historico.titulo' => 'Historique',
			'historico.subtitulo' => 'Enregistrements de maintenance remplis',
			'historico.tooltipSincronizar' => 'Synchroniser avec le cloud',
			'historico.metricaLogsTotais' => 'TOTAL DES LOGS',
			'historico.metricaUltimoLog' => 'DERNIER LOG',
			'historico.abaManutencoes' => 'MAINTENANCES',
			'historico.abaMateriais' => 'MATÉRIELS',
			'historico.vazioRelatorios' => 'Aucun rapport rempli.',
			'historico.vazioMateriais' => 'Aucun matériel enregistré.',
			'historico.statusEmProgresso' => 'EN COURS',
			'historico.statusGerado' => 'GÉNÉRÉ',
			'historico.acaoContinuar' => 'Continuer la saisie',
			'historico.acaoAbrirRelatorio' => 'Ouvrir le Rapport',
			'historico.acaoEditar' => 'Modifier',
			'historico.acaoDuplicar' => 'Créer une copie',
			'historico.acaoExcluir' => 'Supprimer',
			'historico.dialogoDuplicando' => 'Création d\'une copie du rapport...',
			'historico.confirmarExclusaoTitulo' => 'Supprimer le Protocole',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'Voulez-vous vraiment supprimer définitivement "${titulo}" ?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Erreur lors du chargement de la session : ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Erreur lors de la création de la copie : ${erro}',
			'historico.botaoCarregarMais' => 'CHARGER PLUS',
			'historico.tituloPadraoProtocolo' => 'Protocole',
			'identidade.contaOidcTitulo' => 'COMPTE D\'IDENTITÉ CRYPTOGRAPHIQUE (OBLIGATOIRE)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Connectez-vous avec votre compte Google ou Apple pour lier votre identité d\'expertise et charger votre profil unifié Aresta Climb.',
			'identidade.contaOidcDescricaoGoogle' => 'Connectez-vous avec votre compte Google pour lier votre identité d\'expertise et charger votre profil unifié Aresta Climb.',
			'identidade.botaoContinuarGoogle' => 'Continuer avec Google',
			'identidade.botaoContinuarApple' => 'Continuer avec Apple',
			'identidade.botaoTrocarConta' => 'Changer',
			'identidade.botaoEscolherFoto' => 'Choisir une photo',
			'identidade.botaoUsarAvatarPadrao' => 'Utiliser l\'avatar par défaut',
			'identidade.labelNomePublico' => 'NOM D\'AFFICHAGE PUBLIC (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'EX : JEAN / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Les autres utilisateurs verront ce nom public sur les rapports signés, les topos et les commentaires de l\'écosystème Aresta Climb.',
			'identidade.labelAssociacao' => 'CLUB / ASSOCIATION D\'ESCALADE (OPTIONNEL)',
			'identidade.hintPesquisarClube' => 'Rechercher une fédération, une association ou un club...',
			'identidade.hintAssociacaoOutro' => 'EX : FFME / FFCAM',
			'identidade.opcaoNaoAssociado' => 'Non affilié',
			'identidade.opcaoOutroClube' => 'Autre',
			'identidade.segurancaHardwareTitulo' => 'SÉCURITÉ MATÉRIELLE',
			'identidade.segurancaHardwareDescricao' => 'En continuant, une clé privée ECDSA P-256 sera générée dans le coffre-fort chiffré de cet appareil et liée à votre connexion Google ou Apple (OpenPubkey). Vos opérations de maintenance seront signées numériquement avec un auteur vérifiable.',
			'identidade.permissoesTitulo' => 'AUTORISATIONS DE L\'APPAREIL',
			'identidade.permissaoCamera' => 'ACCÈS À L\'APPAREIL PHOTO',
			'identidade.permissaoGps' => 'LOCALISATION (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'GÉNÉRER LES CLÉS ET ENTRER',
			'identidade.erroProcessarAvatar' => 'Impossible de traiter l\'image sélectionnée.',
			'identidade.erroNomeVazio' => 'Attention. Le nom ne peut pas être vide.',
			'identidade.erroAutenticacaoObrigatoria' => 'Authentifiez-vous avec Google ou Apple avant de continuer.',
			'identidade.erroLoginOidc' => 'Impossible de terminer l\'authentification. Veuillez réessayer.',
			'identidade.erroSemConexaoOidc' => 'Aucune connexion Internet. Connectez-vous pour lier votre compte.',
			'identidade.erroSemContaDispositivoOidc' => 'Aucun compte Google trouvé sur cet appareil. Ajoutez un compte Google dans les paramètres de l\'appareil et réessayez.',
			'identidade.erroSalvarGenerico' => 'Impossible d\'enregistrer l\'identité. Veuillez réessayer.',
			'identidade.exclusaoAgendada.titulo' => 'Compte programmé pour suppression',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Votre compte de l\'écosystème Aresta est programmé pour une suppression définitive à partir du ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'Tant que la suppression est programmée, l\'accès authentifié à Fixalog est suspendu. Vous pouvez annuler la suppression maintenant pour retrouver votre accès ou vous déconnecter — vos rapports locaux et clés cryptographiques ECDSA restent intacts sur cet appareil.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'ANNULER LA SUPPRESSION ET REVENIR À L\'APP',
			'identidade.exclusaoAgendada.botaoSair' => 'SE DÉCONNECTER',
			'identidade.exclusaoAgendada.cancelando' => 'ANNULATION DE LA SUPPRESSION...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'Ce compte a déjà été supprimé définitivement et ne peut plus être réactivé. Déconnectez-vous pour continuer sur cet appareil.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'Aucune connexion Internet. Connectez-vous pour annuler la suppression du compte.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'Votre session a expiré ou a été révoquée. Déconnectez-vous et reconnectez-vous pour annuler la suppression.',
			'identidade.exclusaoAgendada.erroGenerico' => 'Impossible d\'annuler la suppression pour le moment. Veuillez réessayer dans un instant.',
			'navegacao.abaNovo' => 'Nouveau Protocole',
			'navegacao.abaHistorico' => 'Historique',
			'navegacao.abaConfig' => 'Paramètres',
			'protocolos.mantenedorIndependente' => 'ÉQUIPEUR INDÉPENDANT',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Bonne sortie, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Bonne sortie.',
			'protocolos.secaoNovoRegistro' => 'NOUVEL ENREGISTREMENT DE MAINTENANCE',
			'protocolos.botaoIniciar' => 'DÉMARRER',
			'protocolos.tagPreventivo' => 'PROTOCOLE PRÉVENTIF',
			'protocolos.tagTecnico' => 'PROTOCOLE TECHNIQUE',
			'protocolos.tagRegistroLivre' => 'ENREGISTREMENT LIBRE',
			'protocolos.tagCatalogoInsumos' => 'CATALOGUE DE MATÉRIEL',
			'protocolos.cardInspecaoTitulo' => 'Inspection Visuelle\nd\'Ancrages Fixes',
			'protocolos.cardManutencaoTitulo' => 'Maintenance\nd\'Ancrages Fixes',
			'protocolos.cardAberturaTitulo' => 'Ouverture de Voie',
			'protocolos.cardExpressoTitulo' => 'Journal Express\n(Photos + Lieu)',
			'protocolos.cardMaterialTitulo' => 'Enregistrement\nde Matériel',
			'relatorios.tituloPadrao' => 'Rapport Technique',
			'relatorios.assuntoEpub' => 'Rapport Technique Fixalog (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Scellement du Rapport Fixalog',
			'relatorios.geracao.tituloConcluido' => 'Rapport Prêt',
			'relatorios.geracao.tituloFalha' => 'Échec de la Génération',
			'relatorios.geracao.botaoVisualizar' => 'AFFICHER LE RAPPORT',
			'relatorios.geracao.statusIniciando' => 'Initialisation...',
			'relatorios.geracao.statusLendoDados' => 'Lecture des données de la session...',
			'relatorios.geracao.statusProcessandoMidias' => 'Traitement des médias...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Compression des photos et vidéos (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Transcodage des vidéos (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'Traitement des documents PDF (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'Construction du rapport EPUB 3...',
			'relatorios.geracao.statusAssinandoXml' => 'Signature numérique avec XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'Empaquetage du conteneur EPUB 3...',
			'relatorios.geracao.statusSucesso' => 'Rapport généré et signé avec succès !',
			'relatorios.visualizador.tooltipCompartilhar' => 'Partager',
			'relatorios.visualizador.tooltipExportarEpub' => 'Exporter le fichier EPUB',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Ouvrir en Externe',
			'relatorios.visualizador.botaoCompartilhar' => 'PARTAGER',
			'relatorios.visualizador.carregando' => 'Chargement du rapport...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'Impossible de charger le rapport :\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'Aucun chemin de fichier EPUB ou XHTML indiqué pour l\'affichage.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Erreur lors du partage de l\'EPUB : ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Erreur lors de l\'ouverture dans une application externe : ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Erreur lors du partage du lien web : ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Publication du rapport sur Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'Aucune connexion Internet',
			'relatorios.visualizador.uploadTituloFalha' => 'Impossible de publier le rapport',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'Une connexion Internet est nécessaire pour publier le rapport dans le cloud et générer le lien de partage. L\'envoi reprendra automatiquement en arrière-plan dès le retour du réseau.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'Impossible de terminer la vérification du rapport sur le serveur.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Envoi des blocs du rapport (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Vérification de l\'intégrité et des médias sur le serveur (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'ANNULER L\'ENVOI',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'CONTINUER EN ARRIÈRE-PLAN',
			'relatorios.laudo.voltarPaginaAnterior' => 'Revenir à la page précédente',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Version Abrégée)',
			'relatorios.laudo.avisoResumoImpresso' => 'Ce document est une représentation imprimée. Ce PDF est un résumé exécutif pour impression rapide. Le rapport d\'expertise complet avec médias haute résolution, vidéos et signature numérique XML-DSig X.509 se trouve dans le fichier EPUB 3 correspondant.',
			'relatorios.laudo.rotuloSessao' => 'SESSION',
			'relatorios.laudo.rotuloUrlCanonica' => 'URL Canonique',
			'relatorios.laudo.rotuloNome' => 'Nom',
			'relatorios.laudo.rotuloAssociacao' => 'Association',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'ANNEXE — CATALOGUE DES MATÉRIELS RÉFÉRENCÉS',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Télécharger / Ouvrir le PDF Original (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Page ${pagina} sur ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Page ${pagina} de ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Votre lecteur ne prend pas en charge la lecture vidéo.',
			'relatorios.laudo.altFrameInspecao' => 'Image de l\'inspection',
			'relatorios.laudo.altQrCodeVideo' => 'Code QR de la Vidéo',
			'relatorios.laudo.legendaQrCodeVideo' => 'Scannez pour regarder la vidéo de cet ancrage en ligne',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'Code QR du Rapport Officiel',
			'relatorios.laudo.navSumarioTitulo' => 'Sommaire',
			'relatorios.laudo.navSumarioCabecalho' => 'Sommaire de Navigation',
			'relatorios.laudo.navRelatorioVistoria' => 'Rapport d\'Inspection',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Matériel : ${nome}',
			'termos.tituloTela' => 'Conditions d\'Utilisation et Audit Technique',
			'termos.erroCarregar' => 'Impossible de charger les conditions d\'utilisation locales. Veuillez réessayer.',
			'termos.botaoTentarNovamente' => 'Réessayer',
			'termos.botaoLerPolitica' => 'Lire la Politique de Confidentialité',
			'termos.checkboxDeclaro' => 'J\'ai lu et j\'accepte les Conditions d\'Utilisation et la Politique de Confidentialité.',
			'termos.botaoAceitar' => 'Accepter les Conditions et Continuer',
			'termos.politicaPrivacidadeTitulo' => 'Politique de Confidentialité - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'ÉTAPE ${numero}',
			'wizard.botaoVoltarPasso' => 'REVENIR À CETTE ÉTAPE',
			'wizard.botaoConcluir' => 'TERMINER',
			'wizard.botaoSeguinte' => 'SUIVANT',
			'wizard.botaoPular' => 'PASSER',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'TERMINER LA LISTE (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Veuillez remplir tous les champs obligatoires pour continuer.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Veuillez remplir tous les champs obligatoires de l\'étape précédente pour continuer.',
			'wizard.avisoCamposItemObrigatorios' => 'Veuillez remplir les champs obligatoires de l\'élément.',
			'wizard.botaoAdicionarItem' => 'AJOUTER UN ÉLÉMENT',
			'wizard.botaoAdicionarOutro' => 'AJOUTER UN AUTRE',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'Minimum 1 élément obligatoire.', other: 'Minimum ${n} éléments obligatoires.', ), 
			'wizard.selecioneTipo' => 'SÉLECTIONNEZ LE TYPE',
			'wizard.botaoConfirmarItem' => 'CONFIRMER L\'ÉLÉMENT',
			'wizard.removerItemTitulo' => 'Supprimer l\'élément ?',
			'wizard.removerItemCorpo' => ({required Object item}) => 'Supprimer "${item}" ?',
			'wizard.hintTexto' => 'Saisissez ici...',
			'wizard.hintTextoArea' => 'Saisissez ici... (prend en charge **gras**, *italique*, # titre et listes)',
			'wizard.hintNumeros' => 'Chiffres uniquement',
			'wizard.gpsDesativado' => 'Service de localisation désactivé.',
			'wizard.gpsCapturado' => 'COORDONNÉES CAPTURÉES',
			'wizard.gpsCapturar' => 'CAPTURER LA POSITION GPS',
			'wizard.midiaAdicionar' => 'AJOUTER UN MÉDIA',
			'wizard.midiaSubVazio' => 'Photos, vidéos ou PDF',
			'wizard.midiaSubMais' => 'Ajouter une autre photo, vidéo ou PDF',
			'wizard.midiaPdfAnexado' => 'PDF JOINT',
			'wizard.midiaVideoGravado' => 'VIDÉO ENREGISTRÉE',
			'wizard.midiaFotoCapturada' => 'PHOTO CAPTURÉE',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: '${nome} (1 p.)', other: '${nome} (${n} p.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Pièce jointe #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Supprimer le média',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('fr'))(n, one: 'TRAITEMENT DU MÉDIA...', other: 'TRAITEMENT DE ${n} MÉDIAS...', ), 
			'wizard.midiaProcessandoSub' => 'Enregistrement et calcul d\'intégrité en arrière-plan...',
			'wizard.midiaModalTitulo' => 'AJOUTER UN MÉDIA (PHOTO, VIDÉO OU PDF)',
			'wizard.midiaTirarFoto' => 'Prendre une Photo',
			'wizard.midiaGravarVideo' => 'Enregistrer une Vidéo',
			'wizard.midiaEscolherGaleria' => 'Choisir dans la Galerie',
			'wizard.midiaEscolherGaleriaSub' => 'Photos et vidéos',
			'wizard.midiaSelecionarPdf' => 'Sélectionner un Fichier PDF',
			'wizard.refMatVazioCatalogo' => 'Aucun matériel enregistré dans le catalogue.\nAppuyez ci-dessous pour enregistrer un nouveau matériel.',
			'wizard.refMatVazioBloco' => 'Aucun matériel enregistré dans le Bloc 1.\nRevenez en arrière et ajoutez d\'abord le matériel.',
			'wizard.botaoCadastrarNovoMaterial' => 'ENREGISTRER UN NOUVEAU MATÉRIEL',
			'wizard.conclusaoTitulo' => 'PROTOCOLE TERMINÉ',
			'wizard.conclusaoSubtitulo' => 'Toutes les données ont été collectées hors ligne.\nL\'enregistrement est prêt à être signé et exporté.',
			'wizard.botaoGerarRelatorio' => 'GÉNÉRER LE RAPPORT',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Erreur lors de la génération du rapport : ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Type de contenu non pris en charge',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Type non implémenté : ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Rapport Fixalog',
			'wizard.sufixoCopia' => 'Copie',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Sélectionner un extrait vidéo (max. ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'La vidéo dure ${duracao}. Sélectionnez un extrait de ${limite} secondes maximum à inclure dans le rapport :',
			'wizard.seletorVideo.botaoConfirmar' => 'Confirmer l\'extrait',
			_ => null,
		};
	}
}
