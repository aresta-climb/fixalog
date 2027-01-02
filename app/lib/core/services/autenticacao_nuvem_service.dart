// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../contratos/identidade_perfil.g.dart';
import '../contratos/midia_perfil.g.dart';
import '../contratos/perfil.g.dart';
import '../l10n/resolvedor_idioma.dart';
import 'coordenador_carencia_exclusao.dart';
import 'crypto_service.dart';
import 'providers.dart';
import 'registro_logger.dart';
import 'servico_app_check.dart';

const String _alfabetoBase62 =
    '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

/// Gera um identificador público NanoID Base62 de 14 caracteres criptograficamente seguro.
String gerarAutorIdPublicoNanoId14() {
  final rng = Random.secure();
  final buffer = StringBuffer();
  for (var i = 0; i < 14; i++) {
    buffer.write(_alfabetoBase62[rng.nextInt(_alfabetoBase62.length)]);
  }
  return buffer.toString();
}

/// Provedores OIDC exclusivos suportados pelo Fixalog (sem magic link por e-mail).
enum ProvedorOidc {
  google('google'),
  apple('apple');

  final String valor;
  const ProvedorOidc(this.valor);

  static ProvedorOidc deString(String valor) {
    return ProvedorOidc.values.firstWhere(
      (p) => p.valor == valor.trim().toLowerCase(),
      orElse: () => ProvedorOidc.google,
    );
  }
}

/// Exceção lançada quando o usuário fecha ou cancela voluntariamente o modal nativo de login OIDC.
class ExcecaoAutenticacaoCancelada implements Exception {
  final String mensagem;

  const ExcecaoAutenticacaoCancelada([
    this.mensagem = 'Autenticação cancelada pelo usuário.',
  ]);

  @override
  String toString() => mensagem;
}

/// Exceção operacional lançada em falhas do canal nativo OIDC ou respostas de erro HTTP do Supabase GoTrue/PostgREST.
class ExcecaoAutenticacaoOidc implements ExcecaoComStatusHttp {
  final String mensagem;

  @override
  final int? statusCode;

  final String? codigoErroServidor;
  final String? codigoErroNativo;
  final bool semCredencialDispositivo;
  final bool sessaoRevogada;
  final bool contaEmCarencia;
  final Uri? uri;

  const ExcecaoAutenticacaoOidc(
    this.mensagem, {
    this.statusCode,
    this.codigoErroServidor,
    this.codigoErroNativo,
    this.semCredencialDispositivo = false,
    this.sessaoRevogada = false,
    this.contaEmCarencia = false,
    this.uri,
  });

  @override
  String toString() {
    if (uri != null) {
      return 'ExcecaoAutenticacaoOidc: $mensagem, uri = $uri';
    }
    return 'ExcecaoAutenticacaoOidc: $mensagem';
  }
}

/// Dados retornados pelo provedor OIDC + Supabase (`signInWithIdToken`) e `public.perfis` durante o login.
class CredencialOidcBruta {
  final String userId;
  final String autorIdPublico;
  final String email;
  final ProvedorOidc provedor;
  final String nomeCompleto;
  final String clubeAssociacao;
  final String? avatarUrl;
  final String jwtSupabase;
  final String? refreshToken;
  final String idTokenOidc;
  final bool perfilExisteNoServidor;
  final DateTime? exclusaoAgendadaEm;
  final String? idiomaPreferido;

  const CredencialOidcBruta({
    required this.userId,
    this.autorIdPublico = '',
    required this.email,
    required this.provedor,
    required this.nomeCompleto,
    this.clubeAssociacao = '',
    this.avatarUrl,
    required this.jwtSupabase,
    this.refreshToken,
    required this.idTokenOidc,
    this.perfilExisteNoServidor = false,
    this.exclusaoAgendadaEm,
    this.idiomaPreferido,
  });
}

/// Representa a sessão autenticada do usuário na nuvem vinculada à chave ECDSA local e ao `public.perfis`.
class SessaoUsuarioNuvem {
  final String userId;
  final String autorIdPublico;
  final String email;
  final ProvedorOidc provedor;
  final String nomeCompleto;
  final String clubeAssociacao;
  final String? avatarUrl;
  final String jwtSupabase;
  final String? refreshToken;
  final String atestadoOidcJwt;
  final String fingerprintChavePublica;
  final DateTime? exclusaoAgendadaEm;
  final bool perfilExisteNoServidor;

  const SessaoUsuarioNuvem({
    required this.userId,
    this.autorIdPublico = '',
    required this.email,
    required this.provedor,
    required this.nomeCompleto,
    required this.clubeAssociacao,
    this.avatarUrl,
    required this.jwtSupabase,
    this.refreshToken,
    required this.atestadoOidcJwt,
    required this.fingerprintChavePublica,
    this.exclusaoAgendadaEm,
    this.perfilExisteNoServidor = false,
  });

  /// Indica se a conta está em período de carência reversível de 7 dias para exclusão definitiva.
  bool get estaEmCarenciaExclusao => exclusaoAgendadaEm != null;

  SessaoUsuarioNuvem copiarCom({
    String? autorIdPublico,
    String? nomeCompleto,
    String? clubeAssociacao,
    String? avatarUrl,
    bool limparAvatarUrl = false,
    String? jwtSupabase,
    String? refreshToken,
    DateTime? exclusaoAgendadaEm,
    bool limparExclusaoAgendadaEm = false,
    bool? perfilExisteNoServidor,
  }) {
    return SessaoUsuarioNuvem(
      userId: userId,
      autorIdPublico: autorIdPublico ?? this.autorIdPublico,
      email: email,
      provedor: provedor,
      nomeCompleto: nomeCompleto ?? this.nomeCompleto,
      clubeAssociacao: clubeAssociacao ?? this.clubeAssociacao,
      avatarUrl: limparAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      jwtSupabase: jwtSupabase ?? this.jwtSupabase,
      refreshToken: refreshToken ?? this.refreshToken,
      atestadoOidcJwt: atestadoOidcJwt,
      fingerprintChavePublica: fingerprintChavePublica,
      exclusaoAgendadaEm: limparExclusaoAgendadaEm
          ? null
          : (exclusaoAgendadaEm ?? this.exclusaoAgendadaEm),
      perfilExisteNoServidor:
          perfilExisteNoServidor ?? this.perfilExisteNoServidor,
    );
  }

  Map<String, String?> paraMapa() {
    return {
      'user_id': userId,
      'autor_id_publico': autorIdPublico,
      'email': email,
      'provedor': provedor.valor,
      'nome_completo': nomeCompleto,
      'clube_associacao': clubeAssociacao,
      'avatar_url': avatarUrl,
      'jwt_supabase': jwtSupabase,
      'refresh_token': refreshToken,
      'atestado_oidc_jwt': atestadoOidcJwt,
      'fingerprint_chave_publica': fingerprintChavePublica,
      'exclusao_agendada_em': exclusaoAgendadaEm?.toUtc().toIso8601String(),
      'perfil_existe_no_servidor': perfilExisteNoServidor ? 'true' : 'false',
    };
  }

  factory SessaoUsuarioNuvem.deMapa(Map<String, dynamic> mapa) {
    final idBruto = (mapa['autor_id_publico'] as String?)?.trim() ?? '';
    final refreshBruto = (mapa['refresh_token'] as String?)?.trim();
    final nomeCompleto = (mapa['nome_completo'] as String?) ?? '';
    final perfilExisteBruto = mapa['perfil_existe_no_servidor'] as String?;
    final perfilExisteNoServidor = perfilExisteBruto != null
        ? perfilExisteBruto == 'true'
        : nomeCompleto.trim().isNotEmpty;
    final exclusaoBruta = mapa['exclusao_agendada_em'];
    DateTime? exclusaoAgendadaEm;
    if (exclusaoBruta != null) {
      if (exclusaoBruta is! String) {
        throw const FormatException(
          'Campo exclusao_agendada_em persistido deve ser String ISO-8601 UTC.',
        );
      }
      exclusaoAgendadaEm =
          CoordenadorCarenciaExclusao.parseTimestampUtcObrigatorio(
            exclusaoBruta,
          );
    }
    return SessaoUsuarioNuvem(
      userId: (mapa['user_id'] as String?) ?? '',
      autorIdPublico: validarAutorIdPublico(idBruto)
          ? idBruto
          : gerarAutorIdPublicoNanoId14(),
      email: (mapa['email'] as String?) ?? '',
      provedor: ProvedorOidc.deString((mapa['provedor'] as String?) ?? 'google'),
      nomeCompleto: nomeCompleto,
      clubeAssociacao: (mapa['clube_associacao'] as String?) ?? '',
      avatarUrl: (mapa['avatar_url'] as String?)?.trim(),
      jwtSupabase: (mapa['jwt_supabase'] as String?) ?? '',
      refreshToken: (refreshBruto != null && refreshBruto.isNotEmpty)
          ? refreshBruto
          : null,
      atestadoOidcJwt: (mapa['atestado_oidc_jwt'] as String?) ?? '',
      fingerprintChavePublica:
          (mapa['fingerprint_chave_publica'] as String?) ?? '',
      exclusaoAgendadaEm: exclusaoAgendadaEm,
      perfilExisteNoServidor: perfilExisteNoServidor,
    );
  }
}

/// Serviço responsável pela autenticação OIDC (Sign in with Google e Sign in with Apple)
/// com vínculo criptográfico OpenPubkey (`nonce` da chave pública ECDSA local),
/// reconciliação *fail-closed* de carência de exclusão (PEA-0036), sincronização unificada
/// com `public.perfis` / Cloudflare R2 e Firebase App Check.
class AutenticacaoNuvemService {
  static const String _chaveSessaoJson = 'fixalog_sessao_nuvem_json';

  /// Indica se [token] representa um token JWT não-vazio do Firebase App Check.
  static bool possuiTokenAppCheckReal(String? token) {
    return token != null && token.trim().isNotEmpty;
  }

  /// URL padrão do projeto Supabase compartilhado (`aresta`) importada de `aresta_api`.
  static const String urlSupabasePadrao = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: urlServidorPadraoPerfil,
  );

  /// Publishable key pública padrão do projeto Supabase (`aresta`) exigida no cabeçalho `apikey` do gateway.
  static const String chaveAnonSupabasePadrao = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_-pmZpZIRey5ukpGubgzVwg_fT_qKRJN',
  );

  /// Web Client ID do Google Cloud Console para emissão de `id_token` via Credential Manager.
  static const String idClienteWebGooglePadrao = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '1025411452942-l2dbk6vrt52di1ql7lm4u65i0ndvodes.apps.googleusercontent.com',
  );

  /// iOS Client ID do Google Cloud Console para fluxo OAuth nativo no iOS.
  static const String idClienteIosGooglePadrao = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
    defaultValue:
        '1025411452942-eimt7ppo50n2ctur5r8ag4trk1mlo999.apps.googleusercontent.com',
  );

  /// URL ativa do Supabase GoTrue/PostgREST (permite apontar para servidor local em testes).
  static String urlSupabaseAtiva = urlSupabasePadrao;

  /// URL ativa do endpoint Cloudflare R2 de mídia de perfil (auto-roteada em loopback de testes).
  static String? urlMidiaPerfilOverride;

  /// Canal nativo (iOS `ASAuthorizationAppleIDProvider` / Android `CredentialManager`) para login OIDC.
  static const MethodChannel canalAutenticacaoNativa = MethodChannel(
    'com.arestaclimb.fixalog/autenticacao_nativa',
  );

  static const FlutterSecureStorage _armazenamentoPadrao = FlutterSecureStorage(
    iOptions: IOSOptions(
      synchronizable: true,
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  final CryptoService _cryptoService;
  final FlutterSecureStorage _secureStorage;
  final Future<CredencialOidcBruta> Function(
    ProvedorOidc provedor,
    String rawNonce,
  ) _autenticadorOidc;
  final Future<String?> Function() _provedorTokenAppCheck;
  final Future<void> Function(
    String nomeCompleto,
    String clubeAssociacao,
  )? _sincronizadorPerfilRemoto;
  final CoordenadorCarenciaExclusao _coordenador;
  final RegistroLogger _logger;
  final ({String codigoIdioma, bool explicito}) Function()?
      _provedorIdiomaLocal;
  final Future<void> Function(String codigoIdiomaRemoto)? _aoAdotarIdiomaRemoto;

  final ValueNotifier<SessaoUsuarioNuvem?> _sessaoNotifier =
      ValueNotifier<SessaoUsuarioNuvem?>(null);
  final ValueNotifier<bool> _contaJaExcluidaNotifier = ValueNotifier<bool>(
    false,
  );
  int _geracaoSessao = 0;
  Future<SessaoUsuarioNuvem?>? _reconciliacaoEmVoo;

  AutenticacaoNuvemService({
    CryptoService? cryptoService,
    FlutterSecureStorage? secureStorage,
    Future<CredencialOidcBruta> Function(
      ProvedorOidc provedor,
      String rawNonce,
    )? autenticadorOidc,
    Future<String?> Function()? provedorTokenAppCheck,
    Future<void> Function(
      String nomeCompleto,
      String clubeAssociacao,
    )? sincronizadorPerfilRemoto,
    CoordenadorCarenciaExclusao? coordenador,
    RegistroLogger? logger,
    ({String codigoIdioma, bool explicito}) Function()? provedorIdiomaLocal,
    Future<void> Function(String codigoIdiomaRemoto)? aoAdotarIdiomaRemoto,
  }) : _cryptoService = cryptoService ?? CryptoService(),
       _secureStorage = secureStorage ?? _armazenamentoPadrao,
       _autenticadorOidc = autenticadorOidc ?? _autenticadorOidcPadrao,
       _provedorTokenAppCheck =
           provedorTokenAppCheck ?? _provedorAppCheckPadrao,
       _sincronizadorPerfilRemoto = sincronizadorPerfilRemoto,
       _logger = logger ?? RegistroLogger.instancia,
       _coordenador =
           coordenador ??
           CoordenadorCarenciaExclusao(
             logger: logger ?? RegistroLogger.instancia,
           ),
       _provedorIdiomaLocal = provedorIdiomaLocal,
       _aoAdotarIdiomaRemoto = aoAdotarIdiomaRemoto;

  /// Notificador reativo da sessão autenticada atual (ou `null` quando desautenticado).
  ValueListenable<SessaoUsuarioNuvem?> get sessaoListenable => _sessaoNotifier;

  /// Notificador reativo indicando que a conta em carência já foi purgada definitivamente (`PT404` ou `GET []`).
  ValueListenable<bool> get contaJaExcluidaListenable =>
      _contaJaExcluidaNotifier;

  /// Publica a [sessao] atual no notificador reativo para uso interno e subclasses de teste.
  @protected
  void publicarSessaoReativa(SessaoUsuarioNuvem? sessao) {
    _sessaoNotifier.value = sessao;
  }

  /// Atualiza o sinalizador de conta já excluída para uso interno e subclasses de teste.
  @protected
  void publicarContaJaExcluida(bool jaExcluida) {
    _contaJaExcluidaNotifier.value = jaExcluida;
  }

  static final RegExp _padraoLoopbackTeste = RegExp(
    r'^http://(127\.0\.0\.1|10\.0\.2\.2|localhost)(:|/|$)',
  );

  static String _resolverUrlMidiaPerfil(String baseSupabase) {
    final override = urlMidiaPerfilOverride?.trim() ?? '';
    if (override.isNotEmpty) {
      return override.replaceAll(RegExp(r'/+$'), '');
    }
    if (_padraoLoopbackTeste.hasMatch(baseSupabase)) {
      return baseSupabase.replaceAll(RegExp(r'/+$'), '');
    }
    return urlServidorPadraoMidiaPerfil;
  }

  /// Converte bytes arbitrários de imagem para `512x512` WebP (`q=80`, `<= 512 KB`) fora da thread de UI.
  static Future<Uint8List> converterImagemParaAvatarWebp(
    Uint8List bytesOriginais, {
    Future<Uint8List> Function(Uint8List)? compressorCustomizado,
  }) async {
    if (validarAssinaturaWebp(bytesOriginais) &&
        bytesOriginais.length <= limiteBytesAvatarWebp) {
      return bytesOriginais;
    }
    try {
      final convertidos = compressorCustomizado != null
          ? await compressorCustomizado(bytesOriginais)
          : await FlutterImageCompress.compressWithList(
              bytesOriginais,
              minWidth: tamanhoAvatarPx,
              minHeight: tamanhoAvatarPx,
              quality: qualidadeAvatarWebp,
              format: CompressFormat.webp,
              autoCorrectionAngle: true,
            );
      if (convertidos.isNotEmpty) {
        return convertidos;
      }
    } catch (e) {
      RegistroLogger.instancia.logAviso(
        'Compressor nativo indisponível ao converter avatar para WebP: $e',
      );
    }
    return bytesOriginais;
  }

  /// Realiza a troca de um `id_token` OIDC (Google ou Apple) por uma sessão JWT do Supabase GoTrue
  /// (`POST /auth/v1/token?grant_type=id_token`) e consulta `public.perfis` em modo estritamente *fail-closed*.
  static Future<CredencialOidcBruta> trocarIdTokenNoSupabase({
    required ProvedorOidc provedor,
    required String idToken,
    required String rawNonce,
    String nomeInicial = '',
    String emailInicial = '',
    String? fotoInicial,
    String? urlSupabase,
    String chaveAnonSupabase = chaveAnonSupabasePadrao,
  }) async {
    final client = HttpClient();
    try {
      final base = (urlSupabase ?? urlSupabaseAtiva).replaceAll(
        RegExp(r'/+$'),
        '',
      );
      final uri = Uri.parse('$base$rotaTrocarTokenAuth?grant_type=id_token');
      final req = await client.postUrl(uri);
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('apikey', chaveAnonSupabase);
      final payloadOidc = RequisicaoIdTokenOidcAuth(
        provider: provedor.valor,
        idToken: idToken,
        nonce: rawNonce,
      );
      req.add(utf8.encode(jsonEncode(payloadOidc.toJson())));
      final res = await req.close();
      final corpo = await utf8.decoder.bind(res).join();
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw ExcecaoAutenticacaoOidc(
          'Falha ao autenticar no Supabase (${res.statusCode}): $corpo',
          statusCode: res.statusCode,
          codigoErroServidor: CoordenadorCarenciaExclusao.extrairCodigoErroJson(
            corpo,
          ),
          uri: uri,
        );
      }
      final dados = jsonDecode(corpo) as Map<String, dynamic>;
      final accessToken = (dados['access_token'] as String?) ?? '';
      final refreshTokenBruto = (dados['refresh_token'] as String?)?.trim();
      final refreshToken =
          (refreshTokenBruto != null && refreshTokenBruto.isNotEmpty)
          ? refreshTokenBruto
          : null;
      final usuario =
          (dados['user'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
      final metadados =
          (usuario['user_metadata'] as Map<String, dynamic>?) ??
          const <String, dynamic>{};
      final userId = (usuario['id'] as String?) ?? '';
      final email = (usuario['email'] as String?) ?? emailInicial;
      final autorIdMeta =
          (metadados['autor_id_publico'] as String?)?.trim() ?? '';
      final nomePublicoMeta =
          (metadados['autor_nome_publico'] as String?)?.trim() ?? '';
      final clubeMeta =
          (metadados['clube_associacao'] as String?)?.trim() ?? '';
      final avatarMeta =
          ((metadados['avatar_url'] ?? metadados['picture']) as String?)
              ?.trim();
      final nomeMeta =
          (metadados['full_name'] as String?) ??
          (metadados['name'] as String?) ??
          '';

      var perfilRemoto = const DadosPerfilRemoto.vazio();
      if (userId.isNotEmpty && accessToken.isNotEmpty) {
        final coordenador = CoordenadorCarenciaExclusao();
        perfilRemoto = await coordenador.consultarPerfilFailClosed(
          baseSupabase: base,
          chaveAnonSupabase: chaveAnonSupabase,
          jwtSupabase: accessToken,
          userId: userId,
          clientExistente: client,
        );
      }

      final existeNoServidor =
          perfilRemoto.existeNoServidor &&
          perfilRemoto.autorNomePublico.isNotEmpty;

      final autorIdEfetivo = validarAutorIdPublico(perfilRemoto.autorIdPublico)
          ? perfilRemoto.autorIdPublico
          : (validarAutorIdPublico(autorIdMeta)
                ? autorIdMeta
                : gerarAutorIdPublicoNanoId14());

      var nomeEfetivo = '';
      for (final candidato in <String>[
        perfilRemoto.autorNomePublico,
        nomePublicoMeta,
        nomeInicial.trim(),
        nomeMeta.trim(),
      ]) {
        if (candidato.isNotEmpty) {
          nomeEfetivo = candidato;
          break;
        }
      }

      final clubeEfetivo = existeNoServidor
          ? perfilRemoto.clubeAssociacao
          : clubeMeta;
      final avatarEfetivo = existeNoServidor
          ? perfilRemoto.avatarUrl
          : (perfilRemoto.avatarUrl ?? avatarMeta ?? fotoInicial);

      return CredencialOidcBruta(
        userId: userId,
        autorIdPublico: autorIdEfetivo,
        email: email,
        provedor: provedor,
        nomeCompleto: nomeEfetivo,
        clubeAssociacao: clubeEfetivo,
        avatarUrl: (avatarEfetivo != null && avatarEfetivo.isNotEmpty)
            ? avatarEfetivo
            : null,
        jwtSupabase: accessToken,
        refreshToken: refreshToken,
        idTokenOidc: idToken,
        perfilExisteNoServidor: existeNoServidor,
        exclusaoAgendadaEm: perfilRemoto.exclusaoAgendadaEm,
        idiomaPreferido: perfilRemoto.idiomaPreferido,
      );
    } finally {
      client.close(force: true);
    }
  }

  static Future<CredencialOidcBruta> _autenticadorOidcPadrao(
    ProvedorOidc provedor,
    String rawNonce,
  ) async {
    final metodo = provedor == ProvedorOidc.apple
        ? 'solicitarIdTokenApple'
        : 'solicitarIdTokenGoogle';
    final Map<String, dynamic>? respostaNativa;
    try {
      respostaNativa = await canalAutenticacaoNativa
          .invokeMapMethod<String, dynamic>(metodo, <String, dynamic>{
            'rawNonce': rawNonce,
            'webClientId': idClienteWebGooglePadrao,
            'iosClientId': idClienteIosGooglePadrao,
          });
    } on PlatformException catch (e) {
      throw ExcecaoAutenticacaoOidc(
        'Falha no canal nativo OIDC (${provedor.valor}): ${e.message ?? e.code}',
      );
    } on MissingPluginException {
      throw ExcecaoAutenticacaoOidc(
        'Canal nativo de autenticação OIDC indisponível para ${provedor.valor}.',
      );
    }

    if (respostaNativa == null) {
      throw ExcecaoAutenticacaoOidc(
        'O seletor nativo de contas (${provedor.valor}) não retornou credenciais.',
      );
    }
    if (respostaNativa['cancelado'] == true) {
      throw const ExcecaoAutenticacaoCancelada();
    }
    final erroCodigoNativo =
        (respostaNativa['erroCodigo'] as String?)?.trim() ?? '';
    if (erroCodigoNativo.isNotEmpty) {
      final erroMensagemNativa =
          (respostaNativa['erroMensagem'] as String?)?.trim() ?? '';
      final semCredencial =
          erroCodigoNativo == 'sem_credencial_dispositivo' ||
          erroMensagemNativa.toLowerCase().contains('no credentials available');
      final detalhe = erroMensagemNativa.isNotEmpty
          ? '$erroCodigoNativo: $erroMensagemNativa'
          : erroCodigoNativo;
      throw ExcecaoAutenticacaoOidc(
        'Falha no canal nativo OIDC (${provedor.valor}) [$detalhe]',
        codigoErroNativo: erroCodigoNativo,
        semCredencialDispositivo: semCredencial,
      );
    }

    final idTokenNativo = (respostaNativa['idToken'] as String?)?.trim() ?? '';
    if (idTokenNativo.isEmpty) {
      throw ExcecaoAutenticacaoOidc(
        'O provedor nativo (${provedor.valor}) retornou um id_token vazio.',
      );
    }
    final nomeCompletoBruto =
        (respostaNativa['nomeCompleto'] as String?)?.trim() ?? '';
    final nomeNativo = nomeCompletoBruto.isNotEmpty
        ? nomeCompletoBruto
        : ((respostaNativa['nomeExibicao'] as String?)?.trim() ?? '');
    final emailNativo = (respostaNativa['email'] as String?)?.trim() ?? '';
    final fotoNativa = (respostaNativa['fotoUrl'] as String?)?.trim();
    return trocarIdTokenNoSupabase(
      provedor: provedor,
      idToken: idTokenNativo,
      rawNonce: rawNonce,
      nomeInicial: nomeNativo,
      emailInicial: emailNativo,
      fotoInicial: fotoNativa,
    );
  }

  static Future<String?> _provedorAppCheckPadrao() {
    return ServicoAppCheck.instancia.obterToken();
  }

  /// Valida que o `id_token` OIDC recebido contém o claim `nonce` correspondente
  /// ao `rawNonce` (`sha256(public_key_pem)`) ou `sha256(rawNonce)`.
  static bool validarNonceNoIdToken({
    required String idTokenOidc,
    required String rawNonceEsperado,
  }) {
    final partes = idTokenOidc.trim().split('.');
    if (partes.length != 3) {
      return false;
    }
    try {
      final payloadJson = utf8.decode(
        base64Url.decode(base64Url.normalize(partes[1])),
      );
      final mapa = jsonDecode(payloadJson);
      if (mapa is! Map<String, dynamic>) {
        return false;
      }
      final nonceClaim = mapa['nonce'] as String?;
      if (nonceClaim == null || nonceClaim.isEmpty) {
        return false;
      }
      final hashDoRawNonce = sha256
          .convert(utf8.encode(rawNonceEsperado))
          .toString();
      return nonceClaim == rawNonceEsperado || nonceClaim == hashDoRawNonce;
    } on FormatException {
      return false;
    }
  }

  /// Carrega a sessão persistida no `FlutterSecureStorage` e sincroniza [sessaoListenable].
  Future<SessaoUsuarioNuvem?> carregarSessaoInicial() async {
    final sessao = await obterSessaoAtual();
    _sessaoNotifier.value = sessao;
    return sessao;
  }

  Future<void> _aplicarInteroperabilidadeIdiomaAposLeituraRemota(
    String? idiomaRemoto,
  ) async {
    final provedor = _provedorIdiomaLocal;
    if (provedor == null) {
      return;
    }
    final local = provedor();
    if (!local.explicito) {
      if (idiomaRemoto != null) {
        if (ResolvedorIdioma.extrairCodigoPrimarioSuportado(idiomaRemoto) !=
            null) {
          await _aoAdotarIdiomaRemoto?.call(idiomaRemoto);
        }
        return;
      }
      await sincronizarIdiomaPreferido(
        local.codigoIdioma,
        possuiPreferenciaExplicitaLocal: false,
      );
      return;
    }
    if (idiomaRemoto != local.codigoIdioma) {
      await sincronizarIdiomaPreferido(
        local.codigoIdioma,
        possuiPreferenciaExplicitaLocal: true,
      );
    }
  }

  /// Realiza o login OIDC (Google ou Apple) injetando o `rawNonce` da chave pública
  /// ECDSA local (gerada ou restaurada do cofre E2EE do SO) e persiste o atestado OIDC.
  Future<SessaoUsuarioNuvem> entrarComProvedorOidc(
    ProvedorOidc provedor,
  ) async {
    final rawNonce = await _cryptoService.calcularRawNonceChavePublica();
    final credencial = await _autenticadorOidc(provedor, rawNonce);

    if (!validarNonceNoIdToken(
      idTokenOidc: credencial.idTokenOidc,
      rawNonceEsperado: rawNonce,
    )) {
      throw const FormatException(
        'O id_token OIDC retornado não contém o nonce criptográfico esperado da chave pública.',
      );
    }

    await _cryptoService.salvarAtestadoOidcJwt(credencial.idTokenOidc);

    final nomeEfetivo = credencial.nomeCompleto.trim();
    final clubeEfetivo = credencial.clubeAssociacao.trim();
    if (nomeEfetivo.isNotEmpty) {
      await _cryptoService.generateX509Certificate(
        nomeEfetivo,
        clubeAssociacao: clubeEfetivo,
      );
    }

    final autorId = validarAutorIdPublico(credencial.autorIdPublico)
        ? credencial.autorIdPublico
        : gerarAutorIdPublicoNanoId14();

    final sessao = SessaoUsuarioNuvem(
      userId: credencial.userId,
      autorIdPublico: autorId,
      email: credencial.email,
      provedor: credencial.provedor,
      nomeCompleto: nomeEfetivo,
      clubeAssociacao: clubeEfetivo,
      avatarUrl: credencial.avatarUrl,
      jwtSupabase: credencial.jwtSupabase,
      refreshToken: credencial.refreshToken,
      atestadoOidcJwt: credencial.idTokenOidc,
      fingerprintChavePublica: rawNonce,
      exclusaoAgendadaEm: credencial.exclusaoAgendadaEm,
      perfilExisteNoServidor: credencial.perfilExisteNoServidor,
    );

    _geracaoSessao++;
    _contaJaExcluidaNotifier.value = false;
    await _secureStorage.write(
      key: _chaveSessaoJson,
      value: jsonEncode(sessao.paraMapa()),
    );
    _sessaoNotifier.value = sessao;

    if (!sessao.estaEmCarenciaExclusao && credencial.perfilExisteNoServidor) {
      unawaited(
        _aplicarInteroperabilidadeIdiomaAposLeituraRemota(
          credencial.idiomaPreferido,
        ),
      );
    }

    return sessao;
  }

  /// Re-vincula uma chave privada ECDSA local pré-existente (ou recém-restaurada)
  /// a um novo `id_token` OIDC com o `nonce` correspondente.
  Future<SessaoUsuarioNuvem> vincularChaveLocalAoProvedorOidc(
    ProvedorOidc provedor,
  ) {
    return entrarComProvedorOidc(provedor);
  }

  bool _mesmaSessao(int geracaoInicial, String userIdInicial) {
    return _geracaoSessao == geracaoInicial &&
        _sessaoNotifier.value?.userId == userIdInicial;
  }

  Future<void> _limparSessaoLocalPorRevogacao({
    required int geracaoInicial,
    required String userIdInicial,
    required String motivo,
  }) async {
    if (!_mesmaSessao(geracaoInicial, userIdInicial)) {
      return;
    }
    _geracaoSessao++;
    _logger.logAviso(motivo);
    await _secureStorage.delete(key: _chaveSessaoJson);
    _contaJaExcluidaNotifier.value = false;
    _sessaoNotifier.value = null;
  }

  Future<ResultadoRenovacaoSessao?> _renovarEPersistirTokens({
    required String baseSupabase,
    required int geracaoInicial,
    required String userIdInicial,
    required String? refreshTokenAtual,
    required bool limparSessaoSeRevogada,
    required String contexto,
  }) async {
    if (refreshTokenAtual == null || refreshTokenAtual.isEmpty) {
      final motivo = 'Sessão expirada (401) em $contexto sem refresh_token.';
      if (limparSessaoSeRevogada) {
        await _limparSessaoLocalPorRevogacao(
          geracaoInicial: geracaoInicial,
          userIdInicial: userIdInicial,
          motivo: motivo,
        );
      } else {
        _logger.logAviso(motivo);
      }
      return null;
    }
    try {
      final renovado = await _coordenador.renovarTokenComRefreshToken(
        baseSupabase: baseSupabase,
        chaveAnonSupabase: chaveAnonSupabasePadrao,
        refreshToken: refreshTokenAtual,
      );
      if (_mesmaSessao(geracaoInicial, userIdInicial) &&
          _sessaoNotifier.value != null) {
        final comTokensRotacionados = _sessaoNotifier.value!.copiarCom(
          jwtSupabase: renovado.accessToken,
          refreshToken: renovado.refreshToken,
        );
        await _secureStorage.write(
          key: _chaveSessaoJson,
          value: jsonEncode(comTokensRotacionados.paraMapa()),
        );
        _sessaoNotifier.value = comTokensRotacionados;
      }
      return renovado;
    } on ExcecaoAutenticacaoOidc catch (e) {
      if (e.sessaoRevogada) {
        final motivo =
            'Sessão revogada em $contexto (${e.codigoErroServidor ?? e.statusCode}).';
        if (limparSessaoSeRevogada) {
          await _limparSessaoLocalPorRevogacao(
            geracaoInicial: geracaoInicial,
            userIdInicial: userIdInicial,
            motivo: motivo,
          );
        } else {
          _logger.logAviso(motivo);
        }
        return null;
      }
      rethrow;
    }
  }

  /// Reconcilia a sessão autenticada com `public.perfis` de forma coalescida (*single-flight*),
  /// renovando o JWT via `refresh_token` em `401`, limpando apenas a sessão local em revogação
  /// definitiva (`logAviso`, sem Sentry) e preservando carência em cache exclusivamente offline.
  Future<SessaoUsuarioNuvem?> reconciliarSessaoEPerfil({
    bool forcarRenovacaoToken = false,
  }) {
    final emVoo = _reconciliacaoEmVoo;
    if (emVoo != null) {
      return emVoo;
    }
    final futuro = _executarReconciliacao(
      forcarRenovacaoToken: forcarRenovacaoToken,
    );
    _reconciliacaoEmVoo = futuro;
    return futuro.whenComplete(() {
      if (identical(_reconciliacaoEmVoo, futuro)) {
        _reconciliacaoEmVoo = null;
      }
    });
  }

  Future<SessaoUsuarioNuvem?> _executarReconciliacao({
    required bool forcarRenovacaoToken,
  }) async {
    final atual = _sessaoNotifier.value ?? await obterSessaoAtual();
    if (atual == null) {
      return null;
    }
    _sessaoNotifier.value = atual;
    final geracaoInicial = _geracaoSessao;
    final userIdInicial = atual.userId;
    final base = urlSupabaseAtiva.replaceAll(RegExp(r'/+$'), '');
    var jwtAtivo = atual.jwtSupabase;
    var refreshAtivo = atual.refreshToken;

    Future<bool> renovarToken() async {
      final renovado = await _renovarEPersistirTokens(
        baseSupabase: base,
        geracaoInicial: geracaoInicial,
        userIdInicial: userIdInicial,
        refreshTokenAtual: refreshAtivo,
        limparSessaoSeRevogada: true,
        contexto: 'reconciliação',
      );
      if (renovado == null) {
        return false;
      }
      jwtAtivo = renovado.accessToken;
      refreshAtivo = renovado.refreshToken;
      return true;
    }

    try {
      if (forcarRenovacaoToken) {
        final renovou = await renovarToken();
        if (!renovou) {
          return null;
        }
      }

      DadosPerfilRemoto perfil;
      try {
        perfil = await _coordenador.consultarPerfilFailClosed(
          baseSupabase: base,
          chaveAnonSupabase: chaveAnonSupabasePadrao,
          jwtSupabase: jwtAtivo,
          userId: atual.userId,
        );
      } on ExcecaoAutenticacaoOidc catch (e) {
        if (e.statusCode == 401 && !forcarRenovacaoToken) {
          final renovou = await renovarToken();
          if (!renovou) {
            return null;
          }
          perfil = await _coordenador.consultarPerfilFailClosed(
            baseSupabase: base,
            chaveAnonSupabase: chaveAnonSupabasePadrao,
            jwtSupabase: jwtAtivo,
            userId: atual.userId,
          );
        } else {
          rethrow;
        }
      }

      if (!_mesmaSessao(geracaoInicial, userIdInicial)) {
        return _sessaoNotifier.value;
      }

      if (!perfil.existeNoServidor) {
        if (atual.estaEmCarenciaExclusao) {
          _contaJaExcluidaNotifier.value = true;
          return _sessaoNotifier.value ?? atual;
        }
        final comTokenAtualizado = atual.copiarCom(
          jwtSupabase: jwtAtivo,
          refreshToken: refreshAtivo,
          perfilExisteNoServidor: false,
        );
        await _secureStorage.write(
          key: _chaveSessaoJson,
          value: jsonEncode(comTokenAtualizado.paraMapa()),
        );
        _sessaoNotifier.value = comTokenAtualizado;
        return comTokenAtualizado;
      }

      final atualizada = atual.copiarCom(
        autorIdPublico: perfil.autorIdPublico,
        nomeCompleto: perfil.autorNomePublico,
        clubeAssociacao: perfil.clubeAssociacao,
        avatarUrl: perfil.avatarUrl,
        limparAvatarUrl: perfil.avatarUrl == null,
        jwtSupabase: jwtAtivo,
        refreshToken: refreshAtivo,
        exclusaoAgendadaEm: perfil.exclusaoAgendadaEm,
        limparExclusaoAgendadaEm: perfil.exclusaoAgendadaEm == null,
        perfilExisteNoServidor: true,
      );

      if (!atualizada.estaEmCarenciaExclusao) {
        _contaJaExcluidaNotifier.value = false;
      }
      await _secureStorage.write(
        key: _chaveSessaoJson,
        value: jsonEncode(atualizada.paraMapa()),
      );
      _sessaoNotifier.value = atualizada;

      if (!atualizada.estaEmCarenciaExclusao) {
        unawaited(
          _aplicarInteroperabilidadeIdiomaAposLeituraRemota(
            perfil.idiomaPreferido,
          ),
        );
      }

      return atualizada;
    } catch (e, stackTrace) {
      _logger.logFalhaSyncOuDownload(
        'Falha ao reconciliar sessão e perfil na nuvem',
        error: e,
        stackTrace: stackTrace,
      );
      return _sessaoNotifier.value ?? atual;
    }
  }

  /// Cancela o agendamento de exclusão via `POST /rest/v1/rpc/cancelar_exclusao_minha_conta`,
  /// com retry único em `401` reclassificando o resultado final, persistência imediata da rotação
  /// de `refresh_token`, retenção do portão em sessão expirada/revogada e proteção anti-corrida.
  Future<ResultadoCancelamentoExclusao> cancelarExclusaoConta() async {
    final atual = _sessaoNotifier.value ?? await obterSessaoAtual();
    if (atual == null) {
      return ResultadoCancelamentoExclusao.sessaoRevogada;
    }
    _sessaoNotifier.value = atual;
    final geracaoInicial = _geracaoSessao;
    final userIdInicial = atual.userId;
    final base = urlSupabaseAtiva.replaceAll(RegExp(r'/+$'), '');

    Future<ResultadoCancelamentoExclusao> executar({
      required String jwt,
      required String? refresh,
      required bool permitirRetry401,
    }) async {
      final resp = await _coordenador.chamarCancelarExclusaoRpc(
        baseSupabase: base,
        chaveAnonSupabase: chaveAnonSupabasePadrao,
        jwtSupabase: jwt,
      );

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        if (!_mesmaSessao(geracaoInicial, userIdInicial)) {
          return ResultadoCancelamentoExclusao.cancelado;
        }
        _geracaoSessao++;
        final reativada = atual.copiarCom(
          jwtSupabase: jwt,
          refreshToken: refresh,
          limparExclusaoAgendadaEm: true,
        );
        await _secureStorage.write(
          key: _chaveSessaoJson,
          value: jsonEncode(reativada.paraMapa()),
        );
        _contaJaExcluidaNotifier.value = false;
        _sessaoNotifier.value = reativada;

        final provedorIdioma = _provedorIdiomaLocal;
        if (provedorIdioma != null) {
          final local = provedorIdioma();
          unawaited(
            sincronizarIdiomaPreferido(
              local.codigoIdioma,
              possuiPreferenciaExplicitaLocal: local.explicito,
            ),
          );
        }
        return ResultadoCancelamentoExclusao.cancelado;
      }

      if (resp.statusCode == 404 && resp.codigoErro == 'PT404') {
        if (_mesmaSessao(geracaoInicial, userIdInicial)) {
          _contaJaExcluidaNotifier.value = true;
        }
        return ResultadoCancelamentoExclusao.contaJaExcluida;
      }

      if (resp.statusCode == 401 && permitirRetry401) {
        final renovado = await _renovarEPersistirTokens(
          baseSupabase: base,
          geracaoInicial: geracaoInicial,
          userIdInicial: userIdInicial,
          refreshTokenAtual: refresh,
          limparSessaoSeRevogada: false,
          contexto: 'cancelamento de exclusão',
        );
        if (renovado == null) {
          return ResultadoCancelamentoExclusao.sessaoRevogada;
        }
        return await executar(
          jwt: renovado.accessToken,
          refresh: renovado.refreshToken,
          permitirRetry401: false,
        );
      }

      if (resp.statusCode == 401) {
        _logger.logAviso(
          'Sessão permaneceu inválida (401) após renovação ao cancelar exclusão.',
        );
        return ResultadoCancelamentoExclusao.sessaoRevogada;
      }

      final excecao = ExcecaoAutenticacaoOidc(
        'Falha HTTP ${resp.statusCode} ao cancelar exclusão da conta: ${resp.corpo}',
        statusCode: resp.statusCode,
        codigoErroServidor: resp.codigoErro,
      );
      if (RegistroLogger.isFalhaConexaoOuTimeout(excecao)) {
        _logger.logAviso(
          'Falha transitória HTTP ${resp.statusCode} ao cancelar exclusão da conta.',
        );
        return ResultadoCancelamentoExclusao.semConexao;
      }
      _logger.logError(
        'Falha ao cancelar exclusão da conta (HTTP ${resp.statusCode})',
        error: excecao,
        stackTrace: StackTrace.current,
      );
      return ResultadoCancelamentoExclusao.erroTecnico;
    }

    try {
      return await executar(
        jwt: atual.jwtSupabase,
        refresh: atual.refreshToken,
        permitirRetry401: true,
      );
    } catch (e, stackTrace) {
      if (RegistroLogger.isFalhaConexaoOuTimeout(e)) {
        _logger.logAviso('Sem conexão ao cancelar exclusão da conta: $e');
        return ResultadoCancelamentoExclusao.semConexao;
      }
      _logger.logError(
        'Erro inesperado ao cancelar exclusão da conta',
        error: e,
        stackTrace: stackTrace,
      );
      return ResultadoCancelamentoExclusao.erroTecnico;
    }
  }

  /// Sincroniza `idioma_preferido` em `public.perfis` lendo antes a linha fresca do servidor
  /// para preservar nome, avatar e clube remotos, respeitando a interoperabilidade 9 vs 7 idiomas,
  /// persistindo imediatamente qualquer rotação de `refresh_token` e abortando em carência.
  Future<void> sincronizarIdiomaPreferido(
    String codigoIdioma, {
    required bool possuiPreferenciaExplicitaLocal,
  }) async {
    final idiomaDesejado = normalizarIdiomaPreferido(codigoIdioma);
    if (idiomaDesejado == null) {
      return;
    }
    final atual = _sessaoNotifier.value ?? await obterSessaoAtual();
    if (atual == null || atual.estaEmCarenciaExclusao) {
      return;
    }
    _sessaoNotifier.value = atual;
    final geracaoInicial = _geracaoSessao;
    final userIdInicial = atual.userId;
    final base = urlSupabaseAtiva.replaceAll(RegExp(r'/+$'), '');
    var jwtAtivo = atual.jwtSupabase;
    var refreshAtivo = atual.refreshToken;

    try {
      DadosPerfilRemoto perfil;
      try {
        perfil = await _coordenador.consultarPerfilFailClosed(
          baseSupabase: base,
          chaveAnonSupabase: chaveAnonSupabasePadrao,
          jwtSupabase: jwtAtivo,
          userId: atual.userId,
        );
      } on ExcecaoAutenticacaoOidc catch (e) {
        if (e.statusCode == 401) {
          final renovado = await _renovarEPersistirTokens(
            baseSupabase: base,
            geracaoInicial: geracaoInicial,
            userIdInicial: userIdInicial,
            refreshTokenAtual: refreshAtivo,
            limparSessaoSeRevogada: true,
            contexto: 'sincronização de idioma',
          );
          if (renovado == null) {
            return;
          }
          jwtAtivo = renovado.accessToken;
          refreshAtivo = renovado.refreshToken;
          perfil = await _coordenador.consultarPerfilFailClosed(
            baseSupabase: base,
            chaveAnonSupabase: chaveAnonSupabasePadrao,
            jwtSupabase: jwtAtivo,
            userId: atual.userId,
          );
        } else {
          rethrow;
        }
      }

      if (!_mesmaSessao(geracaoInicial, userIdInicial) ||
          !perfil.existeNoServidor) {
        return;
      }

      if (perfil.exclusaoAgendadaEm != null) {
        final bloqueada = atual.copiarCom(
          jwtSupabase: jwtAtivo,
          refreshToken: refreshAtivo,
          exclusaoAgendadaEm: perfil.exclusaoAgendadaEm,
          perfilExisteNoServidor: true,
        );
        await _secureStorage.write(
          key: _chaveSessaoJson,
          value: jsonEncode(bloqueada.paraMapa()),
        );
        _sessaoNotifier.value = bloqueada;
        return;
      }

      if (!possuiPreferenciaExplicitaLocal) {
        if (perfil.idiomaPreferido != null) {
          if (ResolvedorIdioma.extrairCodigoPrimarioSuportado(
                perfil.idiomaPreferido,
              ) !=
              null) {
            await _aoAdotarIdiomaRemoto?.call(perfil.idiomaPreferido!);
          }
          return;
        }
      } else if (perfil.idiomaPreferido == idiomaDesejado) {
        return;
      }

      await _coordenador.upsertLinhaPerfisFailFast(
        baseSupabase: base,
        chaveAnonSupabase: chaveAnonSupabasePadrao,
        jwtSupabase: jwtAtivo,
        linha: LinhaPerfilPublico(
          userId: atual.userId,
          autorIdPublico: perfil.autorIdPublico,
          autorNomePublico: perfil.autorNomePublico,
          avatarUrl: perfil.avatarUrl,
          clubeAssociacao: perfil.clubeAssociacao.isEmpty
              ? null
              : perfil.clubeAssociacao,
          idiomaPreferido: idiomaDesejado,
        ),
      );
    } catch (e, stackTrace) {
      if (e is ExcecaoAutenticacaoOidc && e.contaEmCarencia) {
        unawaited(reconciliarSessaoEPerfil());
      }
      _logger.logFalhaSyncOuDownload(
        'Falha ao sincronizar idioma_preferido em public.perfis',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Sincroniza unificadamente `autor_id_publico`, `autor_nome_publico`, `clube_associacao`
  /// e `avatar_url` (`512x512` WebP no Cloudflare R2) em `public.perfis` e GoTrue (`PUT /auth/v1/user`),
  /// validando HTTP 2xx em todas as 4 etapas remotas (sem engolir erros silenciosamente).
  static Future<String?> sincronizarPerfilNoSupabase({
    required SessaoUsuarioNuvem sessao,
    required String nomeCompleto,
    required String? clubeAssociacao,
    Uint8List? bytesAvatarWebp,
    bool removerAvatar = false,
    String? idiomaPreferidoInicial,
    String? urlSupabase,
    String chaveAnonSupabase = chaveAnonSupabasePadrao,
    RegistroLogger? logger,
  }) async {
    final log = logger ?? RegistroLogger.instancia;
    final coordenador = CoordenadorCarenciaExclusao(logger: log);
    final client = HttpClient();
    final autorId = sessao.autorIdPublico;
    try {
      final base = (urlSupabase ?? urlSupabaseAtiva).replaceAll(
        RegExp(r'/+$'),
        '',
      );
      final urlMidia = _resolverUrlMidiaPerfil(base);
      var avatarResolvido = removerAvatar
          ? null
          : ((sessao.avatarUrl != null &&
                    extrairEnderecoMidiaPerfilDeUrl(
                          sessao.avatarUrl!,
                          baseUrl: urlMidia,
                        ) !=
                        null)
                ? sessao.avatarUrl
                : null);

      // 1. Upsert inicial em public.perfis garantindo posse sob RLS para o Worker R2
      await coordenador.upsertLinhaPerfisFailFast(
        clientExistente: client,
        baseSupabase: base,
        chaveAnonSupabase: chaveAnonSupabase,
        jwtSupabase: sessao.jwtSupabase,
        linha: LinhaPerfilPublico(
          userId: sessao.userId,
          autorIdPublico: autorId,
          autorNomePublico: nomeCompleto,
          avatarUrl: avatarResolvido,
          clubeAssociacao: clubeAssociacao,
          idiomaPreferido: idiomaPreferidoInicial,
        ),
      );

      // 2. Upload ou remoção de avatar 512x512 WebP no Cloudflare R2
      if (removerAvatar) {
        final uriDel = Uri.parse('$urlMidia$rotaRemoverMidiaPerfil');
        final reqDel = await client.deleteUrl(uriDel);
        reqDel.headers.set('Authorization', 'Bearer ${sessao.jwtSupabase}');
        final resDel = await reqDel.close();
        final corpoDel = await utf8.decoder.bind(resDel).join();
        if (resDel.statusCode < 200 || resDel.statusCode >= 300) {
          throw ExcecaoAutenticacaoOidc(
            'Falha ao remover avatar no R2 (${resDel.statusCode}): $corpoDel',
            statusCode: resDel.statusCode,
            codigoErroServidor:
                CoordenadorCarenciaExclusao.extrairCodigoErroJson(corpoDel),
            contaEmCarencia: CoordenadorCarenciaExclusao.ehErroCarenciaExclusao(
              resDel.statusCode,
              corpoDel,
            ),
            uri: uriDel,
          );
        }
        avatarResolvido = null;
      } else {
        var bytesUpload = bytesAvatarWebp;
        if (bytesUpload == null &&
            avatarResolvido == null &&
            sessao.avatarUrl != null &&
            RegExp(r'^https?://').hasMatch(sessao.avatarUrl!)) {
          final reqExt = await client.getUrl(Uri.parse(sessao.avatarUrl!));
          final resExt = await reqExt.close();
          if (resExt.statusCode >= 200 && resExt.statusCode < 300) {
            final baixados = await resExt.fold<List<int>>(
              <int>[],
              (acc, c) => acc..addAll(c),
            );
            if (baixados.isNotEmpty) {
              bytesUpload = await converterImagemParaAvatarWebp(
                Uint8List.fromList(baixados),
              );
            }
          } else {
            await resExt.drain<void>();
          }
        }

        if (bytesUpload != null && bytesUpload.isNotEmpty) {
          final bytesNormalizados = await converterImagemParaAvatarWebp(
            bytesUpload,
          );
          final uriPut = Uri.parse('$urlMidia$rotaEnviarAvatarMidiaPerfil');
          final reqPut = await client.putUrl(uriPut);
          reqPut.headers.set('Authorization', 'Bearer ${sessao.jwtSupabase}');
          reqPut.headers.set('Content-Type', 'image/webp');
          reqPut.add(bytesNormalizados);
          final resPut = await reqPut.close();
          final corpoPut = await utf8.decoder.bind(resPut).join();
          if (resPut.statusCode < 200 || resPut.statusCode >= 300) {
            throw ExcecaoAutenticacaoOidc(
              'Falha ao enviar avatar no R2 (${resPut.statusCode}): $corpoPut',
              statusCode: resPut.statusCode,
              codigoErroServidor:
                  CoordenadorCarenciaExclusao.extrairCodigoErroJson(corpoPut),
              contaEmCarencia:
                  CoordenadorCarenciaExclusao.ehErroCarenciaExclusao(
                    resPut.statusCode,
                    corpoPut,
                  ),
              uri: uriPut,
            );
          }
          final jsonPut = jsonDecode(corpoPut) as Map<String, dynamic>;
          avatarResolvido = RespostaUploadMidiaPerfil.fromJson(
            jsonPut,
          ).avatarUrl;
          await coordenador.upsertLinhaPerfisFailFast(
            clientExistente: client,
            baseSupabase: base,
            chaveAnonSupabase: chaveAnonSupabase,
            jwtSupabase: sessao.jwtSupabase,
            linha: LinhaPerfilPublico(
              userId: sessao.userId,
              autorIdPublico: autorId,
              autorNomePublico: nomeCompleto,
              avatarUrl: avatarResolvido,
              clubeAssociacao: clubeAssociacao,
            ),
          );
        }
      }

      // 3. Sincroniza metadados canônicos no GoTrue (PUT /auth/v1/user)
      final uriUser = Uri.parse('$base$rotaAtualizarUsuarioAuth');
      final reqUser = await client.putUrl(uriUser);
      reqUser.headers.set('Content-Type', 'application/json');
      reqUser.headers.set('apikey', chaveAnonSupabase);
      reqUser.headers.set('Authorization', 'Bearer ${sessao.jwtSupabase}');
      final metaAuth = MetadadosUsuarioAuth(
        autorIdPublico: autorId,
        autorNomePublico: nomeCompleto,
        avatarUrl: avatarResolvido,
        clubeAssociacao: clubeAssociacao,
      );
      reqUser.add(
        utf8.encode(
          jsonEncode({
            'data': {
              ...metaAuth.toJson(),
              'avatar_url': avatarResolvido,
              'clube_associacao': clubeAssociacao,
            },
          }),
        ),
      );
      final resUser = await reqUser.close();
      final corpoUser = await utf8.decoder.bind(resUser).join();
      if (resUser.statusCode < 200 || resUser.statusCode >= 300) {
        throw ExcecaoAutenticacaoOidc(
          'Falha ao atualizar metadados no GoTrue (${resUser.statusCode}): $corpoUser',
          statusCode: resUser.statusCode,
          codigoErroServidor: CoordenadorCarenciaExclusao.extrairCodigoErroJson(
            corpoUser,
          ),
          contaEmCarencia: CoordenadorCarenciaExclusao.ehErroCarenciaExclusao(
            resUser.statusCode,
            corpoUser,
          ),
          uri: uriUser,
        );
      }
      return avatarResolvido;
    } catch (e, stackTrace) {
      log.logFalhaSyncOuDownload(
        'Falha ao sincronizar perfil no Supabase/R2',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Atualiza o Nome Público, Clube/Associação e Avatar da conta autenticada em `public.perfis` / R2
  /// e re-emite o certificado X.509 local mantendo o mesmo par de chaves ECDSA.
  Future<SessaoUsuarioNuvem?> atualizarPerfilConta({
    required String nomeCompleto,
    required String clubeAssociacao,
    Uint8List? bytesAvatarWebp,
    bool removerAvatar = false,
  }) async {
    final nomeLimpo = validarNomePublicoExibicao(nomeCompleto);
    final clubeNormalizado = normalizarClubeAssociacao(clubeAssociacao);
    final clubeTextoLocal = clubeNormalizado ?? '';

    final sessaoAtual = await obterSessaoAtual();
    if (sessaoAtual != null && sessaoAtual.estaEmCarenciaExclusao) {
      throw const ExcecaoAutenticacaoOidc(
        'Não é possível editar o perfil enquanto a conta estiver agendada para exclusão.',
        statusCode: 403,
        codigoErroServidor: codigoErroContaExclusaoAgendada,
        contaEmCarencia: true,
      );
    }

    await _cryptoService.generateAndStoreKeysIfNeeded();
    await _cryptoService.generateX509Certificate(
      nomeLimpo,
      clubeAssociacao: clubeTextoLocal,
    );

    if (_sincronizadorPerfilRemoto != null) {
      await _sincronizadorPerfilRemoto(nomeLimpo, clubeTextoLocal);
    }

    if (sessaoAtual == null) {
      return null;
    }

    var avatarFinal = removerAvatar ? null : sessaoAtual.avatarUrl;
    if (_sincronizadorPerfilRemoto == null) {
      final idiomaInicial =
          (!sessaoAtual.perfilExisteNoServidor && _provedorIdiomaLocal != null)
          ? _provedorIdiomaLocal().codigoIdioma
          : null;
      try {
        avatarFinal = await sincronizarPerfilNoSupabase(
          sessao: sessaoAtual,
          nomeCompleto: nomeLimpo,
          clubeAssociacao: clubeNormalizado,
          bytesAvatarWebp: bytesAvatarWebp,
          removerAvatar: removerAvatar,
          idiomaPreferidoInicial: idiomaInicial,
          logger: _logger,
        );
      } on ExcecaoAutenticacaoOidc catch (e) {
        if (e.contaEmCarencia) {
          unawaited(reconciliarSessaoEPerfil());
        }
        rethrow;
      }
    }

    final atualizada = sessaoAtual.copiarCom(
      nomeCompleto: nomeLimpo,
      clubeAssociacao: clubeTextoLocal,
      avatarUrl: avatarFinal,
      limparAvatarUrl: avatarFinal == null,
      perfilExisteNoServidor: true,
    );
    _geracaoSessao++;
    await _secureStorage.write(
      key: _chaveSessaoJson,
      value: jsonEncode(atualizada.paraMapa()),
    );
    _sessaoNotifier.value = atualizada;
    return atualizada;
  }

  /// Retorna a sessão autenticada persistida localmente ou `null` caso não autenticado.
  Future<SessaoUsuarioNuvem?> obterSessaoAtual() async {
    final bruto = await _secureStorage.read(key: _chaveSessaoJson);
    if (bruto == null || bruto.trim().isEmpty) {
      return null;
    }
    try {
      final mapa = jsonDecode(bruto) as Map<String, dynamic>;
      return SessaoUsuarioNuvem.deMapa(mapa);
    } catch (e) {
      _logger.logAviso(
        'Falha ao decodificar sessão OIDC persistida localmente: $e',
      );
      return null;
    }
  }

  /// Obtém o token JWT de atestação de integridade do aplicativo (Firebase App Check).
  Future<String?> obterTokenAppCheck() {
    return _provedorTokenAppCheck();
  }

  /// Encerra exclusivamente a sessão na nuvem (preservando laudos SQLite e chaves ECDSA),
  /// incrementa a geração anti-corrida e dispara `POST /auth/v1/logout?scope=local` de forma não bloqueante.
  Future<void> encerrarSessao() async {
    _geracaoSessao++;
    _contaJaExcluidaNotifier.value = false;
    final sessaoAnterior = _sessaoNotifier.value ?? await obterSessaoAtual();
    await _secureStorage.delete(key: _chaveSessaoJson);
    _sessaoNotifier.value = null;

    final jwt = sessaoAnterior?.jwtSupabase.trim() ?? '';
    if (jwt.isNotEmpty) {
      final base = urlSupabaseAtiva.replaceAll(RegExp(r'/+$'), '');
      unawaited(
        _coordenador.encerrarSessaoRemotaLocal(
          baseSupabase: base,
          chaveAnonSupabase: chaveAnonSupabasePadrao,
          jwtSupabase: jwt,
        ),
      );
    }
  }
}

final autenticacaoNuvemServiceProvider = Provider<AutenticacaoNuvemService>((
  ref,
) {
  final cryptoService = ref.watch(cryptoServiceProvider);
  return AutenticacaoNuvemService(
    cryptoService: cryptoService,
    provedorIdiomaLocal: () {
      final locale = ref.read(idiomaAtivoProvider);
      final explicito =
          ref.read(idiomaAtivoProvider.notifier).possuiPreferenciaExplicita;
      return (codigoIdioma: locale.languageCode, explicito: explicito);
    },
    aoAdotarIdiomaRemoto: (codigoRemoto) async {
      ref.read(idiomaAtivoProvider.notifier).adotarIdiomaRemoto(codigoRemoto);
    },
  );
});
