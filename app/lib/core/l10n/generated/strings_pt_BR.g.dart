///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsPtBr = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ptBr,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <pt-BR>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$comum$pt_BR comum = Translations$comum$pt_BR.internal(_root);
	late final Translations$configuracoes$pt_BR configuracoes = Translations$configuracoes$pt_BR.internal(_root);
	late final Translations$historico$pt_BR historico = Translations$historico$pt_BR.internal(_root);
	late final Translations$identidade$pt_BR identidade = Translations$identidade$pt_BR.internal(_root);
	late final Translations$navegacao$pt_BR navegacao = Translations$navegacao$pt_BR.internal(_root);
	late final Translations$protocolos$pt_BR protocolos = Translations$protocolos$pt_BR.internal(_root);
	late final Translations$relatorios$pt_BR relatorios = Translations$relatorios$pt_BR.internal(_root);
	late final Translations$termos$pt_BR termos = Translations$termos$pt_BR.internal(_root);
	late final Translations$wizard$pt_BR wizard = Translations$wizard$pt_BR.internal(_root);
}

// Path: comum
class Translations$comum$pt_BR {
	Translations$comum$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Sim'
	String get sim => 'Sim';

	/// pt-BR: 'Não'
	String get nao => 'Não';

	/// pt-BR: 'Cancelar'
	String get cancelar => 'Cancelar';

	/// pt-BR: 'CANCELAR'
	String get cancelarCaixaAlta => 'CANCELAR';

	/// pt-BR: 'REMOVER'
	String get removerCaixaAlta => 'REMOVER';

	/// pt-BR: 'Fechar'
	String get fechar => 'Fechar';

	/// pt-BR: 'FECHAR'
	String get fecharCaixaAlta => 'FECHAR';

	/// pt-BR: 'Tentar novamente'
	String get tentarNovamente => 'Tentar novamente';

	/// pt-BR: 'Erro: {detalhe}'
	String erro({required Object detalhe}) => 'Erro: ${detalhe}';

	/// pt-BR: 'Erro fatal ao ler banco: {erro}'
	String erroFatalBanco({required Object erro}) => 'Erro fatal ao ler banco: ${erro}';
}

// Path: configuracoes
class Translations$configuracoes$pt_BR {
	Translations$configuracoes$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Configurações'
	String get titulo => 'Configurações';

	/// pt-BR: 'Idioma do Aplicativo'
	String get seletorIdiomaTitulo => 'Idioma do Aplicativo';

	/// pt-BR: 'Altera o idioma da interface, protocolos e novos laudos'
	String get seletorIdiomaSubtitulo => 'Altera o idioma da interface, protocolos e novos laudos';

	/// pt-BR: 'Conta e Identidade Criptográfica'
	String get secaoIdentidadeTitulo => 'Conta e Identidade Criptográfica';

	/// pt-BR: 'Conta OIDC'
	String get rotuloContaOidc => 'Conta OIDC';

	/// pt-BR: 'Não vinculada (modo local)'
	String get contaOidcNaoVinculada => 'Não vinculada (modo local)';

	/// pt-BR: 'Chave ECDSA P-256'
	String get rotuloFingerprintChave => 'Chave ECDSA P-256';

	/// pt-BR: 'VINCULAR / EDITAR CONTA OIDC'
	String get botaoGerenciarIdentidade => 'VINCULAR / EDITAR CONTA OIDC';

	/// pt-BR: 'GOVERNANÇA E TERMOS LEGAIS'
	String get secaoGovernancaTitulo => 'GOVERNANÇA E TERMOS LEGAIS';

	/// pt-BR: 'Versão aceita: v{versao}'
	String termosVersaoAceita({required Object versao}) => 'Versão aceita: v${versao}';

	/// pt-BR: 'Consentimento em: {dataHora}'
	String termosDataAceite({required Object dataHora}) => 'Consentimento em: ${dataHora}';

	/// pt-BR: 'Aceite pendente'
	String get termosPendente => 'Aceite pendente';

	/// pt-BR: 'CONSULTAR TERMOS E PRIVACIDADE'
	String get botaoConsultarTermos => 'CONSULTAR TERMOS E PRIVACIDADE';

	/// pt-BR: 'SUPORTE, FEEDBACK E COMUNIDADE'
	String get secaoComunidadeTitulo => 'SUPORTE, FEEDBACK E COMUNIDADE';

	/// pt-BR: 'REPORTAR PROBLEMA OU SUGESTÃO'
	String get botaoFeedback => 'REPORTAR PROBLEMA OU SUGESTÃO';

	/// pt-BR: 'COMUNIDADE ARESTA NO WHATSAPP'
	String get botaoWhatsapp => 'COMUNIDADE ARESTA NO WHATSAPP';

	/// pt-BR: 'PORTAL OFICIAL ARESTA CLIMB'
	String get botaoPortalWeb => 'PORTAL OFICIAL ARESTA CLIMB';

	late final Translations$configuracoes$feedback$pt_BR feedback = Translations$configuracoes$feedback$pt_BR.internal(_root);
}

// Path: historico
class Translations$historico$pt_BR {
	Translations$historico$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Histórico'
	String get titulo => 'Histórico';

	/// pt-BR: 'Registros de manutenção preenchidos'
	String get subtitulo => 'Registros de manutenção preenchidos';

	/// pt-BR: 'Sincronizar com a nuvem'
	String get tooltipSincronizar => 'Sincronizar com a nuvem';

	/// pt-BR: 'LOGS TOTAIS'
	String get metricaLogsTotais => 'LOGS TOTAIS';

	/// pt-BR: 'ÚLTIMO LOG'
	String get metricaUltimoLog => 'ÚLTIMO LOG';

	/// pt-BR: 'MANUTENÇÕES'
	String get abaManutencoes => 'MANUTENÇÕES';

	/// pt-BR: 'MATERIAIS'
	String get abaMateriais => 'MATERIAIS';

	/// pt-BR: 'Nenhum relatório preenchido.'
	String get vazioRelatorios => 'Nenhum relatório preenchido.';

	/// pt-BR: 'Nenhum material cadastrado.'
	String get vazioMateriais => 'Nenhum material cadastrado.';

	/// pt-BR: 'EM PROGRESSO'
	String get statusEmProgresso => 'EM PROGRESSO';

	/// pt-BR: 'GERADO'
	String get statusGerado => 'GERADO';

	/// pt-BR: 'Continuar preenchimento'
	String get acaoContinuar => 'Continuar preenchimento';

	/// pt-BR: 'Abrir Relatório'
	String get acaoAbrirRelatorio => 'Abrir Relatório';

	/// pt-BR: 'Editar'
	String get acaoEditar => 'Editar';

	/// pt-BR: 'Criar cópia'
	String get acaoDuplicar => 'Criar cópia';

	/// pt-BR: 'Excluir'
	String get acaoExcluir => 'Excluir';

	/// pt-BR: 'Criando cópia do relatório...'
	String get dialogoDuplicando => 'Criando cópia do relatório...';

	/// pt-BR: 'Excluir Protocolo'
	String get confirmarExclusaoTitulo => 'Excluir Protocolo';

	/// pt-BR: 'Tem certeza que deseja excluir permanentemente "{titulo}"?'
	String confirmarExclusaoCorpo({required Object titulo}) => 'Tem certeza que deseja excluir permanentemente "${titulo}"?';

	/// pt-BR: 'Erro ao carregar sessão: {erro}'
	String erroCarregarSessao({required Object erro}) => 'Erro ao carregar sessão: ${erro}';

	/// pt-BR: 'Erro ao criar cópia: {erro}'
	String erroCriarCopia({required Object erro}) => 'Erro ao criar cópia: ${erro}';

	/// pt-BR: 'CARREGAR MAIS'
	String get botaoCarregarMais => 'CARREGAR MAIS';

	/// pt-BR: 'Protocolo'
	String get tituloPadraoProtocolo => 'Protocolo';
}

// Path: identidade
class Translations$identidade$pt_BR {
	Translations$identidade$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'CONTA DE IDENTIDADE CRIPTOGRÁFICA (OBRIGATÓRIO)'
	String get contaOidcTitulo => 'CONTA DE IDENTIDADE CRIPTOGRÁFICA (OBRIGATÓRIO)';

	/// pt-BR: 'Entre com sua conta Google ou Apple para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.'
	String get contaOidcDescricaoGoogleApple => 'Entre com sua conta Google ou Apple para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.';

	/// pt-BR: 'Entre com sua conta Google para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.'
	String get contaOidcDescricaoGoogle => 'Entre com sua conta Google para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.';

	/// pt-BR: 'Continuar com o Google'
	String get botaoContinuarGoogle => 'Continuar com o Google';

	/// pt-BR: 'Continuar com a Apple'
	String get botaoContinuarApple => 'Continuar com a Apple';

	/// pt-BR: 'Trocar'
	String get botaoTrocarConta => 'Trocar';

	/// pt-BR: 'Escolher foto'
	String get botaoEscolherFoto => 'Escolher foto';

	/// pt-BR: 'Usar avatar padrão'
	String get botaoUsarAvatarPadrao => 'Usar avatar padrão';

	/// pt-BR: 'NOME PÚBLICO DE EXIBIÇÃO (ARESTA CLIMB & FIXALOG)'
	String get labelNomePublico => 'NOME PÚBLICO DE EXIBIÇÃO (ARESTA CLIMB & FIXALOG)';

	/// pt-BR: 'EX: TONICO / ALEX HONNOLD'
	String get hintNomePublico => 'EX: TONICO / ALEX HONNOLD';

	/// pt-BR: 'Outros usuários verão este nome público nos laudos assinados, croquis e comentários do ecossistema Aresta Climb.'
	String get avisoNomePublico => 'Outros usuários verão este nome público nos laudos assinados, croquis e comentários do ecossistema Aresta Climb.';

	/// pt-BR: 'CLUBE / ASSOCIAÇÃO DE ESCALADA (OPCIONAL)'
	String get labelAssociacao => 'CLUBE / ASSOCIAÇÃO DE ESCALADA (OPCIONAL)';

	/// pt-BR: 'Pesquisar federação, associação ou clube...'
	String get hintPesquisarClube => 'Pesquisar federação, associação ou clube...';

	/// pt-BR: 'EX: ACEC-MG'
	String get hintAssociacaoOutro => 'EX: ACEC-MG';

	/// pt-BR: 'Não sou associado'
	String get opcaoNaoAssociado => 'Não sou associado';

	/// pt-BR: 'Outro'
	String get opcaoOutroClube => 'Outro';

	/// pt-BR: 'SEGURANÇA DE HARDWARE'
	String get segurancaHardwareTitulo => 'SEGURANÇA DE HARDWARE';

	/// pt-BR: 'Ao prosseguir, uma chave privada ECDSA P-256 será gerada no cofre criptografado deste dispositivo e vinculada ao seu login Google ou Apple (OpenPubkey). Suas manutenções serão assinadas digitalmente com autoria verificável.'
	String get segurancaHardwareDescricao => 'Ao prosseguir, uma chave privada ECDSA P-256 será gerada no cofre criptografado deste dispositivo e vinculada ao seu login Google ou Apple (OpenPubkey). Suas manutenções serão assinadas digitalmente com autoria verificável.';

	/// pt-BR: 'PERMISSÕES DO DISPOSITIVO'
	String get permissoesTitulo => 'PERMISSÕES DO DISPOSITIVO';

	/// pt-BR: 'ACESSO À CÂMERA'
	String get permissaoCamera => 'ACESSO À CÂMERA';

	/// pt-BR: 'LOCALIZAÇÃO (GPS)'
	String get permissaoGps => 'LOCALIZAÇÃO (GPS)';

	/// pt-BR: 'GERAR CHAVES E ENTRAR'
	String get botaoGerarChavesEntrar => 'GERAR CHAVES E ENTRAR';

	/// pt-BR: 'Não foi possível processar a imagem selecionada.'
	String get erroProcessarAvatar => 'Não foi possível processar a imagem selecionada.';

	/// pt-BR: 'Atenção. O nome não pode estar vazio.'
	String get erroNomeVazio => 'Atenção. O nome não pode estar vazio.';

	/// pt-BR: 'Autentique-se com Google ou Apple antes de continuar.'
	String get erroAutenticacaoObrigatoria => 'Autentique-se com Google ou Apple antes de continuar.';

	/// pt-BR: 'Não foi possível concluir a autenticação. Tente novamente.'
	String get erroLoginOidc => 'Não foi possível concluir a autenticação. Tente novamente.';

	/// pt-BR: 'Sem conexão com a internet. Conecte-se para vincular sua conta.'
	String get erroSemConexaoOidc => 'Sem conexão com a internet. Conecte-se para vincular sua conta.';

	/// pt-BR: 'Nenhuma conta Google encontrada neste aparelho. Adicione uma conta Google nas configurações do dispositivo e tente novamente.'
	String get erroSemContaDispositivoOidc => 'Nenhuma conta Google encontrada neste aparelho. Adicione uma conta Google nas configurações do dispositivo e tente novamente.';

	/// pt-BR: 'Não foi possível salvar a identidade. Tente novamente.'
	String get erroSalvarGenerico => 'Não foi possível salvar a identidade. Tente novamente.';

	late final Translations$identidade$exclusaoAgendada$pt_BR exclusaoAgendada = Translations$identidade$exclusaoAgendada$pt_BR.internal(_root);
}

// Path: navegacao
class Translations$navegacao$pt_BR {
	Translations$navegacao$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Novo Protocolo'
	String get abaNovo => 'Novo Protocolo';

	/// pt-BR: 'Histórico'
	String get abaHistorico => 'Histórico';

	/// pt-BR: 'Configurações'
	String get abaConfig => 'Configurações';
}

// Path: protocolos
class Translations$protocolos$pt_BR {
	Translations$protocolos$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'MANTENEDOR INDEPENDENTE'
	String get mantenedorIndependente => 'MANTENEDOR INDEPENDENTE';

	/// pt-BR: 'Boa jornada, {nome}.'
	String saudacaoComNome({required Object nome}) => 'Boa jornada, ${nome}.';

	/// pt-BR: 'Boa jornada.'
	String get saudacaoSemNome => 'Boa jornada.';

	/// pt-BR: 'NOVO REGISTRO DE MANUTENÇÃO'
	String get secaoNovoRegistro => 'NOVO REGISTRO DE MANUTENÇÃO';

	/// pt-BR: 'INICIAR'
	String get botaoIniciar => 'INICIAR';

	/// pt-BR: 'PROTOCOLO PREVENTIVO'
	String get tagPreventivo => 'PROTOCOLO PREVENTIVO';

	/// pt-BR: 'PROTOCOLO TÉCNICO'
	String get tagTecnico => 'PROTOCOLO TÉCNICO';

	/// pt-BR: 'REGISTRO LIVRE'
	String get tagRegistroLivre => 'REGISTRO LIVRE';

	/// pt-BR: 'CATÁLOGO DE INSUMOS'
	String get tagCatalogoInsumos => 'CATÁLOGO DE INSUMOS';

	/// pt-BR: 'Inspeção Visual de Proteções Fixas'
	String get cardInspecaoTitulo => 'Inspeção Visual de\nProteções Fixas';

	/// pt-BR: 'Manutenção de Proteções Fixas'
	String get cardManutencaoTitulo => 'Manutenção de\nProteções Fixas';

	/// pt-BR: 'Abertura de Via'
	String get cardAberturaTitulo => 'Abertura de Via';

	/// pt-BR: 'Registro Expresso (Fotos + Local)'
	String get cardExpressoTitulo => 'Registro Expresso\n(Fotos + Local)';

	/// pt-BR: 'Cadastro de Materiais'
	String get cardMaterialTitulo => 'Cadastro de\nMateriais';
}

// Path: relatorios
class Translations$relatorios$pt_BR {
	Translations$relatorios$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Relatório Técnico'
	String get tituloPadrao => 'Relatório Técnico';

	/// pt-BR: 'Relatório Técnico Fixalog (EPUB 3)'
	String get assuntoEpub => 'Relatório Técnico Fixalog (EPUB 3)';

	late final Translations$relatorios$geracao$pt_BR geracao = Translations$relatorios$geracao$pt_BR.internal(_root);
	late final Translations$relatorios$visualizador$pt_BR visualizador = Translations$relatorios$visualizador$pt_BR.internal(_root);
	late final Translations$relatorios$laudo$pt_BR laudo = Translations$relatorios$laudo$pt_BR.internal(_root);
}

// Path: termos
class Translations$termos$pt_BR {
	Translations$termos$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Termos de Uso e Auditoria Técnica'
	String get tituloTela => 'Termos de Uso e Auditoria Técnica';

	/// pt-BR: 'Não foi possível carregar os termos de uso locais. Por favor, tente novamente.'
	String get erroCarregar => 'Não foi possível carregar os termos de uso locais. Por favor, tente novamente.';

	/// pt-BR: 'Tentar Novamente'
	String get botaoTentarNovamente => 'Tentar Novamente';

	/// pt-BR: 'Ler Política de Privacidade'
	String get botaoLerPolitica => 'Ler Política de Privacidade';

	/// pt-BR: 'Li e concordo com os Termos de Uso e a Política de Privacidade.'
	String get checkboxDeclaro => 'Li e concordo com os Termos de Uso e a Política de Privacidade.';

	/// pt-BR: 'Aceitar Termos e Continuar'
	String get botaoAceitar => 'Aceitar Termos e Continuar';

	/// pt-BR: 'Política de Privacidade - Fixalog'
	String get politicaPrivacidadeTitulo => 'Política de Privacidade - Fixalog';
}

// Path: wizard
class Translations$wizard$pt_BR {
	Translations$wizard$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'PASSO {numero}'
	String passoNumero({required Object numero}) => 'PASSO ${numero}';

	/// pt-BR: 'VOLTAR A ESTE PASSO'
	String get botaoVoltarPasso => 'VOLTAR A ESTE PASSO';

	/// pt-BR: 'CONCLUIR'
	String get botaoConcluir => 'CONCLUIR';

	/// pt-BR: 'SEGUINTE'
	String get botaoSeguinte => 'SEGUINTE';

	/// pt-BR: 'PULAR'
	String get botaoPular => 'PULAR';

	/// pt-BR: 'CONCLUIR LISTA ({quantidade})'
	String botaoConcluirLista({required Object quantidade}) => 'CONCLUIR LISTA (${quantidade})';

	/// pt-BR: 'Preencha todos os campos obrigatórios para prosseguir.'
	String get avisoCamposObrigatorios => 'Preencha todos os campos obrigatórios para prosseguir.';

	/// pt-BR: 'Preencha todos os campos obrigatórios do passo anterior para prosseguir.'
	String get avisoPassoAnteriorObrigatorio => 'Preencha todos os campos obrigatórios do passo anterior para prosseguir.';

	/// pt-BR: 'Preencha os campos obrigatórios do item.'
	String get avisoCamposItemObrigatorios => 'Preencha os campos obrigatórios do item.';

	/// pt-BR: 'ADICIONAR ITEM'
	String get botaoAdicionarItem => 'ADICIONAR ITEM';

	/// pt-BR: 'ADICIONAR OUTRO'
	String get botaoAdicionarOutro => 'ADICIONAR OUTRO';

	/// pt-BR: '(one) {Mínimo 1 item obrigatório.} (other) {Mínimo {n} itens obrigatórios.}'
	String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(n,
		one: 'Mínimo 1 item obrigatório.',
		other: 'Mínimo ${n} itens obrigatórios.',
	);

	/// pt-BR: 'SELECIONE O TIPO'
	String get selecioneTipo => 'SELECIONE O TIPO';

	/// pt-BR: 'CONFIRMAR ITEM'
	String get botaoConfirmarItem => 'CONFIRMAR ITEM';

	/// pt-BR: 'Remover item?'
	String get removerItemTitulo => 'Remover item?';

	/// pt-BR: 'Remover "{item}"?'
	String removerItemCorpo({required Object item}) => 'Remover "${item}"?';

	/// pt-BR: 'Digite aqui...'
	String get hintTexto => 'Digite aqui...';

	/// pt-BR: 'Digite aqui... (suporta **negrito**, *itálico*, # título e listas)'
	String get hintTextoArea => 'Digite aqui... (suporta **negrito**, *itálico*, # título e listas)';

	/// pt-BR: 'Apenas números'
	String get hintNumeros => 'Apenas números';

	/// pt-BR: 'Serviço de localização desativado.'
	String get gpsDesativado => 'Serviço de localização desativado.';

	/// pt-BR: 'COORDENADAS CAPTURADAS'
	String get gpsCapturado => 'COORDENADAS CAPTURADAS';

	/// pt-BR: 'CAPTURAR POSIÇÃO GPS'
	String get gpsCapturar => 'CAPTURAR POSIÇÃO GPS';

	/// pt-BR: 'ADICIONAR MÍDIA'
	String get midiaAdicionar => 'ADICIONAR MÍDIA';

	/// pt-BR: 'Fotos, vídeos ou PDFs'
	String get midiaSubVazio => 'Fotos, vídeos ou PDFs';

	/// pt-BR: 'Adicionar outra foto, vídeo ou PDF'
	String get midiaSubMais => 'Adicionar outra foto, vídeo ou PDF';

	/// pt-BR: 'PDF ANEXADO'
	String get midiaPdfAnexado => 'PDF ANEXADO';

	/// pt-BR: 'VÍDEO GRAVADO'
	String get midiaVideoGravado => 'VÍDEO GRAVADO';

	/// pt-BR: 'FOTO CAPTURADA'
	String get midiaFotoCapturada => 'FOTO CAPTURADA';

	/// pt-BR: '(one) {{nome} (1 pág.)} (other) {{nome} ({n} pág.)}'
	String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(n,
		one: '${nome} (1 pág.)',
		other: '${nome} (${n} pág.)',
	);

	/// pt-BR: 'Anexo #{indice} ({tipo})'
	String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'Anexo #${indice} (${tipo})';

	/// pt-BR: 'Remover mídia'
	String get midiaTooltipRemover => 'Remover mídia';

	/// pt-BR: '(one) {PROCESSANDO MÍDIA...} (other) {PROCESSANDO {n} MÍDIAS...}'
	String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(n,
		one: 'PROCESSANDO MÍDIA...',
		other: 'PROCESSANDO ${n} MÍDIAS...',
	);

	/// pt-BR: 'Salvando e calculando integridade em segundo plano...'
	String get midiaProcessandoSub => 'Salvando e calculando integridade em segundo plano...';

	/// pt-BR: 'ADICIONAR MÍDIA (FOTO, VÍDEO OU PDF)'
	String get midiaModalTitulo => 'ADICIONAR MÍDIA (FOTO, VÍDEO OU PDF)';

	/// pt-BR: 'Tirar Foto com a Câmera'
	String get midiaTirarFoto => 'Tirar Foto com a Câmera';

	/// pt-BR: 'Gravar com a Câmera'
	String get midiaGravarVideo => 'Gravar com a Câmera';

	/// pt-BR: 'Escolher da Galeria'
	String get midiaEscolherGaleria => 'Escolher da Galeria';

	/// pt-BR: 'Fotos e vídeos'
	String get midiaEscolherGaleriaSub => 'Fotos e vídeos';

	/// pt-BR: 'Selecionar Arquivo PDF'
	String get midiaSelecionarPdf => 'Selecionar Arquivo PDF';

	/// pt-BR: 'Nenhum material cadastrado no catálogo ainda. Toque abaixo para cadastrar um novo material.'
	String get refMatVazioCatalogo => 'Nenhum material cadastrado no catálogo ainda.\nToque abaixo para cadastrar um novo material.';

	/// pt-BR: 'Nenhum material registrado no Bloco 1. Volte e adicione os materiais primeiro.'
	String get refMatVazioBloco => 'Nenhum material registrado no Bloco 1.\nVolte e adicione os materiais primeiro.';

	/// pt-BR: 'CADASTRAR NOVO MATERIAL'
	String get botaoCadastrarNovoMaterial => 'CADASTRAR NOVO MATERIAL';

	/// pt-BR: 'PROTOCOLO CONCLUÍDO'
	String get conclusaoTitulo => 'PROTOCOLO CONCLUÍDO';

	/// pt-BR: 'Todos os dados foram coletados offline. O registro está pronto para ser assinado e exportado.'
	String get conclusaoSubtitulo => 'Todos os dados foram coletados offline.\nO registro está pronto para ser assinado e exportado.';

	/// pt-BR: 'GERAR RELATÓRIO'
	String get botaoGerarRelatorio => 'GERAR RELATÓRIO';

	/// pt-BR: 'Erro ao gerar relatório: {erro}'
	String erroGerarRelatorio({required Object erro}) => 'Erro ao gerar relatório: ${erro}';

	/// pt-BR: 'Tipo de conteúdo não suportado'
	String get tipoConteudoNaoSuportado => 'Tipo de conteúdo não suportado';

	/// pt-BR: 'Tipo não implementado: {tipo}'
	String tipoCampoNaoImplementado({required Object tipo}) => 'Tipo não implementado: ${tipo}';

	/// pt-BR: 'Relatório Fixalog'
	String get tituloPadraoRelatorioFixalog => 'Relatório Fixalog';

	/// pt-BR: 'Cópia'
	String get sufixoCopia => 'Cópia';

	late final Translations$wizard$seletorVideo$pt_BR seletorVideo = Translations$wizard$seletorVideo$pt_BR.internal(_root);
}

// Path: configuracoes.feedback
class Translations$configuracoes$feedback$pt_BR {
	Translations$configuracoes$feedback$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Sobre o que é o seu relato?'
	String get tituloSheet => 'Sobre o que é o seu relato?';

	/// pt-BR: 'Protocolo'
	String get categoriaProtocolo => 'Protocolo';

	/// pt-BR: 'Aplicativo'
	String get categoriaAplicativo => 'Aplicativo';

	/// pt-BR: 'Descreva o problema, dúvida ou sugestão...'
	String get hintDescricao => 'Descreva o problema, dúvida ou sugestão...';

	/// pt-BR: 'Salvo offline e enviado automaticamente quando houver sinal.'
	String get avisoOffline => 'Salvo offline e enviado automaticamente quando houver sinal.';

	/// pt-BR: 'ENVIAR RELATO'
	String get botaoEnviar => 'ENVIAR RELATO';

	/// pt-BR: 'Relato registrado! Será enviado assim que houver conexão.'
	String get sucessoEnvio => 'Relato registrado! Será enviado assim que houver conexão.';

	/// pt-BR: 'Navegar'
	String get navegar => 'Navegar';

	/// pt-BR: 'Desenhar'
	String get desenhar => 'Desenhar';
}

// Path: identidade.exclusaoAgendada
class Translations$identidade$exclusaoAgendada$pt_BR {
	Translations$identidade$exclusaoAgendada$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Conta agendada para exclusão'
	String get titulo => 'Conta agendada para exclusão';

	/// pt-BR: 'Sua conta do ecossistema Aresta está agendada para exclusão definitiva a partir de {dataHora}.'
	String subtitulo({required Object dataHora}) => 'Sua conta do ecossistema Aresta está agendada para exclusão definitiva a partir de ${dataHora}.';

	/// pt-BR: 'Enquanto o agendamento estiver ativo, o uso autenticado no Fixalog fica suspenso. Você pode cancelar a exclusão agora para retomar o acesso normal ou sair da conta — seus laudos locais e chaves criptográficas ECDSA permanecem intactos neste aparelho.'
	String get resumoImpacto => 'Enquanto o agendamento estiver ativo, o uso autenticado no Fixalog fica suspenso. Você pode cancelar a exclusão agora para retomar o acesso normal ou sair da conta — seus laudos locais e chaves criptográficas ECDSA permanecem intactos neste aparelho.';

	/// pt-BR: 'CANCELAR EXCLUSÃO E VOLTAR AO APP'
	String get botaoCancelar => 'CANCELAR EXCLUSÃO E VOLTAR AO APP';

	/// pt-BR: 'SAIR DA CONTA'
	String get botaoSair => 'SAIR DA CONTA';

	/// pt-BR: 'CANCELANDO EXCLUSÃO...'
	String get cancelando => 'CANCELANDO EXCLUSÃO...';

	/// pt-BR: 'Esta conta já foi excluída definitivamente e não pode mais ser reativada. Saia da conta para continuar no dispositivo.'
	String get contaJaExcluida => 'Esta conta já foi excluída definitivamente e não pode mais ser reativada. Saia da conta para continuar no dispositivo.';

	/// pt-BR: 'Sem conexão com a internet. Conecte-se para cancelar a exclusão da conta.'
	String get erroSemConexao => 'Sem conexão com a internet. Conecte-se para cancelar a exclusão da conta.';

	/// pt-BR: 'Sua sessão expirou ou foi revogada. Saia e entre novamente para tentar cancelar a exclusão.'
	String get erroSessaoExpirada => 'Sua sessão expirou ou foi revogada. Saia e entre novamente para tentar cancelar a exclusão.';

	/// pt-BR: 'Não foi possível cancelar a exclusão no momento. Tente novamente em instantes.'
	String get erroGenerico => 'Não foi possível cancelar a exclusão no momento. Tente novamente em instantes.';
}

// Path: relatorios.geracao
class Translations$relatorios$geracao$pt_BR {
	Translations$relatorios$geracao$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Selando Laudo Fixalog'
	String get tituloEmAndamento => 'Selando Laudo Fixalog';

	/// pt-BR: 'Relatório Pronto'
	String get tituloConcluido => 'Relatório Pronto';

	/// pt-BR: 'Falha na Geração'
	String get tituloFalha => 'Falha na Geração';

	/// pt-BR: 'VISUALIZAR RELATÓRIO'
	String get botaoVisualizar => 'VISUALIZAR RELATÓRIO';

	/// pt-BR: 'Iniciando...'
	String get statusIniciando => 'Iniciando...';

	/// pt-BR: 'Lendo dados da sessão...'
	String get statusLendoDados => 'Lendo dados da sessão...';

	/// pt-BR: 'Processando mídias...'
	String get statusProcessandoMidias => 'Processando mídias...';

	/// pt-BR: 'Comprimindo fotos e vídeos ({processadas}/{total})...'
	String statusComprimindoMidias({required Object processadas, required Object total}) => 'Comprimindo fotos e vídeos (${processadas}/${total})...';

	/// pt-BR: 'Transcodificando vídeos ({processadas}/{total})...'
	String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'Transcodificando vídeos (${processadas}/${total})...';

	/// pt-BR: 'Processando documentos PDF ({processadas}/{total})...'
	String statusProcessandoPdfs({required Object processadas, required Object total}) => 'Processando documentos PDF (${processadas}/${total})...';

	/// pt-BR: 'Construindo relatório EPUB 3...'
	String get statusConstruindoEpub => 'Construindo relatório EPUB 3...';

	/// pt-BR: 'Assinando digitalmente com XML-DSig...'
	String get statusAssinandoXml => 'Assinando digitalmente com XML-DSig...';

	/// pt-BR: 'Empacotando container EPUB 3...'
	String get statusEmpacotandoEpub => 'Empacotando container EPUB 3...';

	/// pt-BR: 'Relatório gerado e assinado com sucesso!'
	String get statusSucesso => 'Relatório gerado e assinado com sucesso!';
}

// Path: relatorios.visualizador
class Translations$relatorios$visualizador$pt_BR {
	Translations$relatorios$visualizador$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Compartilhar'
	String get tooltipCompartilhar => 'Compartilhar';

	/// pt-BR: 'Exportar arquivo EPUB'
	String get tooltipExportarEpub => 'Exportar arquivo EPUB';

	/// pt-BR: 'Abrir Externamente'
	String get tooltipAbrirExterno => 'Abrir Externamente';

	/// pt-BR: 'COMPARTILHAR'
	String get botaoCompartilhar => 'COMPARTILHAR';

	/// pt-BR: 'Carregando relatório...'
	String get carregando => 'Carregando relatório...';

	/// pt-BR: 'Não foi possível carregar o relatório: {erro}'
	String erroCarregar({required Object erro}) => 'Não foi possível carregar o relatório:\n${erro}';

	/// pt-BR: 'Nenhum caminho de arquivo EPUB ou XHTML informado para visualização.'
	String get erroSemCaminho => 'Nenhum caminho de arquivo EPUB ou XHTML informado para visualização.';

	/// pt-BR: 'Erro ao compartilhar EPUB: {erro}'
	String erroCompartilharEpub({required Object erro}) => 'Erro ao compartilhar EPUB: ${erro}';

	/// pt-BR: 'Erro ao abrir aplicativo externo: {erro}'
	String erroAbrirExterno({required Object erro}) => 'Erro ao abrir aplicativo externo: ${erro}';

	/// pt-BR: 'Erro ao compartilhar link web: {erro}'
	String erroCompartilharLink({required Object erro}) => 'Erro ao compartilhar link web: ${erro}';

	/// pt-BR: 'Publicando laudo no Fixalog'
	String get uploadTituloPublicando => 'Publicando laudo no Fixalog';

	/// pt-BR: 'Sem conexão com a internet'
	String get uploadTituloSemInternet => 'Sem conexão com a internet';

	/// pt-BR: 'Não foi possível publicar o laudo'
	String get uploadTituloFalha => 'Não foi possível publicar o laudo';

	/// pt-BR: 'É necessária conexão com a internet para publicar o laudo na nuvem e gerar o link de compartilhamento. O envio continuará automaticamente em segundo plano assim que houver sinal.'
	String get uploadDescricaoSemInternet => 'É necessária conexão com a internet para publicar o laudo na nuvem e gerar o link de compartilhamento. O envio continuará automaticamente em segundo plano assim que houver sinal.';

	/// pt-BR: 'Não foi possível concluir a verificação do laudo no servidor.'
	String get uploadErroVerificacaoPadrao => 'Não foi possível concluir a verificação do laudo no servidor.';

	/// pt-BR: '1. Enviando blocos do laudo ({enviados}/{total})'
	String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. Enviando blocos do laudo (${enviados}/${total})';

	/// pt-BR: '2. Verificando integridade e mídias no servidor ({verificados}/{total})'
	String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. Verificando integridade e mídias no servidor (${verificados}/${total})';

	/// pt-BR: 'CANCELAR ENVIO'
	String get uploadBotaoCancelarEnvio => 'CANCELAR ENVIO';

	/// pt-BR: 'CONTINUAR EM 2º PLANO'
	String get uploadBotaoContinuarSegundoPlano => 'CONTINUAR EM 2º PLANO';
}

// Path: relatorios.laudo
class Translations$relatorios$laudo$pt_BR {
	Translations$relatorios$laudo$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Voltar para a página anterior'
	String get voltarPaginaAnterior => 'Voltar para a página anterior';

	/// pt-BR: ' (Versão Resumida)'
	String get versaoResumidaSufixo => ' (Versão Resumida)';

	/// pt-BR: 'Este documento é uma representação impressa. Este PDF é um resumo executivo para impressão rápida. O laudo pericial completo com mídias de alta resolução, vídeos e assinatura digital XML-DSig X.509 encontra-se no arquivo EPUB 3 correspondente.'
	String get avisoResumoImpresso => 'Este documento é uma representação impressa. Este PDF é um resumo executivo para impressão rápida. O laudo pericial completo com mídias de alta resolução, vídeos e assinatura digital XML-DSig X.509 encontra-se no arquivo EPUB 3 correspondente.';

	/// pt-BR: 'SESSÃO'
	String get rotuloSessao => 'SESSÃO';

	/// pt-BR: 'URL Canônica'
	String get rotuloUrlCanonica => 'URL Canônica';

	/// pt-BR: 'Nome'
	String get rotuloNome => 'Nome';

	/// pt-BR: 'Associação'
	String get rotuloAssociacao => 'Associação';

	/// pt-BR: 'ANEXO — CATÁLOGO DE MATERIAIS REFERENCIADOS'
	String get secaoAnexoCatalogoTitulo => 'ANEXO — CATÁLOGO DE MATERIAIS REFERENCIADOS';

	/// pt-BR: 'Baixar / Abrir PDF Original ({nome})'
	String baixarAbrirPdfOriginal({required Object nome}) => 'Baixar / Abrir PDF Original (${nome})';

	/// pt-BR: '{nome} — Página {pagina} de {total}'
	String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — Página ${pagina} de ${total}';

	/// pt-BR: 'Página {pagina} de {nome}'
	String altPaginaPdf({required Object pagina, required Object nome}) => 'Página ${pagina} de ${nome}';

	/// pt-BR: 'Seu visualizador não suporta reprodução de vídeo.'
	String get videoNaoSuportado => 'Seu visualizador não suporta reprodução de vídeo.';

	/// pt-BR: 'Frame da inspeção'
	String get altFrameInspecao => 'Frame da inspeção';

	/// pt-BR: 'QR Code do Vídeo'
	String get altQrCodeVideo => 'QR Code do Vídeo';

	/// pt-BR: 'Escaneie para assistir ao vídeo desta proteção online'
	String get legendaQrCodeVideo => 'Escaneie para assistir ao vídeo desta proteção online';

	/// pt-BR: 'QR Code do Relatório Oficial'
	String get altQrCodeRelatorioOficial => 'QR Code do Relatório Oficial';

	/// pt-BR: 'Sumário'
	String get navSumarioTitulo => 'Sumário';

	/// pt-BR: 'Sumário de Navegação'
	String get navSumarioCabecalho => 'Sumário de Navegação';

	/// pt-BR: 'Relatório de Vistoria'
	String get navRelatorioVistoria => 'Relatório de Vistoria';

	/// pt-BR: 'Material: {nome}'
	String navItemMaterial({required Object nome}) => 'Material: ${nome}';
}

// Path: wizard.seletorVideo
class Translations$wizard$seletorVideo$pt_BR {
	Translations$wizard$seletorVideo$pt_BR.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pt-BR: 'Selecionar trecho do vídeo (máx. {limite}s)'
	String titulo({required Object limite}) => 'Selecionar trecho do vídeo (máx. ${limite}s)';

	/// pt-BR: 'O vídeo possui {duracao}. Selecione um período de até {limite} segundos para incluir no relatório:'
	String descricao({required Object duracao, required Object limite}) => 'O vídeo possui ${duracao}. Selecione um período de até ${limite} segundos para incluir no relatório:';

	/// pt-BR: 'Confirmar trecho'
	String get botaoConfirmar => 'Confirmar trecho';
}

/// The flat map containing all translations for locale <pt-BR>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'Sim',
			'comum.nao' => 'Não',
			'comum.cancelar' => 'Cancelar',
			'comum.cancelarCaixaAlta' => 'CANCELAR',
			'comum.removerCaixaAlta' => 'REMOVER',
			'comum.fechar' => 'Fechar',
			'comum.fecharCaixaAlta' => 'FECHAR',
			'comum.tentarNovamente' => 'Tentar novamente',
			'comum.erro' => ({required Object detalhe}) => 'Erro: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'Erro fatal ao ler banco: ${erro}',
			'configuracoes.titulo' => 'Configurações',
			'configuracoes.seletorIdiomaTitulo' => 'Idioma do Aplicativo',
			'configuracoes.seletorIdiomaSubtitulo' => 'Altera o idioma da interface, protocolos e novos laudos',
			'configuracoes.secaoIdentidadeTitulo' => 'Conta e Identidade Criptográfica',
			'configuracoes.rotuloContaOidc' => 'Conta OIDC',
			'configuracoes.contaOidcNaoVinculada' => 'Não vinculada (modo local)',
			'configuracoes.rotuloFingerprintChave' => 'Chave ECDSA P-256',
			'configuracoes.botaoGerenciarIdentidade' => 'VINCULAR / EDITAR CONTA OIDC',
			'configuracoes.secaoGovernancaTitulo' => 'GOVERNANÇA E TERMOS LEGAIS',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'Versão aceita: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'Consentimento em: ${dataHora}',
			'configuracoes.termosPendente' => 'Aceite pendente',
			'configuracoes.botaoConsultarTermos' => 'CONSULTAR TERMOS E PRIVACIDADE',
			'configuracoes.secaoComunidadeTitulo' => 'SUPORTE, FEEDBACK E COMUNIDADE',
			'configuracoes.botaoFeedback' => 'REPORTAR PROBLEMA OU SUGESTÃO',
			'configuracoes.botaoWhatsapp' => 'COMUNIDADE ARESTA NO WHATSAPP',
			'configuracoes.botaoPortalWeb' => 'PORTAL OFICIAL ARESTA CLIMB',
			'configuracoes.feedback.tituloSheet' => 'Sobre o que é o seu relato?',
			'configuracoes.feedback.categoriaProtocolo' => 'Protocolo',
			'configuracoes.feedback.categoriaAplicativo' => 'Aplicativo',
			'configuracoes.feedback.hintDescricao' => 'Descreva o problema, dúvida ou sugestão...',
			'configuracoes.feedback.avisoOffline' => 'Salvo offline e enviado automaticamente quando houver sinal.',
			'configuracoes.feedback.botaoEnviar' => 'ENVIAR RELATO',
			'configuracoes.feedback.sucessoEnvio' => 'Relato registrado! Será enviado assim que houver conexão.',
			'configuracoes.feedback.navegar' => 'Navegar',
			'configuracoes.feedback.desenhar' => 'Desenhar',
			'historico.titulo' => 'Histórico',
			'historico.subtitulo' => 'Registros de manutenção preenchidos',
			'historico.tooltipSincronizar' => 'Sincronizar com a nuvem',
			'historico.metricaLogsTotais' => 'LOGS TOTAIS',
			'historico.metricaUltimoLog' => 'ÚLTIMO LOG',
			'historico.abaManutencoes' => 'MANUTENÇÕES',
			'historico.abaMateriais' => 'MATERIAIS',
			'historico.vazioRelatorios' => 'Nenhum relatório preenchido.',
			'historico.vazioMateriais' => 'Nenhum material cadastrado.',
			'historico.statusEmProgresso' => 'EM PROGRESSO',
			'historico.statusGerado' => 'GERADO',
			'historico.acaoContinuar' => 'Continuar preenchimento',
			'historico.acaoAbrirRelatorio' => 'Abrir Relatório',
			'historico.acaoEditar' => 'Editar',
			'historico.acaoDuplicar' => 'Criar cópia',
			'historico.acaoExcluir' => 'Excluir',
			'historico.dialogoDuplicando' => 'Criando cópia do relatório...',
			'historico.confirmarExclusaoTitulo' => 'Excluir Protocolo',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'Tem certeza que deseja excluir permanentemente "${titulo}"?',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'Erro ao carregar sessão: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'Erro ao criar cópia: ${erro}',
			'historico.botaoCarregarMais' => 'CARREGAR MAIS',
			'historico.tituloPadraoProtocolo' => 'Protocolo',
			'identidade.contaOidcTitulo' => 'CONTA DE IDENTIDADE CRIPTOGRÁFICA (OBRIGATÓRIO)',
			'identidade.contaOidcDescricaoGoogleApple' => 'Entre com sua conta Google ou Apple para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.',
			'identidade.contaOidcDescricaoGoogle' => 'Entre com sua conta Google para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.',
			'identidade.botaoContinuarGoogle' => 'Continuar com o Google',
			'identidade.botaoContinuarApple' => 'Continuar com a Apple',
			'identidade.botaoTrocarConta' => 'Trocar',
			'identidade.botaoEscolherFoto' => 'Escolher foto',
			'identidade.botaoUsarAvatarPadrao' => 'Usar avatar padrão',
			'identidade.labelNomePublico' => 'NOME PÚBLICO DE EXIBIÇÃO (ARESTA CLIMB & FIXALOG)',
			'identidade.hintNomePublico' => 'EX: TONICO / ALEX HONNOLD',
			'identidade.avisoNomePublico' => 'Outros usuários verão este nome público nos laudos assinados, croquis e comentários do ecossistema Aresta Climb.',
			'identidade.labelAssociacao' => 'CLUBE / ASSOCIAÇÃO DE ESCALADA (OPCIONAL)',
			'identidade.hintPesquisarClube' => 'Pesquisar federação, associação ou clube...',
			'identidade.hintAssociacaoOutro' => 'EX: ACEC-MG',
			'identidade.opcaoNaoAssociado' => 'Não sou associado',
			'identidade.opcaoOutroClube' => 'Outro',
			'identidade.segurancaHardwareTitulo' => 'SEGURANÇA DE HARDWARE',
			'identidade.segurancaHardwareDescricao' => 'Ao prosseguir, uma chave privada ECDSA P-256 será gerada no cofre criptografado deste dispositivo e vinculada ao seu login Google ou Apple (OpenPubkey). Suas manutenções serão assinadas digitalmente com autoria verificável.',
			'identidade.permissoesTitulo' => 'PERMISSÕES DO DISPOSITIVO',
			'identidade.permissaoCamera' => 'ACESSO À CÂMERA',
			'identidade.permissaoGps' => 'LOCALIZAÇÃO (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'GERAR CHAVES E ENTRAR',
			'identidade.erroProcessarAvatar' => 'Não foi possível processar a imagem selecionada.',
			'identidade.erroNomeVazio' => 'Atenção. O nome não pode estar vazio.',
			'identidade.erroAutenticacaoObrigatoria' => 'Autentique-se com Google ou Apple antes de continuar.',
			'identidade.erroLoginOidc' => 'Não foi possível concluir a autenticação. Tente novamente.',
			'identidade.erroSemConexaoOidc' => 'Sem conexão com a internet. Conecte-se para vincular sua conta.',
			'identidade.erroSemContaDispositivoOidc' => 'Nenhuma conta Google encontrada neste aparelho. Adicione uma conta Google nas configurações do dispositivo e tente novamente.',
			'identidade.erroSalvarGenerico' => 'Não foi possível salvar a identidade. Tente novamente.',
			'identidade.exclusaoAgendada.titulo' => 'Conta agendada para exclusão',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'Sua conta do ecossistema Aresta está agendada para exclusão definitiva a partir de ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'Enquanto o agendamento estiver ativo, o uso autenticado no Fixalog fica suspenso. Você pode cancelar a exclusão agora para retomar o acesso normal ou sair da conta — seus laudos locais e chaves criptográficas ECDSA permanecem intactos neste aparelho.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'CANCELAR EXCLUSÃO E VOLTAR AO APP',
			'identidade.exclusaoAgendada.botaoSair' => 'SAIR DA CONTA',
			'identidade.exclusaoAgendada.cancelando' => 'CANCELANDO EXCLUSÃO...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'Esta conta já foi excluída definitivamente e não pode mais ser reativada. Saia da conta para continuar no dispositivo.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'Sem conexão com a internet. Conecte-se para cancelar a exclusão da conta.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'Sua sessão expirou ou foi revogada. Saia e entre novamente para tentar cancelar a exclusão.',
			'identidade.exclusaoAgendada.erroGenerico' => 'Não foi possível cancelar a exclusão no momento. Tente novamente em instantes.',
			'navegacao.abaNovo' => 'Novo Protocolo',
			'navegacao.abaHistorico' => 'Histórico',
			'navegacao.abaConfig' => 'Configurações',
			'protocolos.mantenedorIndependente' => 'MANTENEDOR INDEPENDENTE',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'Boa jornada, ${nome}.',
			'protocolos.saudacaoSemNome' => 'Boa jornada.',
			'protocolos.secaoNovoRegistro' => 'NOVO REGISTRO DE MANUTENÇÃO',
			'protocolos.botaoIniciar' => 'INICIAR',
			'protocolos.tagPreventivo' => 'PROTOCOLO PREVENTIVO',
			'protocolos.tagTecnico' => 'PROTOCOLO TÉCNICO',
			'protocolos.tagRegistroLivre' => 'REGISTRO LIVRE',
			'protocolos.tagCatalogoInsumos' => 'CATÁLOGO DE INSUMOS',
			'protocolos.cardInspecaoTitulo' => 'Inspeção Visual de\nProteções Fixas',
			'protocolos.cardManutencaoTitulo' => 'Manutenção de\nProteções Fixas',
			'protocolos.cardAberturaTitulo' => 'Abertura de Via',
			'protocolos.cardExpressoTitulo' => 'Registro Expresso\n(Fotos + Local)',
			'protocolos.cardMaterialTitulo' => 'Cadastro de\nMateriais',
			'relatorios.tituloPadrao' => 'Relatório Técnico',
			'relatorios.assuntoEpub' => 'Relatório Técnico Fixalog (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Selando Laudo Fixalog',
			'relatorios.geracao.tituloConcluido' => 'Relatório Pronto',
			'relatorios.geracao.tituloFalha' => 'Falha na Geração',
			'relatorios.geracao.botaoVisualizar' => 'VISUALIZAR RELATÓRIO',
			'relatorios.geracao.statusIniciando' => 'Iniciando...',
			'relatorios.geracao.statusLendoDados' => 'Lendo dados da sessão...',
			'relatorios.geracao.statusProcessandoMidias' => 'Processando mídias...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'Comprimindo fotos e vídeos (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'Transcodificando vídeos (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'Processando documentos PDF (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'Construindo relatório EPUB 3...',
			'relatorios.geracao.statusAssinandoXml' => 'Assinando digitalmente com XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'Empacotando container EPUB 3...',
			'relatorios.geracao.statusSucesso' => 'Relatório gerado e assinado com sucesso!',
			'relatorios.visualizador.tooltipCompartilhar' => 'Compartilhar',
			'relatorios.visualizador.tooltipExportarEpub' => 'Exportar arquivo EPUB',
			'relatorios.visualizador.tooltipAbrirExterno' => 'Abrir Externamente',
			'relatorios.visualizador.botaoCompartilhar' => 'COMPARTILHAR',
			'relatorios.visualizador.carregando' => 'Carregando relatório...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'Não foi possível carregar o relatório:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'Nenhum caminho de arquivo EPUB ou XHTML informado para visualização.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'Erro ao compartilhar EPUB: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'Erro ao abrir aplicativo externo: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Erro ao compartilhar link web: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Publicando laudo no Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'Sem conexão com a internet',
			'relatorios.visualizador.uploadTituloFalha' => 'Não foi possível publicar o laudo',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'É necessária conexão com a internet para publicar o laudo na nuvem e gerar o link de compartilhamento. O envio continuará automaticamente em segundo plano assim que houver sinal.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'Não foi possível concluir a verificação do laudo no servidor.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. Enviando blocos do laudo (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. Verificando integridade e mídias no servidor (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'CANCELAR ENVIO',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'CONTINUAR EM 2º PLANO',
			'relatorios.laudo.voltarPaginaAnterior' => 'Voltar para a página anterior',
			'relatorios.laudo.versaoResumidaSufixo' => ' (Versão Resumida)',
			'relatorios.laudo.avisoResumoImpresso' => 'Este documento é uma representação impressa. Este PDF é um resumo executivo para impressão rápida. O laudo pericial completo com mídias de alta resolução, vídeos e assinatura digital XML-DSig X.509 encontra-se no arquivo EPUB 3 correspondente.',
			'relatorios.laudo.rotuloSessao' => 'SESSÃO',
			'relatorios.laudo.rotuloUrlCanonica' => 'URL Canônica',
			'relatorios.laudo.rotuloNome' => 'Nome',
			'relatorios.laudo.rotuloAssociacao' => 'Associação',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'ANEXO — CATÁLOGO DE MATERIAIS REFERENCIADOS',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'Baixar / Abrir PDF Original (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — Página ${pagina} de ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'Página ${pagina} de ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'Seu visualizador não suporta reprodução de vídeo.',
			'relatorios.laudo.altFrameInspecao' => 'Frame da inspeção',
			'relatorios.laudo.altQrCodeVideo' => 'QR Code do Vídeo',
			'relatorios.laudo.legendaQrCodeVideo' => 'Escaneie para assistir ao vídeo desta proteção online',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'QR Code do Relatório Oficial',
			'relatorios.laudo.navSumarioTitulo' => 'Sumário',
			'relatorios.laudo.navSumarioCabecalho' => 'Sumário de Navegação',
			'relatorios.laudo.navRelatorioVistoria' => 'Relatório de Vistoria',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'Material: ${nome}',
			'termos.tituloTela' => 'Termos de Uso e Auditoria Técnica',
			'termos.erroCarregar' => 'Não foi possível carregar os termos de uso locais. Por favor, tente novamente.',
			'termos.botaoTentarNovamente' => 'Tentar Novamente',
			'termos.botaoLerPolitica' => 'Ler Política de Privacidade',
			'termos.checkboxDeclaro' => 'Li e concordo com os Termos de Uso e a Política de Privacidade.',
			'termos.botaoAceitar' => 'Aceitar Termos e Continuar',
			'termos.politicaPrivacidadeTitulo' => 'Política de Privacidade - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'PASSO ${numero}',
			'wizard.botaoVoltarPasso' => 'VOLTAR A ESTE PASSO',
			'wizard.botaoConcluir' => 'CONCLUIR',
			'wizard.botaoSeguinte' => 'SEGUINTE',
			'wizard.botaoPular' => 'PULAR',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'CONCLUIR LISTA (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'Preencha todos os campos obrigatórios para prosseguir.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'Preencha todos os campos obrigatórios do passo anterior para prosseguir.',
			'wizard.avisoCamposItemObrigatorios' => 'Preencha os campos obrigatórios do item.',
			'wizard.botaoAdicionarItem' => 'ADICIONAR ITEM',
			'wizard.botaoAdicionarOutro' => 'ADICIONAR OUTRO',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(n, one: 'Mínimo 1 item obrigatório.', other: 'Mínimo ${n} itens obrigatórios.', ), 
			'wizard.selecioneTipo' => 'SELECIONE O TIPO',
			'wizard.botaoConfirmarItem' => 'CONFIRMAR ITEM',
			'wizard.removerItemTitulo' => 'Remover item?',
			'wizard.removerItemCorpo' => ({required Object item}) => 'Remover "${item}"?',
			'wizard.hintTexto' => 'Digite aqui...',
			'wizard.hintTextoArea' => 'Digite aqui... (suporta **negrito**, *itálico*, # título e listas)',
			'wizard.hintNumeros' => 'Apenas números',
			'wizard.gpsDesativado' => 'Serviço de localização desativado.',
			'wizard.gpsCapturado' => 'COORDENADAS CAPTURADAS',
			'wizard.gpsCapturar' => 'CAPTURAR POSIÇÃO GPS',
			'wizard.midiaAdicionar' => 'ADICIONAR MÍDIA',
			'wizard.midiaSubVazio' => 'Fotos, vídeos ou PDFs',
			'wizard.midiaSubMais' => 'Adicionar outra foto, vídeo ou PDF',
			'wizard.midiaPdfAnexado' => 'PDF ANEXADO',
			'wizard.midiaVideoGravado' => 'VÍDEO GRAVADO',
			'wizard.midiaFotoCapturada' => 'FOTO CAPTURADA',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(n, one: '${nome} (1 pág.)', other: '${nome} (${n} pág.)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'Anexo #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'Remover mídia',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pt'))(n, one: 'PROCESSANDO MÍDIA...', other: 'PROCESSANDO ${n} MÍDIAS...', ), 
			'wizard.midiaProcessandoSub' => 'Salvando e calculando integridade em segundo plano...',
			'wizard.midiaModalTitulo' => 'ADICIONAR MÍDIA (FOTO, VÍDEO OU PDF)',
			'wizard.midiaTirarFoto' => 'Tirar Foto com a Câmera',
			'wizard.midiaGravarVideo' => 'Gravar com a Câmera',
			'wizard.midiaEscolherGaleria' => 'Escolher da Galeria',
			'wizard.midiaEscolherGaleriaSub' => 'Fotos e vídeos',
			'wizard.midiaSelecionarPdf' => 'Selecionar Arquivo PDF',
			'wizard.refMatVazioCatalogo' => 'Nenhum material cadastrado no catálogo ainda.\nToque abaixo para cadastrar um novo material.',
			'wizard.refMatVazioBloco' => 'Nenhum material registrado no Bloco 1.\nVolte e adicione os materiais primeiro.',
			'wizard.botaoCadastrarNovoMaterial' => 'CADASTRAR NOVO MATERIAL',
			'wizard.conclusaoTitulo' => 'PROTOCOLO CONCLUÍDO',
			'wizard.conclusaoSubtitulo' => 'Todos os dados foram coletados offline.\nO registro está pronto para ser assinado e exportado.',
			'wizard.botaoGerarRelatorio' => 'GERAR RELATÓRIO',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'Erro ao gerar relatório: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'Tipo de conteúdo não suportado',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'Tipo não implementado: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Relatório Fixalog',
			'wizard.sufixoCopia' => 'Cópia',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'Selecionar trecho do vídeo (máx. ${limite}s)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'O vídeo possui ${duracao}. Selecione um período de até ${limite} segundos para incluir no relatório:',
			'wizard.seletorVideo.botaoConfirmar' => 'Confirmar trecho',
			_ => null,
		};
	}
}
