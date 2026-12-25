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
class TranslationsEs extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$es comum = _Translations$comum$es._(_root);
	@override late final _Translations$configuracoes$es configuracoes = _Translations$configuracoes$es._(_root);
	@override late final _Translations$historico$es historico = _Translations$historico$es._(_root);
	@override late final _Translations$identidade$es identidade = _Translations$identidade$es._(_root);
	@override late final _Translations$navegacao$es navegacao = _Translations$navegacao$es._(_root);
	@override late final _Translations$protocolos$es protocolos = _Translations$protocolos$es._(_root);
	@override late final _Translations$relatorios$es relatorios = _Translations$relatorios$es._(_root);
	@override late final _Translations$termos$es termos = _Translations$termos$es._(_root);
	@override late final _Translations$wizard$es wizard = _Translations$wizard$es._(_root);
}

// Path: comum
class _Translations$comum$es extends Translations$comum$pt_BR {
	_Translations$comum$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get sim => 'Sí';
	@override String get nao => 'No';
	@override String get cancelar => 'Cancelar';
	@override String get cancelarCaixaAlta => 'CANCELAR';
	@override String get removerCaixaAlta => 'ELIMINAR';
	@override String get fechar => 'Cerrar';
	@override String get fecharCaixaAlta => 'CERRAR';
	@override String get tentarNovamente => 'Intentar de nuevo';
	@override String erro({required Object detalhe}) => 'Error: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'Error fatal al leer la base de datos: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$es extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Ajustes';
	@override String get seletorIdiomaTitulo => 'Idioma de la Aplicación';
	@override String get seletorIdiomaSubtitulo => 'Cambia el idioma de la interfaz, protocolos y nuevos informes';
	@override String get secaoIdentidadeTitulo => 'Cuenta e Identidad Criptográfica';
	@override String get rotuloContaOidc => 'Cuenta OIDC';
	@override String get contaOidcNaoVinculada => 'No vinculada (modo local)';
	@override String get rotuloFingerprintChave => 'Clave ECDSA P-256';
	@override String get botaoGerenciarIdentidade => 'VINCULAR / EDITAR CUENTA OIDC';
	@override String get secaoGovernancaTitulo => 'GOBERNANZA Y TÉRMINOS LEGALES';
	@override String termosVersaoAceita({required Object versao}) => 'Versión aceptada: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'Consentimiento el: ${dataHora}';
	@override String get termosPendente => 'Aceptación pendiente';
	@override String get botaoConsultarTermos => 'CONSULTAR TÉRMINOS Y PRIVACIDAD';
	@override String get secaoComunidadeTitulo => 'SOPORTE, FEEDBACK Y COMUNIDAD';
	@override String get botaoFeedback => 'REPORTAR PROBLEMA O SUGERENCIA';
	@override String get botaoWhatsapp => 'COMUNIDAD ARESTA EN WHATSAPP';
	@override String get botaoPortalWeb => 'PORTAL OFICIAL ARESTA CLIMB';
	@override late final _Translations$configuracoes$feedback$es feedback = _Translations$configuracoes$feedback$es._(_root);
}

// Path: historico
class _Translations$historico$es extends Translations$historico$pt_BR {
	_Translations$historico$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Historial';
	@override String get subtitulo => 'Registros de mantenimiento completados';
	@override String get tooltipSincronizar => 'Sincronizar con la nube';
	@override String get metricaLogsTotais => 'LOGS TOTALES';
	@override String get metricaUltimoLog => 'ÚLTIMO LOG';
	@override String get abaManutencoes => 'MANTENIMIENTOS';
	@override String get abaMateriais => 'MATERIALES';
	@override String get vazioRelatorios => 'Ningún informe completado.';
	@override String get vazioMateriais => 'Ningún material registrado.';
	@override String get statusEmProgresso => 'EN PROGRESO';
	@override String get statusGerado => 'GENERADO';
	@override String get acaoContinuar => 'Continuar completando';
	@override String get acaoAbrirRelatorio => 'Abrir Informe';
	@override String get acaoEditar => 'Editar';
	@override String get acaoDuplicar => 'Crear copia';
	@override String get acaoExcluir => 'Eliminar';
	@override String get dialogoDuplicando => 'Creando copia del informe...';
	@override String get confirmarExclusaoTitulo => 'Eliminar Protocolo';
	@override String confirmarExclusaoCorpo({required Object titulo}) => '¿Seguro que deseas eliminar permanentemente "${titulo}"?';
	@override String erroCarregarSessao({required Object erro}) => 'Error al cargar la sesión: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'Error al crear la copia: ${erro}';
	@override String get botaoCarregarMais => 'CARGAR MÁS';
	@override String get tituloPadraoProtocolo => 'Protocolo';
}

// Path: identidade
class _Translations$identidade$es extends Translations$identidade$pt_BR {
	_Translations$identidade$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'CUENTA DE IDENTIDAD CRIPTOGRÁFICA (OBLIGATORIO)';
	@override String get contaOidcDescricaoGoogleApple => 'Inicia sesión con tu cuenta de Google o Apple para vincular tu identidad técnica y cargar tu perfil unificado de Aresta Climb.';
	@override String get contaOidcDescricaoGoogle => 'Inicia sesión con tu cuenta de Google para vincular tu identidad técnica y cargar tu perfil unificado de Aresta Climb.';
	@override String get botaoContinuarGoogle => 'Continuar con Google';
	@override String get botaoContinuarApple => 'Continuar con Apple';
	@override String get botaoTrocarConta => 'Cambiar';
	@override String get botaoEscolherFoto => 'Elegir foto';
	@override String get botaoUsarAvatarPadrao => 'Usar avatar predeterminado';
	@override String get labelNomePublico => 'NOMBRE PÚBLICO VISIBLE (ARESTA CLIMB & FIXALOG)';
	@override String get hintNomePublico => 'EJ: TONICO / ALEX HONNOLD';
	@override String get avisoNomePublico => 'Otros usuarios verán este nombre público en los informes firmados, croquis y comentarios del ecosistema Aresta Climb.';
	@override String get labelAssociacao => 'CLUB / ASOCIACIÓN DE ESCALADA (OPCIONAL)';
	@override String get hintPesquisarClube => 'Buscar federación, asociación o club...';
	@override String get hintAssociacaoOutro => 'EJ: FEDME / UIAA';
	@override String get opcaoNaoAssociado => 'No estoy afiliado';
	@override String get opcaoOutroClube => 'Otro';
	@override String get segurancaHardwareTitulo => 'SEGURIDAD DE HARDWARE';
	@override String get segurancaHardwareDescricao => 'Al continuar, se generará una clave privada ECDSA P-256 en el almacén cifrado de este dispositivo y se vinculará a tu inicio de sesión de Google o Apple (OpenPubkey). Tus trabajos de mantenimiento se firmarán digitalmente con autoría verificable.';
	@override String get permissoesTitulo => 'PERMISOS DEL DISPOSITIVO';
	@override String get permissaoCamera => 'ACCESO A LA CÁMARA';
	@override String get permissaoGps => 'UBICACIÓN (GPS)';
	@override String get botaoGerarChavesEntrar => 'GENERAR CLAVES Y ENTRAR';
	@override String get erroProcessarAvatar => 'No se pudo procesar la imagen seleccionada.';
	@override String get erroNomeVazio => 'Atención. El nombre no puede estar vacío.';
	@override String get erroAutenticacaoObrigatoria => 'Inicia sesión con Google o Apple antes de continuar.';
	@override String get erroLoginOidc => 'No se pudo completar la autenticación. Inténtalo de nuevo.';
	@override String get erroSemConexaoOidc => 'Sin conexión a internet. Conéctate para vincular tu cuenta.';
	@override String get erroSemContaDispositivoOidc => 'No se encontró ninguna cuenta de Google en este dispositivo. Añade una cuenta de Google en los ajustes del dispositivo e inténtalo de nuevo.';
	@override String get erroSalvarGenerico => 'No se pudo guardar la identidad. Inténtalo de nuevo.';
	@override late final _Translations$identidade$exclusaoAgendada$es exclusaoAgendada = _Translations$identidade$exclusaoAgendada$es._(_root);
}

// Path: navegacao
class _Translations$navegacao$es extends Translations$navegacao$pt_BR {
	_Translations$navegacao$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'Nuevo Protocolo';
	@override String get abaHistorico => 'Historial';
	@override String get abaConfig => 'Ajustes';
}

// Path: protocolos
class _Translations$protocolos$es extends Translations$protocolos$pt_BR {
	_Translations$protocolos$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'MANTENEDOR INDEPENDIENTE';
	@override String saudacaoComNome({required Object nome}) => 'Buena jornada, ${nome}.';
	@override String get saudacaoSemNome => 'Buena jornada.';
	@override String get secaoNovoRegistro => 'NUEVO REGISTRO DE MANTENIMIENTO';
	@override String get botaoIniciar => 'INICIAR';
	@override String get tagPreventivo => 'PROTOCOLO PREVENTIVO';
	@override String get tagTecnico => 'PROTOCOLO TÉCNICO';
	@override String get tagRegistroLivre => 'REGISTRO LIBRE';
	@override String get tagCatalogoInsumos => 'CATÁLOGO DE INSUMOS';
	@override String get cardInspecaoTitulo => 'Inspección Visual de\nAnclajes Fijos';
	@override String get cardManutencaoTitulo => 'Mantenimiento de\nAnclajes Fijos';
	@override String get cardAberturaTitulo => 'Apertura de Vía';
	@override String get cardExpressoTitulo => 'Registro Exprés\n(Fotos + Ubicación)';
	@override String get cardMaterialTitulo => 'Registro de\nMateriales';
}

// Path: relatorios
class _Translations$relatorios$es extends Translations$relatorios$pt_BR {
	_Translations$relatorios$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'Informe Técnico';
	@override String get assuntoEpub => 'Informe Técnico Fixalog (EPUB 3)';
	@override late final _Translations$relatorios$geracao$es geracao = _Translations$relatorios$geracao$es._(_root);
	@override late final _Translations$relatorios$visualizador$es visualizador = _Translations$relatorios$visualizador$es._(_root);
	@override late final _Translations$relatorios$laudo$es laudo = _Translations$relatorios$laudo$es._(_root);
}

// Path: termos
class _Translations$termos$es extends Translations$termos$pt_BR {
	_Translations$termos$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'Términos de Uso y Auditoría Técnica';
	@override String get erroCarregar => 'No se pudieron cargar los términos de uso locales. Por favor, inténtelo de nuevo.';
	@override String get botaoTentarNovamente => 'Intentar de Nuevo';
	@override String get botaoLerPolitica => 'Leer Política de Privacidad';
	@override String get checkboxDeclaro => 'He leído y acepto los Términos de Uso y la Política de Privacidad.';
	@override String get botaoAceitar => 'Aceptar Términos y Continuar';
	@override String get politicaPrivacidadeTitulo => 'Política de Privacidad - Fixalog';
}

// Path: wizard
class _Translations$wizard$es extends Translations$wizard$pt_BR {
	_Translations$wizard$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'PASO ${numero}';
	@override String get botaoVoltarPasso => 'VOLVER A ESTE PASO';
	@override String get botaoConcluir => 'FINALIZAR';
	@override String get botaoSeguinte => 'SIGUIENTE';
	@override String get botaoPular => 'OMITIR';
	@override String botaoConcluirLista({required Object quantidade}) => 'FINALIZAR LISTA (${quantidade})';
	@override String get avisoCamposObrigatorios => 'Complete todos los campos obligatorios para continuar.';
	@override String get avisoPassoAnteriorObrigatorio => 'Complete todos los campos obligatorios del paso anterior para continuar.';
	@override String get avisoCamposItemObrigatorios => 'Complete los campos obligatorios del elemento.';
	@override String get botaoAdicionarItem => 'AÑADIR ELEMENTO';
	@override String get botaoAdicionarOutro => 'AÑADIR OTRO';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'Mínimo 1 elemento obligatorio.',
		other: 'Mínimo ${n} elementos obligatorios.',
	);
	@override String get selecioneTipo => 'SELECCIONE EL TIPO';
	@override String get botaoConfirmarItem => 'CONFIRMAR ELEMENTO';
	@override String get removerItemTitulo => '¿Eliminar elemento?';
	@override String removerItemCorpo({required Object item}) => '¿Eliminar "${item}"?';
	@override String get hintTexto => 'Escriba aquí...';
	@override String get hintTextoArea => 'Escriba aquí... (admite **negrita**, *cursiva*, # título y listas)';
	@override String get hintNumeros => 'Solo números';
	@override String get gpsDesativado => 'Servicio de ubicación desactivado.';
	@override String get gpsCapturado => 'COORDENADAS CAPTURADAS';
	@override String get gpsCapturar => 'CAPTURAR POSICIÓN GPS';
	@override String get midiaAdicionar => 'AÑADIR MULTIMEDIA';
	@override String get midiaSubVazio => 'Fotos, videos o PDFs';
	@override String get midiaSubMais => 'Añadir otra foto, video o PDF';
	@override String get midiaPdfAnexado => 'PDF ADJUNTO';
	@override String get midiaVideoGravado => 'VIDEO GRABADO';
	@override String get midiaFotoCapturada => 'FOTO CAPTURADA';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: '${nome} (1 pág.)',
		other: '${nome} (${n} págs.)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Adjunto #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'Eliminar multimedia';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n,
		one: 'PROCESANDO MULTIMEDIA...',
		other: 'PROCESANDO ${n} ARCHIVOS...',
	);
	@override String get midiaProcessandoSub => 'Guardando y calculando integridad en segundo plano...';
	@override String get midiaModalTitulo => 'AÑADIR MULTIMEDIA (FOTO, VIDEO O PDF)';
	@override String get midiaTirarFoto => 'Tomar Foto con la Cámara';
	@override String get midiaGravarVideo => 'Grabar con la Cámara';
	@override String get midiaEscolherGaleria => 'Elegir de la Galería';
	@override String get midiaEscolherGaleriaSub => 'Fotos y videos';
	@override String get midiaSelecionarPdf => 'Seleccionar Archivo PDF';
	@override String get refMatVazioCatalogo => 'Aún no hay materiales registrados en el catálogo.\nToque abajo para registrar un nuevo material.';
	@override String get refMatVazioBloco => 'Ningún material registrado en el Bloque 1.\nVuelva y añada los materiales primero.';
	@override String get botaoCadastrarNovoMaterial => 'REGISTRAR NUEVO MATERIAL';
	@override String get conclusaoTitulo => 'PROTOCOLO COMPLETADO';
	@override String get conclusaoSubtitulo => 'Todos los datos fueron recopilados sin conexión.\nEl registro está listo para ser firmado y exportado.';
	@override String get botaoGerarRelatorio => 'GENERAR INFORME';
	@override String erroGerarRelatorio({required Object erro}) => 'Error al generar el informe: ${erro}';
	@override String get tipoConteudoNaoSuportado => 'Tipo de contenido no soportado';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'Tipo no implementado: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Informe Fixalog';
	@override String get sufixoCopia => 'Copia';
	@override late final _Translations$wizard$seletorVideo$es seletorVideo = _Translations$wizard$seletorVideo$es._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$es extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => '¿Sobre qué trata tu comentario?';
	@override String get categoriaProtocolo => 'Protocolo';
	@override String get categoriaAplicativo => 'Aplicación';
	@override String get hintDescricao => 'Describe el problema, duda o sugerencia...';
	@override String get avisoOffline => 'Guardado sin conexión y enviado automáticamente al recuperar señal.';
	@override String get botaoEnviar => 'ENVIAR COMENTARIO';
	@override String get sucessoEnvio => '¡Comentario registrado! Se enviará en cuanto haya conexión.';
	@override String get navegar => 'Navegar';
	@override String get desenhar => 'Dibujar';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$es extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'Cuenta programada para eliminación';
	@override String subtitulo({required Object dataHora}) => 'Tu cuenta del ecosistema Aresta está programada para eliminación definitiva a partir del ${dataHora}.';
	@override String get resumoImpacto => 'Mientras la eliminación esté programada, el acceso autenticado a Fixalog permanece suspendido. Puedes cancelar la eliminación ahora para retomar el acceso normal o cerrar sesión — tus informes locales y claves criptográficas ECDSA permanecen intactos en este dispositivo.';
	@override String get botaoCancelar => 'CANCELAR ELIMINACIÓN Y VOLVER A LA APP';
	@override String get botaoSair => 'CERRAR SESIÓN';
	@override String get cancelando => 'CANCELANDO ELIMINACIÓN...';
	@override String get contaJaExcluida => 'Esta cuenta ya fue eliminada definitivamente y no se puede reactivar. Cierra sesión para continuar en este dispositivo.';
	@override String get erroSemConexao => 'Sin conexión a internet. Conéctate para cancelar la eliminación de la cuenta.';
	@override String get erroSessaoExpirada => 'Tu sesión expiró o fue revocada. Cierra sesión e inicia de nuevo para cancelar la eliminación.';
	@override String get erroGenerico => 'No se pudo cancelar la eliminación en este momento. Inténtalo de nuevo en unos instantes.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$es extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Sellando Informe Fixalog';
	@override String get tituloConcluido => 'Informe Listo';
	@override String get tituloFalha => 'Fallo en la Generación';
	@override String get botaoVisualizar => 'VER INFORME';
	@override String get statusIniciando => 'Iniciando...';
	@override String get statusLendoDados => 'Leyendo datos de la sesión...';
	@override String get statusProcessandoMidias => 'Procesando archivos multimedia...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'Comprimiendo fotos y videos (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Transcodificando videos (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'Procesando documentos PDF (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'Construyendo informe EPUB 3...';
	@override String get statusAssinandoXml => 'Firmando digitalmente con XML-DSig...';
	@override String get statusEmpacotandoEpub => 'Empaquetando contenedor EPUB 3...';
	@override String get statusSucesso => '¡Informe generado y firmado con éxito!';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$es extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'Compartir';
	@override String get tooltipExportarEpub => 'Exportar archivo EPUB';
	@override String get tooltipAbrirExterno => 'Abrir Externamente';
	@override String get botaoCompartilhar => 'COMPARTIR';
	@override String get carregando => 'Cargando informe...';
	@override String erroCarregar({required Object erro}) => 'No se pudo cargar el informe:\n${erro}';
	@override String get erroSemCaminho => 'No se proporcionó ninguna ruta de archivo EPUB o XHTML para su visualización.';
	@override String erroCompartilharEpub({required Object erro}) => 'Error al compartir EPUB: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'Error al abrir la aplicación externa: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Error al compartir el enlace web: ${erro}';
	@override String get uploadTituloPublicando => 'Publicando informe en Fixalog';
	@override String get uploadTituloSemInternet => 'Sin conexión a internet';
	@override String get uploadTituloFalha => 'No se pudo publicar el informe';
	@override String get uploadDescricaoSemInternet => 'Se requiere conexión a internet para publicar el informe en la nube y generar el enlace compartido. El envío continuará automáticamente en segundo plano en cuanto haya señal.';
	@override String get uploadErroVerificacaoPadrao => 'No se pudo completar la verificación del informe en el servidor.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Enviando bloques del informe (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Verificando integridad y multimedia en el servidor (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'CANCELAR ENVÍO';
	@override String get uploadBotaoContinuarSegundoPlano => 'CONTINUAR EN 2º PLANO';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$es extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'Volver a la página anterior';
	@override String get versaoResumidaSufixo => ' (Versión Resumida)';
	@override String get avisoResumoImpresso => 'Este documento es una representación impresa. Este PDF es un resumen ejecutivo para impresión rápida. El informe pericial completo con medios en alta resolución, videos y firma digital XML-DSig X.509 se encuentra en el archivo EPUB 3 correspondiente.';
	@override String get rotuloSessao => 'SESIÓN';
	@override String get rotuloUrlCanonica => 'URL Canónica';
	@override String get rotuloNome => 'Nombre';
	@override String get rotuloAssociacao => 'Asociación';
	@override String get secaoAnexoCatalogoTitulo => 'ANEXO — CATÁLOGO DE MATERIALES REFERENCIADOS';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'Descargar / Abrir PDF Original (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Página ${pagina} de ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'Página ${pagina} de ${nome}';
	@override String get videoNaoSuportado => 'Tu visor no admite la reproducción de video.';
	@override String get altFrameInspecao => 'Fotograma de la inspección';
	@override String get altQrCodeVideo => 'Código QR del Video';
	@override String get legendaQrCodeVideo => 'Escanea para ver el video de este anclaje en línea';
	@override String get altQrCodeRelatorioOficial => 'Código QR del Informe Oficial';
	@override String get navSumarioTitulo => 'Índice';
	@override String get navSumarioCabecalho => 'Índice de Navegación';
	@override String get navRelatorioVistoria => 'Informe de Inspección';
	@override String navItemMaterial({required Object nome}) => 'Material: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$es extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$es._(TranslationsEs root) : this._root = root, super.internal(root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'Seleccionar fragmento del video (máx. ${limite}s)';
	@override String descricao({required Object duracao, required Object limite}) => 'El video dura ${duracao}. Seleccione un tramo de hasta ${limite} segundos para incluir en el informe:';
	@override String get botaoConfirmar => 'Confirmar fragmento';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Sí',
			'comum.nao' => 'No',
			'comum.cancelar' => 'Cancelar',
			'comum.cancelarCaixaAlta' => 'CANCELAR',
			'comum.removerCaixaAlta' => 'ELIMINAR',
			'comum.fechar' => 'Cerrar',
			'comum.fecharCaixaAlta' => 'CERRAR',
			'comum.tentarNovamente' => 'Intentar de nuevo',
			'comum.erro' => ({required Object detalhe}) => 'Error: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Error fatal al leer la base de datos: ${erro}',
			'configuracoes.titulo' => 'Ajustes',
			'configuracoes.seletorIdiomaTitulo' => 'Idioma de la Aplicación',
			'configuracoes.seletorIdiomaSubtitulo' => 'Cambia el idioma de la interfaz, protocolos y nuevos informes',
			'configuracoes.secaoIdentidadeTitulo' => 'Cuenta e Identidad Criptográfica',
			'configuracoes.rotuloContaOidc' => 'Cuenta OIDC',
			'configuracoes.contaOidcNaoVinculada' => 'No vinculada (modo local)',
			'configuracoes.rotuloFingerprintChave' => 'Clave ECDSA P-256',
			'configuracoes.botaoGerenciarIdentidade' => 'VINCULAR / EDITAR CUENTA OIDC',
			'configuracoes.secaoGovernancaTitulo' => 'GOBERNANZA Y TÉRMINOS LEGALES',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Versión aceptada: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Consentimiento el: ${dataHora}',
			'configuracoes.termosPendente' => 'Aceptación pendiente',
			'configuracoes.botaoConsultarTermos' => 'CONSULTAR TÉRMINOS Y PRIVACIDAD',
			'configuracoes.secaoComunidadeTitulo' => 'SOPORTE, FEEDBACK Y COMUNIDAD',
			'configuracoes.botaoFeedback' => 'REPORTAR PROBLEMA O SUGERENCIA',
			'configuracoes.botaoWhatsapp' => 'COMUNIDAD ARESTA EN WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'PORTAL OFICIAL ARESTA CLIMB',
			'configuracoes.feedback.tituloSheet' => '¿Sobre qué trata tu comentario?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protocolo',
			'configuracoes.feedback.categoriaAplicativo' => 'Aplicación',
			'configuracoes.feedback.hintDescricao' => 'Describe el problema, duda o sugerencia...',
			'configuracoes.feedback.avisoOffline' => 'Guardado sin conexión y enviado automáticamente al recuperar señal.',
			'configuracoes.feedback.botaoEnviar' => 'ENVIAR COMENTARIO',
			'configuracoes.feedback.sucessoEnvio' => '¡Comentario registrado! Se enviará en cuanto haya conexión.',
			'configuracoes.feedback.navegar' => 'Navegar',
			'configuracoes.feedback.desenhar' => 'Dibujar',
			'historico.titulo' => 'Historial',
			'historico.subtitulo' => 'Registros de mantenimiento completados',
			'historico.tooltipSincronizar' => 'Sincronizar con la nube',
			'historico.metricaLogsTotais' => 'LOGS TOTALES',
			'historico.metricaUltimoLog' => 'ÚLTIMO LOG',
			'historico.abaManutencoes' => 'MANTENIMIENTOS',
			'historico.abaMateriais' => 'MATERIALES',
			'historico.vazioRelatorios' => 'Ningún informe completado.',
			'historico.vazioMateriais' => 'Ningún material registrado.',
			'historico.statusEmProgresso' => 'EN PROGRESO',
			'historico.statusGerado' => 'GENERADO',
			'historico.acaoContinuar' => 'Continuar completando',
			'historico.acaoAbrirRelatorio' => 'Abrir Informe',
			'historico.acaoEditar' => 'Editar',
			'historico.acaoDuplicar' => 'Crear copia',
			'historico.acaoExcluir' => 'Eliminar',
			'historico.dialogoDuplicando' => 'Creando copia del informe...',
			'historico.confirmarExclusaoTitulo' => 'Eliminar Protocolo',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => '¿Seguro que deseas eliminar permanentemente "${titulo}"?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Error al cargar la sesión: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Error al crear la copia: ${erro}',
			'historico.botaoCarregarMais' => 'CARGAR MÁS',
			'historico.tituloPadraoProtocolo' => 'Protocolo',
			'identidade.contaOidcTitulo' => 'CUENTA DE IDENTIDAD CRIPTOGRÁFICA (OBLIGATORIO)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Inicia sesión con tu cuenta de Google o Apple para vincular tu identidad técnica y cargar tu perfil unificado de Aresta Climb.',
			'identidade.contaOidcDescricaoGoogle' => 'Inicia sesión con tu cuenta de Google para vincular tu identidad técnica y cargar tu perfil unificado de Aresta Climb.',
			'identidade.botaoContinuarGoogle' => 'Continuar con Google',
			'identidade.botaoContinuarApple' => 'Continuar con Apple',
			'identidade.botaoTrocarConta' => 'Cambiar',
			'identidade.botaoEscolherFoto' => 'Elegir foto',
			'identidade.botaoUsarAvatarPadrao' => 'Usar avatar predeterminado',
			'identidade.labelNomePublico' => 'NOMBRE PÚBLICO VISIBLE (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'EJ: TONICO / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Otros usuarios verán este nombre público en los informes firmados, croquis y comentarios del ecosistema Aresta Climb.',
			'identidade.labelAssociacao' => 'CLUB / ASOCIACIÓN DE ESCALADA (OPCIONAL)',
			'identidade.hintPesquisarClube' => 'Buscar federación, asociación o club...',
			'identidade.hintAssociacaoOutro' => 'EJ: FEDME / UIAA',
			'identidade.opcaoNaoAssociado' => 'No estoy afiliado',
			'identidade.opcaoOutroClube' => 'Otro',
			'identidade.segurancaHardwareTitulo' => 'SEGURIDAD DE HARDWARE',
			'identidade.segurancaHardwareDescricao' => 'Al continuar, se generará una clave privada ECDSA P-256 en el almacén cifrado de este dispositivo y se vinculará a tu inicio de sesión de Google o Apple (OpenPubkey). Tus trabajos de mantenimiento se firmarán digitalmente con autoría verificable.',
			'identidade.permissoesTitulo' => 'PERMISOS DEL DISPOSITIVO',
			'identidade.permissaoCamera' => 'ACCESO A LA CÁMARA',
			'identidade.permissaoGps' => 'UBICACIÓN (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'GENERAR CLAVES Y ENTRAR',
			'identidade.erroProcessarAvatar' => 'No se pudo procesar la imagen seleccionada.',
			'identidade.erroNomeVazio' => 'Atención. El nombre no puede estar vacío.',
			'identidade.erroAutenticacaoObrigatoria' => 'Inicia sesión con Google o Apple antes de continuar.',
			'identidade.erroLoginOidc' => 'No se pudo completar la autenticación. Inténtalo de nuevo.',
			'identidade.erroSemConexaoOidc' => 'Sin conexión a internet. Conéctate para vincular tu cuenta.',
			'identidade.erroSemContaDispositivoOidc' => 'No se encontró ninguna cuenta de Google en este dispositivo. Añade una cuenta de Google en los ajustes del dispositivo e inténtalo de nuevo.',
			'identidade.erroSalvarGenerico' => 'No se pudo guardar la identidad. Inténtalo de nuevo.',
			'identidade.exclusaoAgendada.titulo' => 'Cuenta programada para eliminación',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Tu cuenta del ecosistema Aresta está programada para eliminación definitiva a partir del ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'Mientras la eliminación esté programada, el acceso autenticado a Fixalog permanece suspendido. Puedes cancelar la eliminación ahora para retomar el acceso normal o cerrar sesión — tus informes locales y claves criptográficas ECDSA permanecen intactos en este dispositivo.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'CANCELAR ELIMINACIÓN Y VOLVER A LA APP',
			'identidade.exclusaoAgendada.botaoSair' => 'CERRAR SESIÓN',
			'identidade.exclusaoAgendada.cancelando' => 'CANCELANDO ELIMINACIÓN...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'Esta cuenta ya fue eliminada definitivamente y no se puede reactivar. Cierra sesión para continuar en este dispositivo.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'Sin conexión a internet. Conéctate para cancelar la eliminación de la cuenta.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'Tu sesión expiró o fue revocada. Cierra sesión e inicia de nuevo para cancelar la eliminación.',
			'identidade.exclusaoAgendada.erroGenerico' => 'No se pudo cancelar la eliminación en este momento. Inténtalo de nuevo en unos instantes.',
			'navegacao.abaNovo' => 'Nuevo Protocolo',
			'navegacao.abaHistorico' => 'Historial',
			'navegacao.abaConfig' => 'Ajustes',
			'protocolos.mantenedorIndependente' => 'MANTENEDOR INDEPENDIENTE',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Buena jornada, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Buena jornada.',
			'protocolos.secaoNovoRegistro' => 'NUEVO REGISTRO DE MANTENIMIENTO',
			'protocolos.botaoIniciar' => 'INICIAR',
			'protocolos.tagPreventivo' => 'PROTOCOLO PREVENTIVO',
			'protocolos.tagTecnico' => 'PROTOCOLO TÉCNICO',
			'protocolos.tagRegistroLivre' => 'REGISTRO LIBRE',
			'protocolos.tagCatalogoInsumos' => 'CATÁLOGO DE INSUMOS',
			'protocolos.cardInspecaoTitulo' => 'Inspección Visual de\nAnclajes Fijos',
			'protocolos.cardManutencaoTitulo' => 'Mantenimiento de\nAnclajes Fijos',
			'protocolos.cardAberturaTitulo' => 'Apertura de Vía',
			'protocolos.cardExpressoTitulo' => 'Registro Exprés\n(Fotos + Ubicación)',
			'protocolos.cardMaterialTitulo' => 'Registro de\nMateriales',
			'relatorios.tituloPadrao' => 'Informe Técnico',
			'relatorios.assuntoEpub' => 'Informe Técnico Fixalog (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Sellando Informe Fixalog',
			'relatorios.geracao.tituloConcluido' => 'Informe Listo',
			'relatorios.geracao.tituloFalha' => 'Fallo en la Generación',
			'relatorios.geracao.botaoVisualizar' => 'VER INFORME',
			'relatorios.geracao.statusIniciando' => 'Iniciando...',
			'relatorios.geracao.statusLendoDados' => 'Leyendo datos de la sesión...',
			'relatorios.geracao.statusProcessandoMidias' => 'Procesando archivos multimedia...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Comprimiendo fotos y videos (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Transcodificando videos (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'Procesando documentos PDF (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'Construyendo informe EPUB 3...',
			'relatorios.geracao.statusAssinandoXml' => 'Firmando digitalmente con XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'Empaquetando contenedor EPUB 3...',
			'relatorios.geracao.statusSucesso' => '¡Informe generado y firmado con éxito!',
			'relatorios.visualizador.tooltipCompartilhar' => 'Compartir',
			'relatorios.visualizador.tooltipExportarEpub' => 'Exportar archivo EPUB',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Abrir Externamente',
			'relatorios.visualizador.botaoCompartilhar' => 'COMPARTIR',
			'relatorios.visualizador.carregando' => 'Cargando informe...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'No se pudo cargar el informe:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'No se proporcionó ninguna ruta de archivo EPUB o XHTML para su visualización.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Error al compartir EPUB: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Error al abrir la aplicación externa: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Error al compartir el enlace web: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Publicando informe en Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'Sin conexión a internet',
			'relatorios.visualizador.uploadTituloFalha' => 'No se pudo publicar el informe',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'Se requiere conexión a internet para publicar el informe en la nube y generar el enlace compartido. El envío continuará automáticamente en segundo plano en cuanto haya señal.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'No se pudo completar la verificación del informe en el servidor.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Enviando bloques del informe (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Verificando integridad y multimedia en el servidor (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'CANCELAR ENVÍO',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'CONTINUAR EN 2º PLANO',
			'relatorios.laudo.voltarPaginaAnterior' => 'Volver a la página anterior',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Versión Resumida)',
			'relatorios.laudo.avisoResumoImpresso' => 'Este documento es una representación impresa. Este PDF es un resumen ejecutivo para impresión rápida. El informe pericial completo con medios en alta resolución, videos y firma digital XML-DSig X.509 se encuentra en el archivo EPUB 3 correspondiente.',
			'relatorios.laudo.rotuloSessao' => 'SESIÓN',
			'relatorios.laudo.rotuloUrlCanonica' => 'URL Canónica',
			'relatorios.laudo.rotuloNome' => 'Nombre',
			'relatorios.laudo.rotuloAssociacao' => 'Asociación',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'ANEXO — CATÁLOGO DE MATERIALES REFERENCIADOS',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Descargar / Abrir PDF Original (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Página ${pagina} de ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Página ${pagina} de ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Tu visor no admite la reproducción de video.',
			'relatorios.laudo.altFrameInspecao' => 'Fotograma de la inspección',
			'relatorios.laudo.altQrCodeVideo' => 'Código QR del Video',
			'relatorios.laudo.legendaQrCodeVideo' => 'Escanea para ver el video de este anclaje en línea',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'Código QR del Informe Oficial',
			'relatorios.laudo.navSumarioTitulo' => 'Índice',
			'relatorios.laudo.navSumarioCabecalho' => 'Índice de Navegación',
			'relatorios.laudo.navRelatorioVistoria' => 'Informe de Inspección',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Material: ${nome}',
			'termos.tituloTela' => 'Términos de Uso y Auditoría Técnica',
			'termos.erroCarregar' => 'No se pudieron cargar los términos de uso locales. Por favor, inténtelo de nuevo.',
			'termos.botaoTentarNovamente' => 'Intentar de Nuevo',
			'termos.botaoLerPolitica' => 'Leer Política de Privacidad',
			'termos.checkboxDeclaro' => 'He leído y acepto los Términos de Uso y la Política de Privacidad.',
			'termos.botaoAceitar' => 'Aceptar Términos y Continuar',
			'termos.politicaPrivacidadeTitulo' => 'Política de Privacidad - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'PASO ${numero}',
			'wizard.botaoVoltarPasso' => 'VOLVER A ESTE PASO',
			'wizard.botaoConcluir' => 'FINALIZAR',
			'wizard.botaoSeguinte' => 'SIGUIENTE',
			'wizard.botaoPular' => 'OMITIR',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'FINALIZAR LISTA (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Complete todos los campos obligatorios para continuar.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Complete todos los campos obligatorios del paso anterior para continuar.',
			'wizard.avisoCamposItemObrigatorios' => 'Complete los campos obligatorios del elemento.',
			'wizard.botaoAdicionarItem' => 'AÑADIR ELEMENTO',
			'wizard.botaoAdicionarOutro' => 'AÑADIR OTRO',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'Mínimo 1 elemento obligatorio.', other: 'Mínimo ${n} elementos obligatorios.', ), 
			'wizard.selecioneTipo' => 'SELECCIONE EL TIPO',
			'wizard.botaoConfirmarItem' => 'CONFIRMAR ELEMENTO',
			'wizard.removerItemTitulo' => '¿Eliminar elemento?',
			'wizard.removerItemCorpo' => ({required Object item}) => '¿Eliminar "${item}"?',
			'wizard.hintTexto' => 'Escriba aquí...',
			'wizard.hintTextoArea' => 'Escriba aquí... (admite **negrita**, *cursiva*, # título y listas)',
			'wizard.hintNumeros' => 'Solo números',
			'wizard.gpsDesativado' => 'Servicio de ubicación desactivado.',
			'wizard.gpsCapturado' => 'COORDENADAS CAPTURADAS',
			'wizard.gpsCapturar' => 'CAPTURAR POSICIÓN GPS',
			'wizard.midiaAdicionar' => 'AÑADIR MULTIMEDIA',
			'wizard.midiaSubVazio' => 'Fotos, videos o PDFs',
			'wizard.midiaSubMais' => 'Añadir otra foto, video o PDF',
			'wizard.midiaPdfAnexado' => 'PDF ADJUNTO',
			'wizard.midiaVideoGravado' => 'VIDEO GRABADO',
			'wizard.midiaFotoCapturada' => 'FOTO CAPTURADA',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: '${nome} (1 pág.)', other: '${nome} (${n} págs.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Adjunto #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Eliminar multimedia',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('es'))(n, one: 'PROCESANDO MULTIMEDIA...', other: 'PROCESANDO ${n} ARCHIVOS...', ), 
			'wizard.midiaProcessandoSub' => 'Guardando y calculando integridad en segundo plano...',
			'wizard.midiaModalTitulo' => 'AÑADIR MULTIMEDIA (FOTO, VIDEO O PDF)',
			'wizard.midiaTirarFoto' => 'Tomar Foto con la Cámara',
			'wizard.midiaGravarVideo' => 'Grabar con la Cámara',
			'wizard.midiaEscolherGaleria' => 'Elegir de la Galería',
			'wizard.midiaEscolherGaleriaSub' => 'Fotos y videos',
			'wizard.midiaSelecionarPdf' => 'Seleccionar Archivo PDF',
			'wizard.refMatVazioCatalogo' => 'Aún no hay materiales registrados en el catálogo.\nToque abajo para registrar un nuevo material.',
			'wizard.refMatVazioBloco' => 'Ningún material registrado en el Bloque 1.\nVuelva y añada los materiales primero.',
			'wizard.botaoCadastrarNovoMaterial' => 'REGISTRAR NUEVO MATERIAL',
			'wizard.conclusaoTitulo' => 'PROTOCOLO COMPLETADO',
			'wizard.conclusaoSubtitulo' => 'Todos los datos fueron recopilados sin conexión.\nEl registro está listo para ser firmado y exportado.',
			'wizard.botaoGerarRelatorio' => 'GENERAR INFORME',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Error al generar el informe: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Tipo de contenido no soportado',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Tipo no implementado: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Informe Fixalog',
			'wizard.sufixoCopia' => 'Copia',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Seleccionar fragmento del video (máx. ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'El video dura ${duracao}. Seleccione un tramo de hasta ${limite} segundos para incluir en el informe:',
			'wizard.seletorVideo.botaoConfirmar' => 'Confirmar fragmento',
			_ => null,
		};
	}
}
