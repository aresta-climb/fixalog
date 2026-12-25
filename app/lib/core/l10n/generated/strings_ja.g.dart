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
class TranslationsJa extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsJa({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ja,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ja>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsJa _root = this; // ignore: unused_field

	@override 
	TranslationsJa $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsJa(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$ja comum = _Translations$comum$ja._(_root);
	@override late final _Translations$configuracoes$ja configuracoes = _Translations$configuracoes$ja._(_root);
	@override late final _Translations$historico$ja historico = _Translations$historico$ja._(_root);
	@override late final _Translations$identidade$ja identidade = _Translations$identidade$ja._(_root);
	@override late final _Translations$navegacao$ja navegacao = _Translations$navegacao$ja._(_root);
	@override late final _Translations$protocolos$ja protocolos = _Translations$protocolos$ja._(_root);
	@override late final _Translations$relatorios$ja relatorios = _Translations$relatorios$ja._(_root);
	@override late final _Translations$termos$ja termos = _Translations$termos$ja._(_root);
	@override late final _Translations$wizard$ja wizard = _Translations$wizard$ja._(_root);
}

// Path: comum
class _Translations$comum$ja extends Translations$comum$pt_BR {
	_Translations$comum$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get sim => 'はい';
	@override String get nao => 'いいえ';
	@override String get cancelar => 'キャンセル';
	@override String get cancelarCaixaAlta => 'キャンセル';
	@override String get removerCaixaAlta => '削除';
	@override String get fechar => '閉じる';
	@override String get fecharCaixaAlta => '閉じる';
	@override String get tentarNovamente => '再試行';
	@override String erro({required Object detalhe}) => 'エラー: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'データベースの読み込みで致命的なエラーが発生しました: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$ja extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get titulo => '設定';
	@override String get seletorIdiomaTitulo => 'アプリの言語';
	@override String get seletorIdiomaSubtitulo => '画面表示、プロトコル、新規レポートの言語を変更します';
	@override String get secaoIdentidadeTitulo => 'アカウントと暗号ID';
	@override String get rotuloContaOidc => 'OIDC アカウント';
	@override String get contaOidcNaoVinculada => '未連携 (ローカルモード)';
	@override String get rotuloFingerprintChave => 'ECDSA P-256 鍵';
	@override String get botaoGerenciarIdentidade => 'OIDC アカウントを連携・編集';
	@override String get secaoGovernancaTitulo => 'ガバナンスと利用規約';
	@override String termosVersaoAceita({required Object versao}) => '同意済みバージョン: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => '同意日時: ${dataHora}';
	@override String get termosPendente => '未同意';
	@override String get botaoConsultarTermos => '利用規約とプライバシーポリシーを表示';
	@override String get secaoComunidadeTitulo => 'サポート・フィードバック・コミュニティ';
	@override String get botaoFeedback => '問題の報告・改善の提案';
	@override String get botaoWhatsapp => 'WhatsApp の Aresta コミュニティ';
	@override String get botaoPortalWeb => 'Aresta Climb 公式ポータル';
	@override late final _Translations$configuracoes$feedback$ja feedback = _Translations$configuracoes$feedback$ja._(_root);
}

// Path: historico
class _Translations$historico$ja extends Translations$historico$pt_BR {
	_Translations$historico$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get titulo => '履歴';
	@override String get subtitulo => '入力済みのメンテナンス記録';
	@override String get tooltipSincronizar => 'クラウドと同期';
	@override String get metricaLogsTotais => '総ログ数';
	@override String get metricaUltimoLog => '最新ログ';
	@override String get abaManutencoes => 'メンテナンス';
	@override String get abaMateriais => '資材';
	@override String get vazioRelatorios => '入力済みのレポートはありません。';
	@override String get vazioMateriais => '登録された資材はありません。';
	@override String get statusEmProgresso => '作成中';
	@override String get statusGerado => '生成済み';
	@override String get acaoContinuar => '入力を再開';
	@override String get acaoAbrirRelatorio => 'レポートを開く';
	@override String get acaoEditar => '編集';
	@override String get acaoDuplicar => 'コピーを作成';
	@override String get acaoExcluir => '削除';
	@override String get dialogoDuplicando => 'レポートのコピーを作成中...';
	@override String get confirmarExclusaoTitulo => 'プロトコルを削除';
	@override String confirmarExclusaoCorpo({required Object titulo}) => '「${titulo}」を完全に削除してもよろしいですか？';
	@override String erroCarregarSessao({required Object erro}) => 'セッションの読み込みエラー: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'コピーの作成エラー: ${erro}';
	@override String get botaoCarregarMais => 'さらに読み込む';
	@override String get tituloPadraoProtocolo => 'プロトコル';
}

// Path: identidade
class _Translations$identidade$ja extends Translations$identidade$pt_BR {
	_Translations$identidade$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => '暗号IDアカウント（必須）';
	@override String get contaOidcDescricaoGoogleApple => 'Google または Apple アカウントでログインして技術者IDを連携し、Aresta Climb の統合プロフィールを読み込みます。';
	@override String get contaOidcDescricaoGoogle => 'Google アカウントでログインして技術者IDを連携し、Aresta Climb の統合プロフィールを読み込みます。';
	@override String get botaoContinuarGoogle => 'Google で続ける';
	@override String get botaoContinuarApple => 'Apple で続ける';
	@override String get botaoTrocarConta => '変更';
	@override String get botaoEscolherFoto => '写真を選択';
	@override String get botaoUsarAvatarPadrao => 'デフォルトのアバターを使用';
	@override String get labelNomePublico => '公開表示名（Aresta Climb & Fixalog）';
	@override String get hintNomePublico => '例: 山田 太郎 / ALEX HONNOLD';
	@override String get avisoNomePublico => '他のユーザーには、Aresta Climb エコシステムの署名済みレポート、トポ、コメントでこの公開名が表示されます。';
	@override String get labelAssociacao => 'クライミングクラブ・所属団体（任意）';
	@override String get hintPesquisarClube => '連盟、協会、山岳会を検索...';
	@override String get hintAssociacaoOutro => '例: JMA / JMGA';
	@override String get opcaoNaoAssociado => '所属なし';
	@override String get opcaoOutroClube => 'その他';
	@override String get segurancaHardwareTitulo => 'ハードウェアセキュリティ';
	@override String get segurancaHardwareDescricao => '続行すると、この端末の暗号化ストレージ内に ECDSA P-256 秘密鍵が生成され、Google または Apple のログイン（OpenPubkey）に紐づけられます。メンテナンス記録は検証可能な作成者情報とともに電子署名されます。';
	@override String get permissoesTitulo => '端末の権限';
	@override String get permissaoCamera => 'カメラへのアクセス';
	@override String get permissaoGps => '位置情報（GPS）';
	@override String get botaoGerarChavesEntrar => '鍵を生成して開始';
	@override String get erroProcessarAvatar => '選択した画像を処理できませんでした。';
	@override String get erroNomeVazio => '注意: 名前は空にできません。';
	@override String get erroAutenticacaoObrigatoria => '続行する前に Google または Apple で認証してください。';
	@override String get erroLoginOidc => 'サインインを完了できませんでした。もう一度お試しください。';
	@override String get erroSemConexaoOidc => 'インターネット接続がありません。アカウントを連携するには接続してください。';
	@override String get erroSemContaDispositivoOidc => 'この端末に Google アカウントが見つかりません。端末の設定から Google アカウントを追加して、もう一度お試しください。';
	@override String get erroSalvarGenerico => 'ID情報を保存できませんでした。もう一度お試しください。';
	@override late final _Translations$identidade$exclusaoAgendada$ja exclusaoAgendada = _Translations$identidade$exclusaoAgendada$ja._(_root);
}

// Path: navegacao
class _Translations$navegacao$ja extends Translations$navegacao$pt_BR {
	_Translations$navegacao$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => '新規プロトコル';
	@override String get abaHistorico => '履歴';
	@override String get abaConfig => '設定';
}

// Path: protocolos
class _Translations$protocolos$ja extends Translations$protocolos$pt_BR {
	_Translations$protocolos$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => '独立メンテナンス担当者';
	@override String saudacaoComNome({required Object nome}) => '良い一日を、${nome}さん。';
	@override String get saudacaoSemNome => '良い一日を。';
	@override String get secaoNovoRegistro => '新規メンテナンス記録';
	@override String get botaoIniciar => '開始';
	@override String get tagPreventivo => '予防点検プロトコル';
	@override String get tagTecnico => '技術プロトコル';
	@override String get tagRegistroLivre => 'フリー記録';
	@override String get tagCatalogoInsumos => '資材カタログ';
	@override String get cardInspecaoTitulo => '固定支点の\n目視点検';
	@override String get cardManutencaoTitulo => '固定支点の\nメンテナンス';
	@override String get cardAberturaTitulo => 'ルート開拓';
	@override String get cardExpressoTitulo => 'クイック記録\n（写真＋位置情報）';
	@override String get cardMaterialTitulo => '資材の\n登録';
}

// Path: relatorios
class _Translations$relatorios$ja extends Translations$relatorios$pt_BR {
	_Translations$relatorios$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => '技術レポート';
	@override String get assuntoEpub => 'Fixalog 技術レポート (EPUB 3)';
	@override late final _Translations$relatorios$geracao$ja geracao = _Translations$relatorios$geracao$ja._(_root);
	@override late final _Translations$relatorios$visualizador$ja visualizador = _Translations$relatorios$visualizador$ja._(_root);
	@override late final _Translations$relatorios$laudo$ja laudo = _Translations$relatorios$laudo$ja._(_root);
}

// Path: termos
class _Translations$termos$ja extends Translations$termos$pt_BR {
	_Translations$termos$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => '利用規約および技術監査条件';
	@override String get erroCarregar => 'ローカルの利用規約を読み込めませんでした。もう一度お試しください。';
	@override String get botaoTentarNovamente => '再試行';
	@override String get botaoLerPolitica => 'プライバシーポリシーを読む';
	@override String get checkboxDeclaro => '利用規約およびプライバシーポリシーを読み、同意します。';
	@override String get botaoAceitar => '規約に同意して続行';
	@override String get politicaPrivacidadeTitulo => 'プライバシーポリシー - Fixalog';
}

// Path: wizard
class _Translations$wizard$ja extends Translations$wizard$pt_BR {
	_Translations$wizard$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'ステップ ${numero}';
	@override String get botaoVoltarPasso => 'このステップに戻る';
	@override String get botaoConcluir => '完了';
	@override String get botaoSeguinte => '次へ';
	@override String get botaoPular => 'スキップ';
	@override String botaoConcluirLista({required Object quantidade}) => 'リストを完了 (${quantidade})';
	@override String get avisoCamposObrigatorios => '続行するには、すべての必須項目を入力してください。';
	@override String get avisoPassoAnteriorObrigatorio => '続行するには、前のステップのすべての必須項目を入力してください。';
	@override String get avisoCamposItemObrigatorios => 'この項目の必須フィールドを入力してください。';
	@override String get botaoAdicionarItem => '項目を追加';
	@override String get botaoAdicionarOutro => 'さらに追加';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(n,
		other: '最低 ${n} 件の項目が必要です。',
	);
	@override String get selecioneTipo => '種類を選択';
	@override String get botaoConfirmarItem => '項目を確定';
	@override String get removerItemTitulo => '項目を削除しますか？';
	@override String removerItemCorpo({required Object item}) => '「${item}」を削除しますか？';
	@override String get hintTexto => 'ここに入力...';
	@override String get hintTextoArea => 'ここに入力... (**太字**、*斜体*、# 見出し、リストに対応)';
	@override String get hintNumeros => '数字のみ';
	@override String get gpsDesativado => '位置情報サービスが無効です。';
	@override String get gpsCapturado => 'GPS座標取得済み';
	@override String get gpsCapturar => 'GPS位置を取得';
	@override String get midiaAdicionar => 'メディアを追加';
	@override String get midiaSubVazio => '写真、動画、またはPDF';
	@override String get midiaSubMais => '別の写真、動画、またはPDFを追加';
	@override String get midiaPdfAnexado => 'PDF添付済み';
	@override String get midiaVideoGravado => '動画記録済み';
	@override String get midiaFotoCapturada => '写真撮影済み';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(n,
		other: '${nome} (${n} ページ)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => '添付 #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'メディアを削除';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(n,
		other: '${n} 件のメディアを処理中...',
	);
	@override String get midiaProcessandoSub => 'バックグラウンドで保存および完全性ハッシュを計算中...';
	@override String get midiaModalTitulo => 'メディアを追加 (写真・動画・PDF)';
	@override String get midiaTirarFoto => 'カメラで写真を撮る';
	@override String get midiaGravarVideo => 'カメラで動画を撮る';
	@override String get midiaEscolherGaleria => 'ギャラリーから選択';
	@override String get midiaEscolherGaleriaSub => '写真と動画';
	@override String get midiaSelecionarPdf => 'PDFファイルを選択';
	@override String get refMatVazioCatalogo => 'カタログに資材がまだ登録されていません。\n下のボタンから新しい資材を登録してください。';
	@override String get refMatVazioBloco => 'ブロック1に資材が登録されていません。\n戻って先に資材を追加してください。';
	@override String get botaoCadastrarNovoMaterial => '新しい資材を登録';
	@override String get conclusaoTitulo => 'プロトコル完了';
	@override String get conclusaoSubtitulo => 'すべてのデータがオフラインで収集されました。\n記録の電子署名とエクスポートが可能です。';
	@override String get botaoGerarRelatorio => 'レポートを生成';
	@override String erroGerarRelatorio({required Object erro}) => 'レポートの生成エラー: ${erro}';
	@override String get tipoConteudoNaoSuportado => '未対応のコンテンツ形式です';
	@override String tipoCampoNaoImplementado({required Object tipo}) => '未実装のフィールド形式: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'Fixalog レポート';
	@override String get sufixoCopia => 'コピー';
	@override late final _Translations$wizard$seletorVideo$ja seletorVideo = _Translations$wizard$seletorVideo$ja._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$ja extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'フィードバックの内容を選択してください';
	@override String get categoriaProtocolo => 'プロトコル';
	@override String get categoriaAplicativo => 'アプリ';
	@override String get hintDescricao => '問題点、質問、または提案を入力してください...';
	@override String get avisoOffline => 'オフラインで保存され、電波回復時に自動送信されます。';
	@override String get botaoEnviar => 'フィードバックを送信';
	@override String get sucessoEnvio => 'フィードバックを記録しました。接続時に送信されます。';
	@override String get navegar => '操作';
	@override String get desenhar => '描画';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$ja extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'アカウント削除が予約されています';
	@override String subtitulo({required Object dataHora}) => 'あなたの Aresta エコシステムのアカウントは ${dataHora}以降に完全削除される予定です。';
	@override String get resumoImpacto => '削除予約中は Fixalog へのログイン利用が停止されます。今すぐ削除をキャンセルして通常利用に戻るか、ログアウトできます。ローカルの報告書と ECDSA 暗号鍵はこの端末にそのまま保持されます。';
	@override String get botaoCancelar => '削除をキャンセルしてアプリに戻る';
	@override String get botaoSair => 'ログアウト';
	@override String get cancelando => '削除をキャンセル中...';
	@override String get contaJaExcluida => 'このアカウントは既に完全削除されており、再有効化できません。この端末で続行するにはログアウトしてください。';
	@override String get erroSemConexao => 'インターネット接続がありません。アカウント削除をキャンセルするには接続してください。';
	@override String get erroSessaoExpirada => 'セッションの有効期限が切れたか無効化されました。ログアウトして再ログインしてから削除をキャンセルしてください。';
	@override String get erroGenerico => '現在削除をキャンセルできませんでした。しばらくしてからもう一度お試しください。';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$ja extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'Fixalog レポートを封印中';
	@override String get tituloConcluido => 'レポート完了';
	@override String get tituloFalha => '生成失敗';
	@override String get botaoVisualizar => 'レポートを表示';
	@override String get statusIniciando => '開始中...';
	@override String get statusLendoDados => 'セッションデータを読み込み中...';
	@override String get statusProcessandoMidias => 'メディアを処理中...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => '写真と動画を圧縮中 (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => '動画をトランスコード中 (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'PDFドキュメントを処理中 (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'EPUB 3 レポートを構築中...';
	@override String get statusAssinandoXml => 'XML-DSig で電子署名中...';
	@override String get statusEmpacotandoEpub => 'EPUB 3 コンテナをパッケージ中...';
	@override String get statusSucesso => 'レポートの生成と電子署名が完了しました！';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$ja extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => '共有';
	@override String get tooltipExportarEpub => 'EPUB ファイルをエクスポート';
	@override String get tooltipAbrirExterno => '外部アプリで開く';
	@override String get botaoCompartilhar => '共有';
	@override String get carregando => 'レポートを読み込み中...';
	@override String erroCarregar({required Object erro}) => 'レポートを読み込めませんでした:\n${erro}';
	@override String get erroSemCaminho => '表示する EPUB または XHTML ファイルのパスが指定されていません。';
	@override String erroCompartilharEpub({required Object erro}) => 'EPUB の共有エラー: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => '外部アプリの起動エラー: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'Web リンクの共有エラー: ${erro}';
	@override String get uploadTituloPublicando => 'Fixalog にレポートを公開中';
	@override String get uploadTituloSemInternet => 'インターネット接続がありません';
	@override String get uploadTituloFalha => 'レポートを公開できませんでした';
	@override String get uploadDescricaoSemInternet => 'レポートをクラウドに公開して共有リンクを生成するには、インターネット接続が必要です。電波が回復するとバックグラウンドで自動的に送信を再開します。';
	@override String get uploadErroVerificacaoPadrao => 'サーバーでのレポート検証を完了できませんでした。';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. レポートブロックを送信中 (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. サーバーで完全性とメディアを検証中 (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => '送信をキャンセル';
	@override String get uploadBotaoContinuarSegundoPlano => 'バックグラウンドで続行';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$ja extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => '前のページに戻る';
	@override String get versaoResumidaSufixo => ' (簡易版)';
	@override String get avisoResumoImpresso => '本書は印刷用の表現です。この PDF は迅速な印刷用のエグゼクティブサマリーです。高解像度メディア、動画、および XML-DSig X.509 電子署名を含む完全な鑑定レポートは、対応する EPUB 3 ファイルに格納されています。';
	@override String get rotuloSessao => 'セッション';
	@override String get rotuloUrlCanonica => '正規 URL';
	@override String get rotuloNome => '氏名';
	@override String get rotuloAssociacao => '所属団体';
	@override String get secaoAnexoCatalogoTitulo => '付録 — 参照資材カタログ';
	@override String baixarAbrirPdfOriginal({required Object nome}) => '元の PDF をダウンロード / 開く (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — ${pagina} / ${total} ページ';
	@override String altPaginaPdf({required Object nome, required Object pagina}) => '${nome} の ${pagina} ページ目';
	@override String get videoNaoSuportado => 'お使いのビューアは動画再生に対応していません。';
	@override String get altFrameInspecao => '点検フレーム画像';
	@override String get altQrCodeVideo => '動画の QR コード';
	@override String get legendaQrCodeVideo => 'スキャンしてこの支点の動画をオンラインで視聴';
	@override String get altQrCodeRelatorioOficial => '公式レポートの QR コード';
	@override String get navSumarioTitulo => '目次';
	@override String get navSumarioCabecalho => 'ナビゲーション目次';
	@override String get navRelatorioVistoria => '点検レポート';
	@override String navItemMaterial({required Object nome}) => '資材: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$ja extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$ja._(TranslationsJa root) : this._root = root, super.internal(root);

	final TranslationsJa _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => '動画の区間を選択 (最大 ${limite}秒)';
	@override String descricao({required Object duracao, required Object limite}) => 'この動画の長さは ${duracao} です。レポートに含める最大 ${limite} 秒の区間を選択してください:';
	@override String get botaoConfirmar => '区間を確定';
}

/// The flat map containing all translations for locale <ja>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsJa {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'はい',
			'comum.nao' => 'いいえ',
			'comum.cancelar' => 'キャンセル',
			'comum.cancelarCaixaAlta' => 'キャンセル',
			'comum.removerCaixaAlta' => '削除',
			'comum.fechar' => '閉じる',
			'comum.fecharCaixaAlta' => '閉じる',
			'comum.tentarNovamente' => '再試行',
			'comum.erro' => ({required Object detalhe}) => 'エラー: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'データベースの読み込みで致命的なエラーが発生しました: ${erro}',
			'configuracoes.titulo' => '設定',
			'configuracoes.seletorIdiomaTitulo' => 'アプリの言語',
			'configuracoes.seletorIdiomaSubtitulo' => '画面表示、プロトコル、新規レポートの言語を変更します',
			'configuracoes.secaoIdentidadeTitulo' => 'アカウントと暗号ID',
			'configuracoes.rotuloContaOidc' => 'OIDC アカウント',
			'configuracoes.contaOidcNaoVinculada' => '未連携 (ローカルモード)',
			'configuracoes.rotuloFingerprintChave' => 'ECDSA P-256 鍵',
			'configuracoes.botaoGerenciarIdentidade' => 'OIDC アカウントを連携・編集',
			'configuracoes.secaoGovernancaTitulo' => 'ガバナンスと利用規約',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => '同意済みバージョン: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => '同意日時: ${dataHora}',
			'configuracoes.termosPendente' => '未同意',
			'configuracoes.botaoConsultarTermos' => '利用規約とプライバシーポリシーを表示',
			'configuracoes.secaoComunidadeTitulo' => 'サポート・フィードバック・コミュニティ',
			'configuracoes.botaoFeedback' => '問題の報告・改善の提案',
			'configuracoes.botaoWhatsapp' => 'WhatsApp の Aresta コミュニティ',
			'configuracoes.botaoPortalWeb' => 'Aresta Climb 公式ポータル',
			'configuracoes.feedback.tituloSheet' => 'フィードバックの内容を選択してください',
			'configuracoes.feedback.categoriaProtocolo' => 'プロトコル',
			'configuracoes.feedback.categoriaAplicativo' => 'アプリ',
			'configuracoes.feedback.hintDescricao' => '問題点、質問、または提案を入力してください...',
			'configuracoes.feedback.avisoOffline' => 'オフラインで保存され、電波回復時に自動送信されます。',
			'configuracoes.feedback.botaoEnviar' => 'フィードバックを送信',
			'configuracoes.feedback.sucessoEnvio' => 'フィードバックを記録しました。接続時に送信されます。',
			'configuracoes.feedback.navegar' => '操作',
			'configuracoes.feedback.desenhar' => '描画',
			'historico.titulo' => '履歴',
			'historico.subtitulo' => '入力済みのメンテナンス記録',
			'historico.tooltipSincronizar' => 'クラウドと同期',
			'historico.metricaLogsTotais' => '総ログ数',
			'historico.metricaUltimoLog' => '最新ログ',
			'historico.abaManutencoes' => 'メンテナンス',
			'historico.abaMateriais' => '資材',
			'historico.vazioRelatorios' => '入力済みのレポートはありません。',
			'historico.vazioMateriais' => '登録された資材はありません。',
			'historico.statusEmProgresso' => '作成中',
			'historico.statusGerado' => '生成済み',
			'historico.acaoContinuar' => '入力を再開',
			'historico.acaoAbrirRelatorio' => 'レポートを開く',
			'historico.acaoEditar' => '編集',
			'historico.acaoDuplicar' => 'コピーを作成',
			'historico.acaoExcluir' => '削除',
			'historico.dialogoDuplicando' => 'レポートのコピーを作成中...',
			'historico.confirmarExclusaoTitulo' => 'プロトコルを削除',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => '「${titulo}」を完全に削除してもよろしいですか？',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'セッションの読み込みエラー: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'コピーの作成エラー: ${erro}',
			'historico.botaoCarregarMais' => 'さらに読み込む',
			'historico.tituloPadraoProtocolo' => 'プロトコル',
			'identidade.contaOidcTitulo' => '暗号IDアカウント（必須）',
			'identidade.contaOidcDescricaoGoogleApple' => 'Google または Apple アカウントでログインして技術者IDを連携し、Aresta Climb の統合プロフィールを読み込みます。',
			'identidade.contaOidcDescricaoGoogle' => 'Google アカウントでログインして技術者IDを連携し、Aresta Climb の統合プロフィールを読み込みます。',
			'identidade.botaoContinuarGoogle' => 'Google で続ける',
			'identidade.botaoContinuarApple' => 'Apple で続ける',
			'identidade.botaoTrocarConta' => '変更',
			'identidade.botaoEscolherFoto' => '写真を選択',
			'identidade.botaoUsarAvatarPadrao' => 'デフォルトのアバターを使用',
			'identidade.labelNomePublico' => '公開表示名（Aresta Climb & Fixalog）',
			'identidade.hintNomePublico' => '例: 山田 太郎 / ALEX HONNOLD',
			'identidade.avisoNomePublico' => '他のユーザーには、Aresta Climb エコシステムの署名済みレポート、トポ、コメントでこの公開名が表示されます。',
			'identidade.labelAssociacao' => 'クライミングクラブ・所属団体（任意）',
			'identidade.hintPesquisarClube' => '連盟、協会、山岳会を検索...',
			'identidade.hintAssociacaoOutro' => '例: JMA / JMGA',
			'identidade.opcaoNaoAssociado' => '所属なし',
			'identidade.opcaoOutroClube' => 'その他',
			'identidade.segurancaHardwareTitulo' => 'ハードウェアセキュリティ',
			'identidade.segurancaHardwareDescricao' => '続行すると、この端末の暗号化ストレージ内に ECDSA P-256 秘密鍵が生成され、Google または Apple のログイン（OpenPubkey）に紐づけられます。メンテナンス記録は検証可能な作成者情報とともに電子署名されます。',
			'identidade.permissoesTitulo' => '端末の権限',
			'identidade.permissaoCamera' => 'カメラへのアクセス',
			'identidade.permissaoGps' => '位置情報（GPS）',
			'identidade.botaoGerarChavesEntrar' => '鍵を生成して開始',
			'identidade.erroProcessarAvatar' => '選択した画像を処理できませんでした。',
			'identidade.erroNomeVazio' => '注意: 名前は空にできません。',
			'identidade.erroAutenticacaoObrigatoria' => '続行する前に Google または Apple で認証してください。',
			'identidade.erroLoginOidc' => 'サインインを完了できませんでした。もう一度お試しください。',
			'identidade.erroSemConexaoOidc' => 'インターネット接続がありません。アカウントを連携するには接続してください。',
			'identidade.erroSemContaDispositivoOidc' => 'この端末に Google アカウントが見つかりません。端末の設定から Google アカウントを追加して、もう一度お試しください。',
			'identidade.erroSalvarGenerico' => 'ID情報を保存できませんでした。もう一度お試しください。',
			'identidade.exclusaoAgendada.titulo' => 'アカウント削除が予約されています',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'あなたの Aresta エコシステムのアカウントは ${dataHora}以降に完全削除される予定です。',
			'identidade.exclusaoAgendada.resumoImpacto' => '削除予約中は Fixalog へのログイン利用が停止されます。今すぐ削除をキャンセルして通常利用に戻るか、ログアウトできます。ローカルの報告書と ECDSA 暗号鍵はこの端末にそのまま保持されます。',
			'identidade.exclusaoAgendada.botaoCancelar' => '削除をキャンセルしてアプリに戻る',
			'identidade.exclusaoAgendada.botaoSair' => 'ログアウト',
			'identidade.exclusaoAgendada.cancelando' => '削除をキャンセル中...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'このアカウントは既に完全削除されており、再有効化できません。この端末で続行するにはログアウトしてください。',
			'identidade.exclusaoAgendada.erroSemConexao' => 'インターネット接続がありません。アカウント削除をキャンセルするには接続してください。',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'セッションの有効期限が切れたか無効化されました。ログアウトして再ログインしてから削除をキャンセルしてください。',
			'identidade.exclusaoAgendada.erroGenerico' => '現在削除をキャンセルできませんでした。しばらくしてからもう一度お試しください。',
			'navegacao.abaNovo' => '新規プロトコル',
			'navegacao.abaHistorico' => '履歴',
			'navegacao.abaConfig' => '設定',
			'protocolos.mantenedorIndependente' => '独立メンテナンス担当者',
			'protocolos.saudacaoComNome' => ({required Object nome}) => '良い一日を、${nome}さん。',
			'protocolos.saudacaoSemNome' => '良い一日を。',
			'protocolos.secaoNovoRegistro' => '新規メンテナンス記録',
			'protocolos.botaoIniciar' => '開始',
			'protocolos.tagPreventivo' => '予防点検プロトコル',
			'protocolos.tagTecnico' => '技術プロトコル',
			'protocolos.tagRegistroLivre' => 'フリー記録',
			'protocolos.tagCatalogoInsumos' => '資材カタログ',
			'protocolos.cardInspecaoTitulo' => '固定支点の\n目視点検',
			'protocolos.cardManutencaoTitulo' => '固定支点の\nメンテナンス',
			'protocolos.cardAberturaTitulo' => 'ルート開拓',
			'protocolos.cardExpressoTitulo' => 'クイック記録\n（写真＋位置情報）',
			'protocolos.cardMaterialTitulo' => '資材の\n登録',
			'relatorios.tituloPadrao' => '技術レポート',
			'relatorios.assuntoEpub' => 'Fixalog 技術レポート (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'Fixalog レポートを封印中',
			'relatorios.geracao.tituloConcluido' => 'レポート完了',
			'relatorios.geracao.tituloFalha' => '生成失敗',
			'relatorios.geracao.botaoVisualizar' => 'レポートを表示',
			'relatorios.geracao.statusIniciando' => '開始中...',
			'relatorios.geracao.statusLendoDados' => 'セッションデータを読み込み中...',
			'relatorios.geracao.statusProcessandoMidias' => 'メディアを処理中...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => '写真と動画を圧縮中 (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => '動画をトランスコード中 (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'PDFドキュメントを処理中 (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'EPUB 3 レポートを構築中...',
			'relatorios.geracao.statusAssinandoXml' => 'XML-DSig で電子署名中...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'EPUB 3 コンテナをパッケージ中...',
			'relatorios.geracao.statusSucesso' => 'レポートの生成と電子署名が完了しました！',
			'relatorios.visualizador.tooltipCompartilhar' => '共有',
			'relatorios.visualizador.tooltipExportarEpub' => 'EPUB ファイルをエクスポート',
			'relatorios.visualizador.tooltipAbrirExterno' => '外部アプリで開く',
			'relatorios.visualizador.botaoCompartilhar' => '共有',
			'relatorios.visualizador.carregando' => 'レポートを読み込み中...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'レポートを読み込めませんでした:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => '表示する EPUB または XHTML ファイルのパスが指定されていません。',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'EPUB の共有エラー: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => '外部アプリの起動エラー: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'Web リンクの共有エラー: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'Fixalog にレポートを公開中',
			'relatorios.visualizador.uploadTituloSemInternet' => 'インターネット接続がありません',
			'relatorios.visualizador.uploadTituloFalha' => 'レポートを公開できませんでした',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'レポートをクラウドに公開して共有リンクを生成するには、インターネット接続が必要です。電波が回復するとバックグラウンドで自動的に送信を再開します。',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'サーバーでのレポート検証を完了できませんでした。',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. レポートブロックを送信中 (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. サーバーで完全性とメディアを検証中 (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => '送信をキャンセル',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'バックグラウンドで続行',
			'relatorios.laudo.voltarPaginaAnterior' => '前のページに戻る',
			'relatorios.laudo.versaoResumidaSufixo' => ' (簡易版)',
			'relatorios.laudo.avisoResumoImpresso' => '本書は印刷用の表現です。この PDF は迅速な印刷用のエグゼクティブサマリーです。高解像度メディア、動画、および XML-DSig X.509 電子署名を含む完全な鑑定レポートは、対応する EPUB 3 ファイルに格納されています。',
			'relatorios.laudo.rotuloSessao' => 'セッション',
			'relatorios.laudo.rotuloUrlCanonica' => '正規 URL',
			'relatorios.laudo.rotuloNome' => '氏名',
			'relatorios.laudo.rotuloAssociacao' => '所属団体',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => '付録 — 参照資材カタログ',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => '元の PDF をダウンロード / 開く (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — ${pagina} / ${total} ページ',
			'relatorios.laudo.altPaginaPdf' => ({required Object nome, required Object pagina}) => '${nome} の ${pagina} ページ目',
			'relatorios.laudo.videoNaoSuportado' => 'お使いのビューアは動画再生に対応していません。',
			'relatorios.laudo.altFrameInspecao' => '点検フレーム画像',
			'relatorios.laudo.altQrCodeVideo' => '動画の QR コード',
			'relatorios.laudo.legendaQrCodeVideo' => 'スキャンしてこの支点の動画をオンラインで視聴',
			'relatorios.laudo.altQrCodeRelatorioOficial' => '公式レポートの QR コード',
			'relatorios.laudo.navSumarioTitulo' => '目次',
			'relatorios.laudo.navSumarioCabecalho' => 'ナビゲーション目次',
			'relatorios.laudo.navRelatorioVistoria' => '点検レポート',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => '資材: ${nome}',
			'termos.tituloTela' => '利用規約および技術監査条件',
			'termos.erroCarregar' => 'ローカルの利用規約を読み込めませんでした。もう一度お試しください。',
			'termos.botaoTentarNovamente' => '再試行',
			'termos.botaoLerPolitica' => 'プライバシーポリシーを読む',
			'termos.checkboxDeclaro' => '利用規約およびプライバシーポリシーを読み、同意します。',
			'termos.botaoAceitar' => '規約に同意して続行',
			'termos.politicaPrivacidadeTitulo' => 'プライバシーポリシー - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'ステップ ${numero}',
			'wizard.botaoVoltarPasso' => 'このステップに戻る',
			'wizard.botaoConcluir' => '完了',
			'wizard.botaoSeguinte' => '次へ',
			'wizard.botaoPular' => 'スキップ',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'リストを完了 (${quantidade})',
			'wizard.avisoCamposObrigatorios' => '続行するには、すべての必須項目を入力してください。',
			'wizard.avisoPassoAnteriorObrigatorio' => '続行するには、前のステップのすべての必須項目を入力してください。',
			'wizard.avisoCamposItemObrigatorios' => 'この項目の必須フィールドを入力してください。',
			'wizard.botaoAdicionarItem' => '項目を追加',
			'wizard.botaoAdicionarOutro' => 'さらに追加',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(n, other: '最低 ${n} 件の項目が必要です。', ), 
			'wizard.selecioneTipo' => '種類を選択',
			'wizard.botaoConfirmarItem' => '項目を確定',
			'wizard.removerItemTitulo' => '項目を削除しますか？',
			'wizard.removerItemCorpo' => ({required Object item}) => '「${item}」を削除しますか？',
			'wizard.hintTexto' => 'ここに入力...',
			'wizard.hintTextoArea' => 'ここに入力... (**太字**、*斜体*、# 見出し、リストに対応)',
			'wizard.hintNumeros' => '数字のみ',
			'wizard.gpsDesativado' => '位置情報サービスが無効です。',
			'wizard.gpsCapturado' => 'GPS座標取得済み',
			'wizard.gpsCapturar' => 'GPS位置を取得',
			'wizard.midiaAdicionar' => 'メディアを追加',
			'wizard.midiaSubVazio' => '写真、動画、またはPDF',
			'wizard.midiaSubMais' => '別の写真、動画、またはPDFを追加',
			'wizard.midiaPdfAnexado' => 'PDF添付済み',
			'wizard.midiaVideoGravado' => '動画記録済み',
			'wizard.midiaFotoCapturada' => '写真撮影済み',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(n, other: '${nome} (${n} ページ)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => '添付 #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'メディアを削除',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ja'))(n, other: '${n} 件のメディアを処理中...', ), 
			'wizard.midiaProcessandoSub' => 'バックグラウンドで保存および完全性ハッシュを計算中...',
			'wizard.midiaModalTitulo' => 'メディアを追加 (写真・動画・PDF)',
			'wizard.midiaTirarFoto' => 'カメラで写真を撮る',
			'wizard.midiaGravarVideo' => 'カメラで動画を撮る',
			'wizard.midiaEscolherGaleria' => 'ギャラリーから選択',
			'wizard.midiaEscolherGaleriaSub' => '写真と動画',
			'wizard.midiaSelecionarPdf' => 'PDFファイルを選択',
			'wizard.refMatVazioCatalogo' => 'カタログに資材がまだ登録されていません。\n下のボタンから新しい資材を登録してください。',
			'wizard.refMatVazioBloco' => 'ブロック1に資材が登録されていません。\n戻って先に資材を追加してください。',
			'wizard.botaoCadastrarNovoMaterial' => '新しい資材を登録',
			'wizard.conclusaoTitulo' => 'プロトコル完了',
			'wizard.conclusaoSubtitulo' => 'すべてのデータがオフラインで収集されました。\n記録の電子署名とエクスポートが可能です。',
			'wizard.botaoGerarRelatorio' => 'レポートを生成',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'レポートの生成エラー: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => '未対応のコンテンツ形式です',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => '未実装のフィールド形式: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'Fixalog レポート',
			'wizard.sufixoCopia' => 'コピー',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => '動画の区間を選択 (最大 ${limite}秒)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'この動画の長さは ${duracao} です。レポートに含める最大 ${limite} 秒の区間を選択してください:',
			'wizard.seletorVideo.botaoConfirmar' => '区間を確定',
			_ => null,
		};
	}
}
