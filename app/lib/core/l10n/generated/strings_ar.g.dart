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
class TranslationsAr extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsAr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ar,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ar>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsAr _root = this; // ignore: unused_field

	@override 
	TranslationsAr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsAr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$comum$ar comum = _Translations$comum$ar._(_root);
	@override late final _Translations$configuracoes$ar configuracoes = _Translations$configuracoes$ar._(_root);
	@override late final _Translations$historico$ar historico = _Translations$historico$ar._(_root);
	@override late final _Translations$identidade$ar identidade = _Translations$identidade$ar._(_root);
	@override late final _Translations$navegacao$ar navegacao = _Translations$navegacao$ar._(_root);
	@override late final _Translations$protocolos$ar protocolos = _Translations$protocolos$ar._(_root);
	@override late final _Translations$relatorios$ar relatorios = _Translations$relatorios$ar._(_root);
	@override late final _Translations$termos$ar termos = _Translations$termos$ar._(_root);
	@override late final _Translations$wizard$ar wizard = _Translations$wizard$ar._(_root);
}

// Path: comum
class _Translations$comum$ar extends Translations$comum$pt_BR {
	_Translations$comum$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get sim => 'نعم';
	@override String get nao => 'لا';
	@override String get cancelar => 'إلغاء';
	@override String get cancelarCaixaAlta => 'إلغاء';
	@override String get removerCaixaAlta => 'إزالة';
	@override String get fechar => 'إغلاق';
	@override String get fecharCaixaAlta => 'إغلاق';
	@override String get tentarNovamente => 'إعادة المحاولة';
	@override String erro({required Object detalhe}) => 'خطأ: ${detalhe}';
	@override String erroFatalBanco({required Object erro}) => 'خطأ فادح أثناء قراءة قاعدة البيانات: ${erro}';
}

// Path: configuracoes
class _Translations$configuracoes$ar extends Translations$configuracoes$pt_BR {
	_Translations$configuracoes$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'الإعدادات';
	@override String get seletorIdiomaTitulo => 'لغة التطبيق';
	@override String get seletorIdiomaSubtitulo => 'يُغيّر لغة الواجهة والبروتوكولات والتقارير الجديدة';
	@override String get secaoIdentidadeTitulo => 'الحساب والهوية التشفيرية';
	@override String get rotuloContaOidc => 'حساب OIDC';
	@override String get contaOidcNaoVinculada => 'غير مرتبط (الوضع المحلي)';
	@override String get rotuloFingerprintChave => 'مفتاح ECDSA P-256';
	@override String get botaoGerenciarIdentidade => 'ربط / تعديل حساب OIDC';
	@override String get secaoGovernancaTitulo => 'الحوكمة والشروط القانونية';
	@override String termosVersaoAceita({required Object versao}) => 'الإصدار المقبول: v${versao}';
	@override String termosDataAceite({required Object dataHora}) => 'تاريخ الموافقة: ${dataHora}';
	@override String get termosPendente => 'الموافقة قيد الانتظار';
	@override String get botaoConsultarTermos => 'عرض الشروط وسياسة الخصوصية';
	@override String get secaoComunidadeTitulo => 'الدعم والملاحظات والمجتمع';
	@override String get botaoFeedback => 'الإبلاغ عن مشكلة أو اقتراح';
	@override String get botaoWhatsapp => 'مجتمع Aresta على WhatsApp';
	@override String get botaoPortalWeb => 'البوابة الرسمية لـ Aresta Climb';
	@override late final _Translations$configuracoes$feedback$ar feedback = _Translations$configuracoes$feedback$ar._(_root);
}

// Path: historico
class _Translations$historico$ar extends Translations$historico$pt_BR {
	_Translations$historico$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'السجل';
	@override String get subtitulo => 'سجلات الصيانة المسجّلة';
	@override String get tooltipSincronizar => 'المزامنة مع السحابة';
	@override String get metricaLogsTotais => 'إجمالي السجلات';
	@override String get metricaUltimoLog => 'آخر سجل';
	@override String get abaManutencoes => 'الصيانة';
	@override String get abaMateriais => 'المواد';
	@override String get vazioRelatorios => 'لا توجد تقارير مسجّلة.';
	@override String get vazioMateriais => 'لا توجد مواد مسجّلة.';
	@override String get statusEmProgresso => 'قيد التنفيذ';
	@override String get statusGerado => 'تم الإنشاء';
	@override String get acaoContinuar => 'متابعة التعبئة';
	@override String get acaoAbrirRelatorio => 'فتح التقرير';
	@override String get acaoEditar => 'تعديل';
	@override String get acaoDuplicar => 'إنشاء نسخة';
	@override String get acaoExcluir => 'حذف';
	@override String get dialogoDuplicando => 'جارٍ إنشاء نسخة من التقرير...';
	@override String get confirmarExclusaoTitulo => 'حذف البروتوكول';
	@override String confirmarExclusaoCorpo({required Object titulo}) => 'هل أنت متأكد من رغبتك في حذف "${titulo}" نهائيًا؟';
	@override String erroCarregarSessao({required Object erro}) => 'خطأ في تحميل الجلسة: ${erro}';
	@override String erroCriarCopia({required Object erro}) => 'خطأ في إنشاء النسخة: ${erro}';
	@override String get botaoCarregarMais => 'تحميل المزيد';
	@override String get tituloPadraoProtocolo => 'بروتوكول';
}

// Path: identidade
class _Translations$identidade$ar extends Translations$identidade$pt_BR {
	_Translations$identidade$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get contaOidcTitulo => 'حساب الهوية التشفيرية (مطلوب)';
	@override String get contaOidcDescricaoGoogleApple => 'سجّل الدخول بحساب Google أو Apple لربط هويتك التقنية وتحميل ملفك الشخصي الموحّد في Aresta Climb.';
	@override String get contaOidcDescricaoGoogle => 'سجّل الدخول بحساب Google لربط هويتك التقنية وتحميل ملفك الشخصي الموحّد في Aresta Climb.';
	@override String get botaoContinuarGoogle => 'المتابعة باستخدام Google';
	@override String get botaoContinuarApple => 'المتابعة باستخدام Apple';
	@override String get botaoTrocarConta => 'تغيير';
	@override String get botaoEscolherFoto => 'اختيار صورة';
	@override String get botaoUsarAvatarPadrao => 'استخدام الصورة الرمزية الافتراضية';
	@override String get labelNomePublico => 'الاسم العام للعرض (Aresta Climb و Fixalog)';
	@override String get hintNomePublico => 'مثال: أحمد محمد / Alex Honnold';
	@override String get avisoNomePublico => 'سيرى المستخدمون الآخرون هذا الاسم العام في التقارير الموقّعة والمخططات والتعليقات ضمن منظومة Aresta Climb.';
	@override String get labelAssociacao => 'نادي / جمعية التسلق (اختياري)';
	@override String get hintPesquisarClube => 'ابحث عن اتحاد أو جمعية أو نادٍ...';
	@override String get hintAssociacaoOutro => 'مثال: UIAA';
	@override String get opcaoNaoAssociado => 'لست منتسبًا إلى نادٍ';
	@override String get opcaoOutroClube => 'أخرى';
	@override String get segurancaHardwareTitulo => 'أمان العتاد';
	@override String get segurancaHardwareDescricao => 'عند المتابعة، سيتم إنشاء مفتاح خاص من نوع ECDSA P-256 داخل الخزنة المشفّرة لهذا الجهاز وربطه بتسجيل دخولك عبر Google أو Apple (OpenPubkey). ستُوقَّع تقارير صيانتك رقميًا بنسبة ملكية قابلة للتحقق.';
	@override String get permissoesTitulo => 'أذونات الجهاز';
	@override String get permissaoCamera => 'الوصول إلى الكاميرا';
	@override String get permissaoGps => 'الموقع الجغرافي (GPS)';
	@override String get botaoGerarChavesEntrar => 'إنشاء المفاتيح والدخول';
	@override String get erroProcessarAvatar => 'تعذّر معالجة الصورة المحددة.';
	@override String get erroNomeVazio => 'تنبيه: لا يمكن أن يكون الاسم فارغًا.';
	@override String get erroAutenticacaoObrigatoria => 'يرجى المصادقة باستخدام Google أو Apple قبل المتابعة.';
	@override String get erroLoginOidc => 'تعذّر إكمال تسجيل الدخول. يرجى المحاولة مرة أخرى.';
	@override String get erroSemConexaoOidc => 'لا يوجد اتصال بالإنترنت. اتصل بالإنترنت لربط حسابك.';
	@override String get erroSemContaDispositivoOidc => 'لم يتم العثور على حساب Google على هذا الجهاز. أضف حساب Google في إعدادات الجهاز وحاول مرة أخرى.';
	@override String get erroSalvarGenerico => 'تعذّر حفظ الهوية. يرجى المحاولة مرة أخرى.';
	@override late final _Translations$identidade$exclusaoAgendada$ar exclusaoAgendada = _Translations$identidade$exclusaoAgendada$ar._(_root);
}

// Path: navegacao
class _Translations$navegacao$ar extends Translations$navegacao$pt_BR {
	_Translations$navegacao$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get abaNovo => 'بروتوكول جديد';
	@override String get abaHistorico => 'السجل';
	@override String get abaConfig => 'الإعدادات';
}

// Path: protocolos
class _Translations$protocolos$ar extends Translations$protocolos$pt_BR {
	_Translations$protocolos$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get mantenedorIndependente => 'فني صيانة مستقل';
	@override String saudacaoComNome({required Object nome}) => 'رحلة موفقة، ${nome}.';
	@override String get saudacaoSemNome => 'رحلة موفقة.';
	@override String get secaoNovoRegistro => 'سجل صيانة جديد';
	@override String get botaoIniciar => 'بدء';
	@override String get tagPreventivo => 'بروتوكول وقائي';
	@override String get tagTecnico => 'بروتوكول تقني';
	@override String get tagRegistroLivre => 'تسجيل حر';
	@override String get tagCatalogoInsumos => 'كتالوج المواد والمعدات';
	@override String get cardInspecaoTitulo => 'الفحص البصري\nلنقاط التثبيت الثابتة';
	@override String get cardManutencaoTitulo => 'صيانة\nنقاط التثبيت الثابتة';
	@override String get cardAberturaTitulo => 'فتح مسار تسلق';
	@override String get cardExpressoTitulo => 'سجل سريع\n(صور + موقع)';
	@override String get cardMaterialTitulo => 'تسجيل\nالمواد';
}

// Path: relatorios
class _Translations$relatorios$ar extends Translations$relatorios$pt_BR {
	_Translations$relatorios$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get tituloPadrao => 'تقرير تقني';
	@override String get assuntoEpub => 'تقرير Fixalog التقني (EPUB 3)';
	@override late final _Translations$relatorios$geracao$ar geracao = _Translations$relatorios$geracao$ar._(_root);
	@override late final _Translations$relatorios$visualizador$ar visualizador = _Translations$relatorios$visualizador$ar._(_root);
	@override late final _Translations$relatorios$laudo$ar laudo = _Translations$relatorios$laudo$ar._(_root);
}

// Path: termos
class _Translations$termos$ar extends Translations$termos$pt_BR {
	_Translations$termos$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get tituloTela => 'شروط الاستخدام والتدقيق التقني';
	@override String get erroCarregar => 'تعذّر تحميل شروط الاستخدام المحلية. يرجى المحاولة مرة أخرى.';
	@override String get botaoTentarNovamente => 'إعادة المحاولة';
	@override String get botaoLerPolitica => 'قراءة سياسة الخصوصية';
	@override String get checkboxDeclaro => 'لقد قرأت وأوافق على شروط الاستخدام وسياسة الخصوصية.';
	@override String get botaoAceitar => 'قبول الشروط والمتابعة';
	@override String get politicaPrivacidadeTitulo => 'سياسة الخصوصية - Fixalog';
}

// Path: wizard
class _Translations$wizard$ar extends Translations$wizard$pt_BR {
	_Translations$wizard$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String passoNumero({required Object numero}) => 'الخطوة ${numero}';
	@override String get botaoVoltarPasso => 'العودة إلى هذه الخطوة';
	@override String get botaoConcluir => 'إنهاء';
	@override String get botaoSeguinte => 'التالي';
	@override String get botaoPular => 'تخطي';
	@override String botaoConcluirLista({required Object quantidade}) => 'إنهاء القائمة (${quantidade})';
	@override String get avisoCamposObrigatorios => 'يرجى ملء جميع الحقول المطلوبة للمتابعة.';
	@override String get avisoPassoAnteriorObrigatorio => 'يرجى ملء جميع الحقول المطلوبة في الخطوة السابقة للمتابعة.';
	@override String get avisoCamposItemObrigatorios => 'يرجى ملء الحقول المطلوبة لهذا العنصر.';
	@override String get botaoAdicionarItem => 'إضافة عنصر';
	@override String get botaoAdicionarOutro => 'إضافة عنصر آخر';
	@override String minimoItensObrigatorios({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n,
		zero: 'لا يلزم إدخال أي عنصر.',
		one: 'الحد الأدنى عنصر واحد مطلوب.',
		two: 'الحد الأدنى عنصران مطلوبان.',
		few: 'الحد الأدنى ${n} عناصر مطلوبة.',
		many: 'الحد الأدنى ${n} عنصرًا مطلوبًا.',
		other: 'الحد الأدنى ${n} عنصر مطلوب.',
	);
	@override String get selecioneTipo => 'اختر النوع';
	@override String get botaoConfirmarItem => 'تأكيد العنصر';
	@override String get removerItemTitulo => 'إزالة العنصر؟';
	@override String removerItemCorpo({required Object item}) => 'إزالة "${item}"؟';
	@override String get hintTexto => 'اكتب هنا...';
	@override String get hintTextoArea => 'اكتب هنا... (يدعم **عريض**، *مائل*، # عنوان والقوائم)';
	@override String get hintNumeros => 'أرقام فقط';
	@override String get gpsDesativado => 'خدمة الموقع غير مفعّلة.';
	@override String get gpsCapturado => 'تم التقاط الإحداثيات';
	@override String get gpsCapturar => 'التقاط موقع GPS';
	@override String get midiaAdicionar => 'إضافة وسائط';
	@override String get midiaSubVazio => 'صور أو فيديوهات أو ملفات PDF';
	@override String get midiaSubMais => 'إضافة صورة أو فيديو أو ملف PDF آخر';
	@override String get midiaPdfAnexado => 'ملف PDF مرفق';
	@override String get midiaVideoGravado => 'فيديو مسجّل';
	@override String get midiaFotoCapturada => 'صورة ملتقطة';
	@override String midiaSubtituloPdf({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n,
		zero: '${nome} (بدون صفحات)',
		one: '${nome} (صفحة واحدة)',
		two: '${nome} (صفحتان)',
		few: '${nome} (${n} صفحات)',
		many: '${nome} (${n} صفحة)',
		other: '${nome} (${n} صفحة)',
	);
	@override String midiaSubtituloAnexo({required Object indice, required Object tipo}) => 'مرفق #${indice} (${tipo})';
	@override String get midiaTooltipRemover => 'إزالة الوسائط';
	@override String midiaProcessando({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n,
		zero: 'جارٍ معالجة الوسائط...',
		one: 'جارٍ معالجة الوسائط...',
		two: 'جارٍ معالجة ملفي وسائط...',
		few: 'جارٍ معالجة ${n} ملفات وسائط...',
		many: 'جارٍ معالجة ${n} ملف وسائط...',
		other: 'جارٍ معالجة ${n} ملف وسائط...',
	);
	@override String get midiaProcessandoSub => 'جارٍ الحفظ وحساب السلامة الرقمية في الخلفية...';
	@override String get midiaModalTitulo => 'إضافة وسائط (صورة أو فيديو أو PDF)';
	@override String get midiaTirarFoto => 'التقاط صورة بالكاميرا';
	@override String get midiaGravarVideo => 'تسجيل فيديو بالكاميرا';
	@override String get midiaEscolherGaleria => 'الاختيار من المعرض';
	@override String get midiaEscolherGaleriaSub => 'صور وفيديوهات';
	@override String get midiaSelecionarPdf => 'اختيار ملف PDF';
	@override String get refMatVazioCatalogo => 'لا توجد مواد مسجّلة في الكتالوج بعد.\nاضغط أدناه لتسجيل مادة جديدة.';
	@override String get refMatVazioBloco => 'لا توجد مواد مسجّلة في القسم 1.\nعد وأضف المواد أولاً.';
	@override String get botaoCadastrarNovoMaterial => 'تسجيل مادة جديدة';
	@override String get conclusaoTitulo => 'اكتمل البروتوكول';
	@override String get conclusaoSubtitulo => 'تم جمع جميع البيانات دون اتصال بالإنترنت.\nالسجل جاهز للتوقيع والتصدير.';
	@override String get botaoGerarRelatorio => 'إنشاء التقرير';
	@override String erroGerarRelatorio({required Object erro}) => 'خطأ في إنشاء التقرير: ${erro}';
	@override String get tipoConteudoNaoSuportado => 'نوع المحتوى غير مدعوم';
	@override String tipoCampoNaoImplementado({required Object tipo}) => 'نوع الحقل غير مطبّق: ${tipo}';
	@override String get tituloPadraoRelatorioFixalog => 'تقرير Fixalog';
	@override String get sufixoCopia => 'نسخة';
	@override late final _Translations$wizard$seletorVideo$ar seletorVideo = _Translations$wizard$seletorVideo$ar._(_root);
}

// Path: configuracoes.feedback
class _Translations$configuracoes$feedback$ar extends Translations$configuracoes$feedback$pt_BR {
	_Translations$configuracoes$feedback$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get tituloSheet => 'ما هو موضوع ملاحظتك؟';
	@override String get categoriaProtocolo => 'البروتوكول';
	@override String get categoriaAplicativo => 'التطبيق';
	@override String get hintDescricao => 'صف المشكلة أو السؤال أو الاقتراح...';
	@override String get avisoOffline => 'يُحفظ دون اتصال ويُرسل تلقائيًا عند توفر الشبكة.';
	@override String get botaoEnviar => 'إرسال الملاحظة';
	@override String get sucessoEnvio => 'تم تسجيل الملاحظة! سيتم إرسالها فور توفر الاتصال.';
	@override String get navegar => 'تصفّح';
	@override String get desenhar => 'رسم';
}

// Path: identidade.exclusaoAgendada
class _Translations$identidade$exclusaoAgendada$ar extends Translations$identidade$exclusaoAgendada$pt_BR {
	_Translations$identidade$exclusaoAgendada$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get titulo => 'الحساب مجدول للحذف';
	@override String subtitulo({required Object dataHora}) => 'حسابك في منظومة Aresta مجدول للحذف النهائي بدءًا من ${dataHora}.';
	@override String get resumoImpacto => 'طالما كان الحذف مجدولاً، يتم إيقاف الوصول المصادق عليه إلى Fixalog. يمكنك إلغاء الحذف الآن لاستعادة الوصول الطبيعي أو تسجيل الخروج — تبقى تقاريرك المحلية ومفاتيح ECDSA التشفيرية سليمة على هذا الجهاز.';
	@override String get botaoCancelar => 'إلغاء الحذف والعودة إلى التطبيق';
	@override String get botaoSair => 'تسجيل الخروج';
	@override String get cancelando => 'جارٍ إلغاء الحذف...';
	@override String get contaJaExcluida => 'تم حذف هذا الحساب نهائيًا ولم يعد من الممكن إعادة تفعيله. سجّل الخروج للمتابعة على هذا الجهاز.';
	@override String get erroSemConexao => 'لا يوجد اتصال بالإنترنت. اتصل بالإنترنت لإلغاء حذف الحساب.';
	@override String get erroSessaoExpirada => 'انتهت صلاحية جلستك أو تم إلغاؤها. سجّل الخروج ثم سجّل الدخول مجددًا لإلغاء الحذف.';
	@override String get erroGenerico => 'تعذّر إلغاء الحذف في الوقت الحالي. يرجى المحاولة مرة أخرى بعد قليل.';
}

// Path: relatorios.geracao
class _Translations$relatorios$geracao$ar extends Translations$relatorios$geracao$pt_BR {
	_Translations$relatorios$geracao$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get tituloEmAndamento => 'جارٍ ختم تقرير Fixalog';
	@override String get tituloConcluido => 'التقرير جاهز';
	@override String get tituloFalha => 'فشل الإنشاء';
	@override String get botaoVisualizar => 'عرض التقرير';
	@override String get statusIniciando => 'جارٍ البدء...';
	@override String get statusLendoDados => 'جارٍ قراءة بيانات الجلسة...';
	@override String get statusProcessandoMidias => 'جارٍ معالجة الوسائط...';
	@override String statusComprimindoMidias({required Object processadas, required Object total}) => 'جارٍ ضغط الصور ومقاطع الفيديو (${processadas}/${total})...';
	@override String statusTranscodificandoVideos({required Object processadas, required Object total}) => 'جارٍ تحويل ترميز مقاطع الفيديو (${processadas}/${total})...';
	@override String statusProcessandoPdfs({required Object processadas, required Object total}) => 'جارٍ معالجة مستندات PDF (${processadas}/${total})...';
	@override String get statusConstruindoEpub => 'جارٍ إنشاء تقرير EPUB 3...';
	@override String get statusAssinandoXml => 'جارٍ التوقيع الرقمي باستخدام XML-DSig...';
	@override String get statusEmpacotandoEpub => 'جارٍ تحزيم حاوية EPUB 3...';
	@override String get statusSucesso => 'تم إنشاء التقرير وتوقيعه بنجاح!';
}

// Path: relatorios.visualizador
class _Translations$relatorios$visualizador$ar extends Translations$relatorios$visualizador$pt_BR {
	_Translations$relatorios$visualizador$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get tooltipCompartilhar => 'مشاركة';
	@override String get tooltipExportarEpub => 'تصدير ملف EPUB';
	@override String get tooltipAbrirExterno => 'فتح خارجيًا';
	@override String get botaoCompartilhar => 'مشاركة';
	@override String get carregando => 'جارٍ تحميل التقرير...';
	@override String erroCarregar({required Object erro}) => 'تعذّر تحميل التقرير:\n${erro}';
	@override String get erroSemCaminho => 'لم يتم تحديد مسار ملف EPUB أو XHTML للعرض.';
	@override String erroCompartilharEpub({required Object erro}) => 'خطأ أثناء مشاركة ملف EPUB: ${erro}';
	@override String erroAbrirExterno({required Object erro}) => 'خطأ أثناء فتح التطبيق الخارجي: ${erro}';
	@override String erroCompartilharLink({required Object erro}) => 'خطأ أثناء مشاركة رابط الويب: ${erro}';
	@override String get uploadTituloPublicando => 'جارٍ نشر التقرير على Fixalog';
	@override String get uploadTituloSemInternet => 'لا يوجد اتصال بالإنترنت';
	@override String get uploadTituloFalha => 'تعذّر نشر التقرير';
	@override String get uploadDescricaoSemInternet => 'يلزم توفر اتصال بالإنترنت لنشر التقرير على السحابة وإنشاء رابط المشاركة. سيستمر الإرسال تلقائيًا في الخلفية فور عودة الإشارة.';
	@override String get uploadErroVerificacaoPadrao => 'تعذّر إكمال التحقق من التقرير على الخادم.';
	@override String uploadEtapaBlocos({required Object enviados, required Object total}) => '1. جارٍ إرسال أجزاء التقرير (${enviados}/${total})';
	@override String uploadEtapaVerificacao({required Object verificados, required Object total}) => '2. جارٍ التحقق من السلامة والوسائط على الخادم (${verificados}/${total})';
	@override String get uploadBotaoCancelarEnvio => 'إلغاء الإرسال';
	@override String get uploadBotaoContinuarSegundoPlano => 'المتابعة في الخلفية';
}

// Path: relatorios.laudo
class _Translations$relatorios$laudo$ar extends Translations$relatorios$laudo$pt_BR {
	_Translations$relatorios$laudo$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get voltarPaginaAnterior => 'العودة إلى الصفحة السابقة';
	@override String get versaoResumidaSufixo => ' (نسخة مختصرة)';
	@override String get avisoResumoImpresso => 'هذا المستند هو نسخة مطبوعة. ملف PDF هذا هو ملخص تنفيذي للطباعة السريعة. التقرير الفني الكامل مع الوسائط عالية الدقة ومقاطع الفيديو والتوقيع الرقمي XML-DSig X.509 موجود في ملف EPUB 3 المقابل.';
	@override String get rotuloSessao => 'الجلسة';
	@override String get rotuloUrlCanonica => 'الرابط الأساسي';
	@override String get rotuloNome => 'الاسم';
	@override String get rotuloAssociacao => 'الجمعية';
	@override String get secaoAnexoCatalogoTitulo => 'ملحق — كتالوج المواد المشار إليها';
	@override String baixarAbrirPdfOriginal({required Object nome}) => 'تنزيل / فتح ملف PDF الأصلي (${nome})';
	@override String paginaPdfDe({required Object nome, required Object pagina, required Object total}) => '${nome} — الصفحة ${pagina} من ${total}';
	@override String altPaginaPdf({required Object pagina, required Object nome}) => 'الصفحة ${pagina} من ${nome}';
	@override String get videoNaoSuportado => 'العارض لديك لا يدعم تشغيل الفيديو.';
	@override String get altFrameInspecao => 'إطار من الفحص';
	@override String get altQrCodeVideo => 'رمز QR للفيديو';
	@override String get legendaQrCodeVideo => 'امسح الرمز لمشاهدة فيديو نقطة التثبيت هذه عبر الإنترنت';
	@override String get altQrCodeRelatorioOficial => 'رمز QR للتقرير الرسمي';
	@override String get navSumarioTitulo => 'الفهرس';
	@override String get navSumarioCabecalho => 'فهرس التنقل';
	@override String get navRelatorioVistoria => 'تقرير الفحص';
	@override String navItemMaterial({required Object nome}) => 'المادة: ${nome}';
}

// Path: wizard.seletorVideo
class _Translations$wizard$seletorVideo$ar extends Translations$wizard$seletorVideo$pt_BR {
	_Translations$wizard$seletorVideo$ar._(TranslationsAr root) : this._root = root, super.internal(root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String titulo({required Object limite}) => 'اختيار مقطع الفيديو (بحد أقصى ${limite} ث)';
	@override String descricao({required Object duracao, required Object limite}) => 'مدة الفيديو هي ${duracao}. اختر مقطعًا يصل إلى ${limite} ثانية لتضمينه في التقرير:';
	@override String get botaoConfirmar => 'تأكيد المقطع';
}

/// The flat map containing all translations for locale <ar>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsAr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'comum.sim' => 'نعم',
			'comum.nao' => 'لا',
			'comum.cancelar' => 'إلغاء',
			'comum.cancelarCaixaAlta' => 'إلغاء',
			'comum.removerCaixaAlta' => 'إزالة',
			'comum.fechar' => 'إغلاق',
			'comum.fecharCaixaAlta' => 'إغلاق',
			'comum.tentarNovamente' => 'إعادة المحاولة',
			'comum.erro' => ({required Object detalhe}) => 'خطأ: ${detalhe}',
			'comum.erroFatalBanco' => ({required Object erro}) => 'خطأ فادح أثناء قراءة قاعدة البيانات: ${erro}',
			'configuracoes.titulo' => 'الإعدادات',
			'configuracoes.seletorIdiomaTitulo' => 'لغة التطبيق',
			'configuracoes.seletorIdiomaSubtitulo' => 'يُغيّر لغة الواجهة والبروتوكولات والتقارير الجديدة',
			'configuracoes.secaoIdentidadeTitulo' => 'الحساب والهوية التشفيرية',
			'configuracoes.rotuloContaOidc' => 'حساب OIDC',
			'configuracoes.contaOidcNaoVinculada' => 'غير مرتبط (الوضع المحلي)',
			'configuracoes.rotuloFingerprintChave' => 'مفتاح ECDSA P-256',
			'configuracoes.botaoGerenciarIdentidade' => 'ربط / تعديل حساب OIDC',
			'configuracoes.secaoGovernancaTitulo' => 'الحوكمة والشروط القانونية',
			'configuracoes.termosVersaoAceita' => ({required Object versao}) => 'الإصدار المقبول: v${versao}',
			'configuracoes.termosDataAceite' => ({required Object dataHora}) => 'تاريخ الموافقة: ${dataHora}',
			'configuracoes.termosPendente' => 'الموافقة قيد الانتظار',
			'configuracoes.botaoConsultarTermos' => 'عرض الشروط وسياسة الخصوصية',
			'configuracoes.secaoComunidadeTitulo' => 'الدعم والملاحظات والمجتمع',
			'configuracoes.botaoFeedback' => 'الإبلاغ عن مشكلة أو اقتراح',
			'configuracoes.botaoWhatsapp' => 'مجتمع Aresta على WhatsApp',
			'configuracoes.botaoPortalWeb' => 'البوابة الرسمية لـ Aresta Climb',
			'configuracoes.feedback.tituloSheet' => 'ما هو موضوع ملاحظتك؟',
			'configuracoes.feedback.categoriaProtocolo' => 'البروتوكول',
			'configuracoes.feedback.categoriaAplicativo' => 'التطبيق',
			'configuracoes.feedback.hintDescricao' => 'صف المشكلة أو السؤال أو الاقتراح...',
			'configuracoes.feedback.avisoOffline' => 'يُحفظ دون اتصال ويُرسل تلقائيًا عند توفر الشبكة.',
			'configuracoes.feedback.botaoEnviar' => 'إرسال الملاحظة',
			'configuracoes.feedback.sucessoEnvio' => 'تم تسجيل الملاحظة! سيتم إرسالها فور توفر الاتصال.',
			'configuracoes.feedback.navegar' => 'تصفّح',
			'configuracoes.feedback.desenhar' => 'رسم',
			'historico.titulo' => 'السجل',
			'historico.subtitulo' => 'سجلات الصيانة المسجّلة',
			'historico.tooltipSincronizar' => 'المزامنة مع السحابة',
			'historico.metricaLogsTotais' => 'إجمالي السجلات',
			'historico.metricaUltimoLog' => 'آخر سجل',
			'historico.abaManutencoes' => 'الصيانة',
			'historico.abaMateriais' => 'المواد',
			'historico.vazioRelatorios' => 'لا توجد تقارير مسجّلة.',
			'historico.vazioMateriais' => 'لا توجد مواد مسجّلة.',
			'historico.statusEmProgresso' => 'قيد التنفيذ',
			'historico.statusGerado' => 'تم الإنشاء',
			'historico.acaoContinuar' => 'متابعة التعبئة',
			'historico.acaoAbrirRelatorio' => 'فتح التقرير',
			'historico.acaoEditar' => 'تعديل',
			'historico.acaoDuplicar' => 'إنشاء نسخة',
			'historico.acaoExcluir' => 'حذف',
			'historico.dialogoDuplicando' => 'جارٍ إنشاء نسخة من التقرير...',
			'historico.confirmarExclusaoTitulo' => 'حذف البروتوكول',
			'historico.confirmarExclusaoCorpo' => ({required Object titulo}) => 'هل أنت متأكد من رغبتك في حذف "${titulo}" نهائيًا؟',
			'historico.erroCarregarSessao' => ({required Object erro}) => 'خطأ في تحميل الجلسة: ${erro}',
			'historico.erroCriarCopia' => ({required Object erro}) => 'خطأ في إنشاء النسخة: ${erro}',
			'historico.botaoCarregarMais' => 'تحميل المزيد',
			'historico.tituloPadraoProtocolo' => 'بروتوكول',
			'identidade.contaOidcTitulo' => 'حساب الهوية التشفيرية (مطلوب)',
			'identidade.contaOidcDescricaoGoogleApple' => 'سجّل الدخول بحساب Google أو Apple لربط هويتك التقنية وتحميل ملفك الشخصي الموحّد في Aresta Climb.',
			'identidade.contaOidcDescricaoGoogle' => 'سجّل الدخول بحساب Google لربط هويتك التقنية وتحميل ملفك الشخصي الموحّد في Aresta Climb.',
			'identidade.botaoContinuarGoogle' => 'المتابعة باستخدام Google',
			'identidade.botaoContinuarApple' => 'المتابعة باستخدام Apple',
			'identidade.botaoTrocarConta' => 'تغيير',
			'identidade.botaoEscolherFoto' => 'اختيار صورة',
			'identidade.botaoUsarAvatarPadrao' => 'استخدام الصورة الرمزية الافتراضية',
			'identidade.labelNomePublico' => 'الاسم العام للعرض (Aresta Climb و Fixalog)',
			'identidade.hintNomePublico' => 'مثال: أحمد محمد / Alex Honnold',
			'identidade.avisoNomePublico' => 'سيرى المستخدمون الآخرون هذا الاسم العام في التقارير الموقّعة والمخططات والتعليقات ضمن منظومة Aresta Climb.',
			'identidade.labelAssociacao' => 'نادي / جمعية التسلق (اختياري)',
			'identidade.hintPesquisarClube' => 'ابحث عن اتحاد أو جمعية أو نادٍ...',
			'identidade.hintAssociacaoOutro' => 'مثال: UIAA',
			'identidade.opcaoNaoAssociado' => 'لست منتسبًا إلى نادٍ',
			'identidade.opcaoOutroClube' => 'أخرى',
			'identidade.segurancaHardwareTitulo' => 'أمان العتاد',
			'identidade.segurancaHardwareDescricao' => 'عند المتابعة، سيتم إنشاء مفتاح خاص من نوع ECDSA P-256 داخل الخزنة المشفّرة لهذا الجهاز وربطه بتسجيل دخولك عبر Google أو Apple (OpenPubkey). ستُوقَّع تقارير صيانتك رقميًا بنسبة ملكية قابلة للتحقق.',
			'identidade.permissoesTitulo' => 'أذونات الجهاز',
			'identidade.permissaoCamera' => 'الوصول إلى الكاميرا',
			'identidade.permissaoGps' => 'الموقع الجغرافي (GPS)',
			'identidade.botaoGerarChavesEntrar' => 'إنشاء المفاتيح والدخول',
			'identidade.erroProcessarAvatar' => 'تعذّر معالجة الصورة المحددة.',
			'identidade.erroNomeVazio' => 'تنبيه: لا يمكن أن يكون الاسم فارغًا.',
			'identidade.erroAutenticacaoObrigatoria' => 'يرجى المصادقة باستخدام Google أو Apple قبل المتابعة.',
			'identidade.erroLoginOidc' => 'تعذّر إكمال تسجيل الدخول. يرجى المحاولة مرة أخرى.',
			'identidade.erroSemConexaoOidc' => 'لا يوجد اتصال بالإنترنت. اتصل بالإنترنت لربط حسابك.',
			'identidade.erroSemContaDispositivoOidc' => 'لم يتم العثور على حساب Google على هذا الجهاز. أضف حساب Google في إعدادات الجهاز وحاول مرة أخرى.',
			'identidade.erroSalvarGenerico' => 'تعذّر حفظ الهوية. يرجى المحاولة مرة أخرى.',
			'identidade.exclusaoAgendada.titulo' => 'الحساب مجدول للحذف',
			'identidade.exclusaoAgendada.subtitulo' => ({required Object dataHora}) => 'حسابك في منظومة Aresta مجدول للحذف النهائي بدءًا من ${dataHora}.',
			'identidade.exclusaoAgendada.resumoImpacto' => 'طالما كان الحذف مجدولاً، يتم إيقاف الوصول المصادق عليه إلى Fixalog. يمكنك إلغاء الحذف الآن لاستعادة الوصول الطبيعي أو تسجيل الخروج — تبقى تقاريرك المحلية ومفاتيح ECDSA التشفيرية سليمة على هذا الجهاز.',
			'identidade.exclusaoAgendada.botaoCancelar' => 'إلغاء الحذف والعودة إلى التطبيق',
			'identidade.exclusaoAgendada.botaoSair' => 'تسجيل الخروج',
			'identidade.exclusaoAgendada.cancelando' => 'جارٍ إلغاء الحذف...',
			'identidade.exclusaoAgendada.contaJaExcluida' => 'تم حذف هذا الحساب نهائيًا ولم يعد من الممكن إعادة تفعيله. سجّل الخروج للمتابعة على هذا الجهاز.',
			'identidade.exclusaoAgendada.erroSemConexao' => 'لا يوجد اتصال بالإنترنت. اتصل بالإنترنت لإلغاء حذف الحساب.',
			'identidade.exclusaoAgendada.erroSessaoExpirada' => 'انتهت صلاحية جلستك أو تم إلغاؤها. سجّل الخروج ثم سجّل الدخول مجددًا لإلغاء الحذف.',
			'identidade.exclusaoAgendada.erroGenerico' => 'تعذّر إلغاء الحذف في الوقت الحالي. يرجى المحاولة مرة أخرى بعد قليل.',
			'navegacao.abaNovo' => 'بروتوكول جديد',
			'navegacao.abaHistorico' => 'السجل',
			'navegacao.abaConfig' => 'الإعدادات',
			'protocolos.mantenedorIndependente' => 'فني صيانة مستقل',
			'protocolos.saudacaoComNome' => ({required Object nome}) => 'رحلة موفقة، ${nome}.',
			'protocolos.saudacaoSemNome' => 'رحلة موفقة.',
			'protocolos.secaoNovoRegistro' => 'سجل صيانة جديد',
			'protocolos.botaoIniciar' => 'بدء',
			'protocolos.tagPreventivo' => 'بروتوكول وقائي',
			'protocolos.tagTecnico' => 'بروتوكول تقني',
			'protocolos.tagRegistroLivre' => 'تسجيل حر',
			'protocolos.tagCatalogoInsumos' => 'كتالوج المواد والمعدات',
			'protocolos.cardInspecaoTitulo' => 'الفحص البصري\nلنقاط التثبيت الثابتة',
			'protocolos.cardManutencaoTitulo' => 'صيانة\nنقاط التثبيت الثابتة',
			'protocolos.cardAberturaTitulo' => 'فتح مسار تسلق',
			'protocolos.cardExpressoTitulo' => 'سجل سريع\n(صور + موقع)',
			'protocolos.cardMaterialTitulo' => 'تسجيل\nالمواد',
			'relatorios.tituloPadrao' => 'تقرير تقني',
			'relatorios.assuntoEpub' => 'تقرير Fixalog التقني (EPUB 3)',
			'relatorios.geracao.tituloEmAndamento' => 'جارٍ ختم تقرير Fixalog',
			'relatorios.geracao.tituloConcluido' => 'التقرير جاهز',
			'relatorios.geracao.tituloFalha' => 'فشل الإنشاء',
			'relatorios.geracao.botaoVisualizar' => 'عرض التقرير',
			'relatorios.geracao.statusIniciando' => 'جارٍ البدء...',
			'relatorios.geracao.statusLendoDados' => 'جارٍ قراءة بيانات الجلسة...',
			'relatorios.geracao.statusProcessandoMidias' => 'جارٍ معالجة الوسائط...',
			'relatorios.geracao.statusComprimindoMidias' => ({required Object processadas, required Object total}) => 'جارٍ ضغط الصور ومقاطع الفيديو (${processadas}/${total})...',
			'relatorios.geracao.statusTranscodificandoVideos' => ({required Object processadas, required Object total}) => 'جارٍ تحويل ترميز مقاطع الفيديو (${processadas}/${total})...',
			'relatorios.geracao.statusProcessandoPdfs' => ({required Object processadas, required Object total}) => 'جارٍ معالجة مستندات PDF (${processadas}/${total})...',
			'relatorios.geracao.statusConstruindoEpub' => 'جارٍ إنشاء تقرير EPUB 3...',
			'relatorios.geracao.statusAssinandoXml' => 'جارٍ التوقيع الرقمي باستخدام XML-DSig...',
			'relatorios.geracao.statusEmpacotandoEpub' => 'جارٍ تحزيم حاوية EPUB 3...',
			'relatorios.geracao.statusSucesso' => 'تم إنشاء التقرير وتوقيعه بنجاح!',
			'relatorios.visualizador.tooltipCompartilhar' => 'مشاركة',
			'relatorios.visualizador.tooltipExportarEpub' => 'تصدير ملف EPUB',
			'relatorios.visualizador.tooltipAbrirExterno' => 'فتح خارجيًا',
			'relatorios.visualizador.botaoCompartilhar' => 'مشاركة',
			'relatorios.visualizador.carregando' => 'جارٍ تحميل التقرير...',
			'relatorios.visualizador.erroCarregar' => ({required Object erro}) => 'تعذّر تحميل التقرير:\n${erro}',
			'relatorios.visualizador.erroSemCaminho' => 'لم يتم تحديد مسار ملف EPUB أو XHTML للعرض.',
			'relatorios.visualizador.erroCompartilharEpub' => ({required Object erro}) => 'خطأ أثناء مشاركة ملف EPUB: ${erro}',
			'relatorios.visualizador.erroAbrirExterno' => ({required Object erro}) => 'خطأ أثناء فتح التطبيق الخارجي: ${erro}',
			'relatorios.visualizador.erroCompartilharLink' => ({required Object erro}) => 'خطأ أثناء مشاركة رابط الويب: ${erro}',
			'relatorios.visualizador.uploadTituloPublicando' => 'جارٍ نشر التقرير على Fixalog',
			'relatorios.visualizador.uploadTituloSemInternet' => 'لا يوجد اتصال بالإنترنت',
			'relatorios.visualizador.uploadTituloFalha' => 'تعذّر نشر التقرير',
			'relatorios.visualizador.uploadDescricaoSemInternet' => 'يلزم توفر اتصال بالإنترنت لنشر التقرير على السحابة وإنشاء رابط المشاركة. سيستمر الإرسال تلقائيًا في الخلفية فور عودة الإشارة.',
			'relatorios.visualizador.uploadErroVerificacaoPadrao' => 'تعذّر إكمال التحقق من التقرير على الخادم.',
			'relatorios.visualizador.uploadEtapaBlocos' => ({required Object enviados, required Object total}) => '1. جارٍ إرسال أجزاء التقرير (${enviados}/${total})',
			'relatorios.visualizador.uploadEtapaVerificacao' => ({required Object verificados, required Object total}) => '2. جارٍ التحقق من السلامة والوسائط على الخادم (${verificados}/${total})',
			'relatorios.visualizador.uploadBotaoCancelarEnvio' => 'إلغاء الإرسال',
			'relatorios.visualizador.uploadBotaoContinuarSegundoPlano' => 'المتابعة في الخلفية',
			'relatorios.laudo.voltarPaginaAnterior' => 'العودة إلى الصفحة السابقة',
			'relatorios.laudo.versaoResumidaSufixo' => ' (نسخة مختصرة)',
			'relatorios.laudo.avisoResumoImpresso' => 'هذا المستند هو نسخة مطبوعة. ملف PDF هذا هو ملخص تنفيذي للطباعة السريعة. التقرير الفني الكامل مع الوسائط عالية الدقة ومقاطع الفيديو والتوقيع الرقمي XML-DSig X.509 موجود في ملف EPUB 3 المقابل.',
			'relatorios.laudo.rotuloSessao' => 'الجلسة',
			'relatorios.laudo.rotuloUrlCanonica' => 'الرابط الأساسي',
			'relatorios.laudo.rotuloNome' => 'الاسم',
			'relatorios.laudo.rotuloAssociacao' => 'الجمعية',
			'relatorios.laudo.secaoAnexoCatalogoTitulo' => 'ملحق — كتالوج المواد المشار إليها',
			'relatorios.laudo.baixarAbrirPdfOriginal' => ({required Object nome}) => 'تنزيل / فتح ملف PDF الأصلي (${nome})',
			'relatorios.laudo.paginaPdfDe' => ({required Object nome, required Object pagina, required Object total}) => '${nome} — الصفحة ${pagina} من ${total}',
			'relatorios.laudo.altPaginaPdf' => ({required Object pagina, required Object nome}) => 'الصفحة ${pagina} من ${nome}',
			'relatorios.laudo.videoNaoSuportado' => 'العارض لديك لا يدعم تشغيل الفيديو.',
			'relatorios.laudo.altFrameInspecao' => 'إطار من الفحص',
			'relatorios.laudo.altQrCodeVideo' => 'رمز QR للفيديو',
			'relatorios.laudo.legendaQrCodeVideo' => 'امسح الرمز لمشاهدة فيديو نقطة التثبيت هذه عبر الإنترنت',
			'relatorios.laudo.altQrCodeRelatorioOficial' => 'رمز QR للتقرير الرسمي',
			'relatorios.laudo.navSumarioTitulo' => 'الفهرس',
			'relatorios.laudo.navSumarioCabecalho' => 'فهرس التنقل',
			'relatorios.laudo.navRelatorioVistoria' => 'تقرير الفحص',
			'relatorios.laudo.navItemMaterial' => ({required Object nome}) => 'المادة: ${nome}',
			'termos.tituloTela' => 'شروط الاستخدام والتدقيق التقني',
			'termos.erroCarregar' => 'تعذّر تحميل شروط الاستخدام المحلية. يرجى المحاولة مرة أخرى.',
			'termos.botaoTentarNovamente' => 'إعادة المحاولة',
			'termos.botaoLerPolitica' => 'قراءة سياسة الخصوصية',
			'termos.checkboxDeclaro' => 'لقد قرأت وأوافق على شروط الاستخدام وسياسة الخصوصية.',
			'termos.botaoAceitar' => 'قبول الشروط والمتابعة',
			'termos.politicaPrivacidadeTitulo' => 'سياسة الخصوصية - Fixalog',
			'wizard.passoNumero' => ({required Object numero}) => 'الخطوة ${numero}',
			'wizard.botaoVoltarPasso' => 'العودة إلى هذه الخطوة',
			'wizard.botaoConcluir' => 'إنهاء',
			'wizard.botaoSeguinte' => 'التالي',
			'wizard.botaoPular' => 'تخطي',
			'wizard.botaoConcluirLista' => ({required Object quantidade}) => 'إنهاء القائمة (${quantidade})',
			'wizard.avisoCamposObrigatorios' => 'يرجى ملء جميع الحقول المطلوبة للمتابعة.',
			'wizard.avisoPassoAnteriorObrigatorio' => 'يرجى ملء جميع الحقول المطلوبة في الخطوة السابقة للمتابعة.',
			'wizard.avisoCamposItemObrigatorios' => 'يرجى ملء الحقول المطلوبة لهذا العنصر.',
			'wizard.botaoAdicionarItem' => 'إضافة عنصر',
			'wizard.botaoAdicionarOutro' => 'إضافة عنصر آخر',
			'wizard.minimoItensObrigatorios' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n, zero: 'لا يلزم إدخال أي عنصر.', one: 'الحد الأدنى عنصر واحد مطلوب.', two: 'الحد الأدنى عنصران مطلوبان.', few: 'الحد الأدنى ${n} عناصر مطلوبة.', many: 'الحد الأدنى ${n} عنصرًا مطلوبًا.', other: 'الحد الأدنى ${n} عنصر مطلوب.', ), 
			'wizard.selecioneTipo' => 'اختر النوع',
			'wizard.botaoConfirmarItem' => 'تأكيد العنصر',
			'wizard.removerItemTitulo' => 'إزالة العنصر؟',
			'wizard.removerItemCorpo' => ({required Object item}) => 'إزالة "${item}"؟',
			'wizard.hintTexto' => 'اكتب هنا...',
			'wizard.hintTextoArea' => 'اكتب هنا... (يدعم **عريض**، *مائل*، # عنوان والقوائم)',
			'wizard.hintNumeros' => 'أرقام فقط',
			'wizard.gpsDesativado' => 'خدمة الموقع غير مفعّلة.',
			'wizard.gpsCapturado' => 'تم التقاط الإحداثيات',
			'wizard.gpsCapturar' => 'التقاط موقع GPS',
			'wizard.midiaAdicionar' => 'إضافة وسائط',
			'wizard.midiaSubVazio' => 'صور أو فيديوهات أو ملفات PDF',
			'wizard.midiaSubMais' => 'إضافة صورة أو فيديو أو ملف PDF آخر',
			'wizard.midiaPdfAnexado' => 'ملف PDF مرفق',
			'wizard.midiaVideoGravado' => 'فيديو مسجّل',
			'wizard.midiaFotoCapturada' => 'صورة ملتقطة',
			'wizard.midiaSubtituloPdf' => ({required num n, required Object nome}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n, zero: '${nome} (بدون صفحات)', one: '${nome} (صفحة واحدة)', two: '${nome} (صفحتان)', few: '${nome} (${n} صفحات)', many: '${nome} (${n} صفحة)', other: '${nome} (${n} صفحة)', ), 
			'wizard.midiaSubtituloAnexo' => ({required Object indice, required Object tipo}) => 'مرفق #${indice} (${tipo})',
			'wizard.midiaTooltipRemover' => 'إزالة الوسائط',
			'wizard.midiaProcessando' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('ar'))(n, zero: 'جارٍ معالجة الوسائط...', one: 'جارٍ معالجة الوسائط...', two: 'جارٍ معالجة ملفي وسائط...', few: 'جارٍ معالجة ${n} ملفات وسائط...', many: 'جارٍ معالجة ${n} ملف وسائط...', other: 'جارٍ معالجة ${n} ملف وسائط...', ), 
			'wizard.midiaProcessandoSub' => 'جارٍ الحفظ وحساب السلامة الرقمية في الخلفية...',
			'wizard.midiaModalTitulo' => 'إضافة وسائط (صورة أو فيديو أو PDF)',
			'wizard.midiaTirarFoto' => 'التقاط صورة بالكاميرا',
			'wizard.midiaGravarVideo' => 'تسجيل فيديو بالكاميرا',
			'wizard.midiaEscolherGaleria' => 'الاختيار من المعرض',
			'wizard.midiaEscolherGaleriaSub' => 'صور وفيديوهات',
			'wizard.midiaSelecionarPdf' => 'اختيار ملف PDF',
			'wizard.refMatVazioCatalogo' => 'لا توجد مواد مسجّلة في الكتالوج بعد.\nاضغط أدناه لتسجيل مادة جديدة.',
			'wizard.refMatVazioBloco' => 'لا توجد مواد مسجّلة في القسم 1.\nعد وأضف المواد أولاً.',
			'wizard.botaoCadastrarNovoMaterial' => 'تسجيل مادة جديدة',
			'wizard.conclusaoTitulo' => 'اكتمل البروتوكول',
			'wizard.conclusaoSubtitulo' => 'تم جمع جميع البيانات دون اتصال بالإنترنت.\nالسجل جاهز للتوقيع والتصدير.',
			'wizard.botaoGerarRelatorio' => 'إنشاء التقرير',
			'wizard.erroGerarRelatorio' => ({required Object erro}) => 'خطأ في إنشاء التقرير: ${erro}',
			'wizard.tipoConteudoNaoSuportado' => 'نوع المحتوى غير مدعوم',
			'wizard.tipoCampoNaoImplementado' => ({required Object tipo}) => 'نوع الحقل غير مطبّق: ${tipo}',
			'wizard.tituloPadraoRelatorioFixalog' => 'تقرير Fixalog',
			'wizard.sufixoCopia' => 'نسخة',
			'wizard.seletorVideo.titulo' => ({required Object limite}) => 'اختيار مقطع الفيديو (بحد أقصى ${limite} ث)',
			'wizard.seletorVideo.descricao' => ({required Object duracao, required Object limite}) => 'مدة الفيديو هي ${duracao}. اختر مقطعًا يصل إلى ${limite} ثانية لتضمينه في التقرير:',
			'wizard.seletorVideo.botaoConfirmar' => 'تأكيد المقطع',
			_ => null,
		};
	}
}
