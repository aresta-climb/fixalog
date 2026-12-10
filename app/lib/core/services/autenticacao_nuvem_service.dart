// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../contratos/identidade_perfil.g.dart';
import '../contratos/midia_perfil.g.dart';
import '../contratos/perfil.g.dart';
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

/// Exceção operacional lançada em falhas do canal nativo OIDC ou respostas de erro HTTP do Supabase GoTrue.
class ExcecaoAutenticacaoOidc implements ExcecaoComStatusHttp {
  final String mensagem;

  @override
  final int? statusCode;

  final String? codigoErroServidor;
  final String? codigoErroNativo;
  final bool semCredencialDispositivo;
  final Uri? uri;

  const ExcecaoAutenticacaoOidc(
    this.mensagem, {
    this.statusCode,
    this.codigoErroServidor,
    this.codigoErroNativo,
    this.semCredencialDispositivo = false,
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
  final String idTokenOidc;
  final bool perfilExisteNoServidor;

  const CredencialOidcBruta({
    required this.userId,
    this.autorIdPublico = '',
    required this.email,
    required this.provedor,
    required this.nomeCompleto,
    this.clubeAssociacao = '',
    this.avatarUrl,
    required this.jwtSupabase,
    required this.idTokenOidc,
    this.perfilExisteNoServidor = false,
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
  final String atestadoOidcJwt;
  final String fingerprintChavePublica;

  const SessaoUsuarioNuvem({
    required this.userId,
    this.autorIdPublico = '',
    required this.email,
    required this.provedor,
    required this.nomeCompleto,
    required this.clubeAssociacao,
    this.avatarUrl,
    required this.jwtSupabase,
    required this.atestadoOidcJwt,
    required this.fingerprintChavePublica,
  });

  SessaoUsuarioNuvem copiarCom({
    String? autorIdPublico,
    String? nomeCompleto,
    String? clubeAssociacao,
    String? avatarUrl,
    bool limparAvatarUrl = false,
  }) {
    return SessaoUsuarioNuvem(
      userId: userId,
      autorIdPublico: autorIdPublico ?? this.autorIdPublico,
      email: email,
      provedor: provedor,
      nomeCompleto: nomeCompleto ?? this.nomeCompleto,
      clubeAssociacao: clubeAssociacao ?? this.clubeAssociacao,
      avatarUrl: limparAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      jwtSupabase: jwtSupabase,
      atestadoOidcJwt: atestadoOidcJwt,
      fingerprintChavePublica: fingerprintChavePublica,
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
      'atestado_oidc_jwt': atestadoOidcJwt,
      'fingerprint_chave_publica': fingerprintChavePublica,
    };
  }

  factory SessaoUsuarioNuvem.deMapa(Map<String, dynamic> mapa) {
    final idBruto = (mapa['autor_id_publico'] as String?)?.trim() ?? '';
    return SessaoUsuarioNuvem(
      userId: (mapa['user_id'] as String?) ?? '',
      autorIdPublico: validarAutorIdPublico(idBruto)
          ? idBruto
          : gerarAutorIdPublicoNanoId14(),
      email: (mapa['email'] as String?) ?? '',
      provedor: ProvedorOidc.deString((mapa['provedor'] as String?) ?? 'google'),
      nomeCompleto: (mapa['nome_completo'] as String?) ?? '',
      clubeAssociacao: (mapa['clube_associacao'] as String?) ?? '',
      avatarUrl: (mapa['avatar_url'] as String?)?.trim(),
      jwtSupabase: (mapa['jwt_supabase'] as String?) ?? '',
      atestadoOidcJwt: (mapa['atestado_oidc_jwt'] as String?) ?? '',
      fingerprintChavePublica:
          (mapa['fingerprint_chave_publica'] as String?) ?? '',
    );
  }
}

/// Serviço responsável pela autenticação OIDC (Sign in with Google e Sign in with Apple)
/// com vínculo criptográfico OpenPubkey (`nonce` da chave pública ECDSA local),
/// sincronização unificada com `public.perfis` / Cloudflare R2 e Firebase App Check.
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
  })  : _cryptoService = cryptoService ?? CryptoService(),
        _secureStorage = secureStorage ?? _armazenamentoPadrao,
        _autenticadorOidc = autenticadorOidc ?? _autenticadorOidcPadrao,
        _provedorTokenAppCheck =
            provedorTokenAppCheck ?? _provedorAppCheckPadrao,
        _sincronizadorPerfilRemoto = sincronizadorPerfilRemoto;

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
    } catch (_) {}
    return bytesOriginais;
  }

  /// Realiza a troca de um `id_token` OIDC (Google ou Apple) por uma sessão JWT do Supabase GoTrue
  /// (`POST /auth/v1/token?grant_type=id_token`) e reconcilia a linha unificada em `public.perfis`.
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
        String? codigoErro;
        try {
          final jsonErro = jsonDecode(corpo);
          if (jsonErro is Map<String, dynamic>) {
            codigoErro = (jsonErro['error_code'] ?? jsonErro['error'])
                ?.toString();
          }
        } catch (_) {}
        throw ExcecaoAutenticacaoOidc(
          'Falha ao autenticar no Supabase (${res.statusCode}): $corpo',
          statusCode: res.statusCode,
          codigoErroServidor: codigoErro,
          uri: uri,
        );
      }
      final dados = jsonDecode(corpo) as Map<String, dynamic>;
      final accessToken = (dados['access_token'] as String?) ?? '';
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
      final nomeMeta = (metadados['full_name'] as String?) ??
          (metadados['name'] as String?) ??
          '';

      var autorIdPerfil = '';
      var nomePerfilAresta = '';
      var clubePerfilAresta = '';
      String? avatarPerfilAresta;
      var existeNoServidor = false;

      if (userId.isNotEmpty && accessToken.isNotEmpty) {
        final uriPerfil = Uri.parse(
          '$base$rotaConsultarPerfis?user_id=eq.${Uri.encodeQueryComponent(userId)}&select=autor_id_publico,autor_nome_publico,avatar_url,clube_associacao',
        );
        final reqPerfil = await client.getUrl(uriPerfil);
        reqPerfil.headers.set('apikey', chaveAnonSupabase);
        reqPerfil.headers.set('Authorization', 'Bearer $accessToken');
        final resPerfil = await reqPerfil.close();
        final corpoPerfil = await utf8.decoder.bind(resPerfil).join();
        if (resPerfil.statusCode >= 200 && resPerfil.statusCode < 300) {
          final listaPerfis = jsonDecode(corpoPerfil);
          if (listaPerfis is List && listaPerfis.isNotEmpty) {
            final primeiro = listaPerfis.first as Map<String, dynamic>;
            autorIdPerfil =
                (primeiro['autor_id_publico'] as String?)?.trim() ?? '';
            nomePerfilAresta =
                (primeiro['autor_nome_publico'] as String?)?.trim() ?? '';
            clubePerfilAresta =
                (primeiro['clube_associacao'] as String?)?.trim() ?? '';
            final avatarBruto =
                (primeiro['avatar_url'] as String?)?.trim() ?? '';
            avatarPerfilAresta = avatarBruto.isNotEmpty ? avatarBruto : null;
            existeNoServidor = nomePerfilAresta.isNotEmpty;
          }
        }
      }

      final autorIdEfetivo = validarAutorIdPublico(autorIdPerfil)
          ? autorIdPerfil
          : (validarAutorIdPublico(autorIdMeta)
                ? autorIdMeta
                : gerarAutorIdPublicoNanoId14());

      var nomeEfetivo = '';
      for (final candidato in <String>[
        nomePerfilAresta,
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
          ? clubePerfilAresta
          : (clubePerfilAresta.isNotEmpty ? clubePerfilAresta : clubeMeta);
      final avatarEfetivo = existeNoServidor
          ? avatarPerfilAresta
          : (avatarPerfilAresta ?? avatarMeta ?? fotoInicial);

      return CredencialOidcBruta(
        userId: userId,
        autorIdPublico: autorIdEfetivo,
        email: email,
        provedor: provedor,
        nomeCompleto: nomeEfetivo,
        clubeAssociacao: clubeEfetivo,
        avatarUrl:
            (avatarEfetivo != null && avatarEfetivo.isNotEmpty)
            ? avatarEfetivo
            : null,
        jwtSupabase: accessToken,
        idTokenOidc: idToken,
        perfilExisteNoServidor: existeNoServidor,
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
      final hashDoRawNonce =
          sha256.convert(utf8.encode(rawNonceEsperado)).toString();
      return nonceClaim == rawNonceEsperado || nonceClaim == hashDoRawNonce;
    } catch (_) {
      return false;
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
      atestadoOidcJwt: credencial.idTokenOidc,
      fingerprintChavePublica: rawNonce,
    );

    await _secureStorage.write(
      key: _chaveSessaoJson,
      value: jsonEncode(sessao.paraMapa()),
    );

    return sessao;
  }

  /// Re-vincula uma chave privada ECDSA local pré-existente (ou recém-restaurada)
  /// a um novo `id_token` OIDC com o `nonce` correspondente.
  Future<SessaoUsuarioNuvem> vincularChaveLocalAoProvedorOidc(
    ProvedorOidc provedor,
  ) {
    return entrarComProvedorOidc(provedor);
  }

  static Future<void> _upsertLinhaPerfisPostgrest({
    required HttpClient client,
    required String baseSupabase,
    required String chaveAnonSupabase,
    required String jwtSupabase,
    required LinhaPerfilPublico linha,
  }) async {
    final uri = Uri.parse('$baseSupabase$rotaUpsertPerfil?on_conflict=user_id');
    final req = await client.postUrl(uri);
    req.headers.set('Content-Type', 'application/json');
    req.headers.set('apikey', chaveAnonSupabase);
    req.headers.set('Authorization', 'Bearer $jwtSupabase');
    req.headers.set('Prefer', 'resolution=merge-duplicates');
    req.add(utf8.encode(jsonEncode(linha.toJson())));
    final res = await req.close();
    await res.drain<void>();
  }

  /// Sincroniza unificadamente `autor_id_publico`, `autor_nome_publico`, `clube_associacao`
  /// e `avatar_url` (`512x512` WebP no Cloudflare R2) em `public.perfis` e GoTrue (`PUT /auth/v1/user`).
  static Future<String?> sincronizarPerfilNoSupabase({
    required SessaoUsuarioNuvem sessao,
    required String nomeCompleto,
    required String? clubeAssociacao,
    Uint8List? bytesAvatarWebp,
    bool removerAvatar = false,
    String? urlSupabase,
    String chaveAnonSupabase = chaveAnonSupabasePadrao,
  }) async {
    final client = HttpClient();
    final autorId = sessao.autorIdPublico;
    var avatarResolvido = removerAvatar
        ? null
        : ((sessao.avatarUrl != null &&
                  extrairEnderecoMidiaPerfilDeUrl(sessao.avatarUrl!) != null)
              ? sessao.avatarUrl
              : null);
    try {
      final base = (urlSupabase ?? urlSupabaseAtiva).replaceAll(
        RegExp(r'/+$'),
        '',
      );
      final urlMidia = _resolverUrlMidiaPerfil(base);

      // 1. Upsert inicial em public.perfis garantindo posse sob RLS para o Worker R2
      await _upsertLinhaPerfisPostgrest(
        client: client,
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

      // 2. Upload ou remoção de avatar 512x512 WebP no Cloudflare R2
      if (removerAvatar) {
        final reqDel = await client.deleteUrl(
          Uri.parse('$urlMidia$rotaRemoverMidiaPerfil'),
        );
        reqDel.headers.set('Authorization', 'Bearer ${sessao.jwtSupabase}');
        final resDel = await reqDel.close();
        await resDel.drain<void>();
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
          final reqPut = await client.putUrl(
            Uri.parse('$urlMidia$rotaEnviarAvatarMidiaPerfil'),
          );
          reqPut.headers.set('Authorization', 'Bearer ${sessao.jwtSupabase}');
          reqPut.headers.set('Content-Type', 'image/webp');
          reqPut.add(bytesNormalizados);
          final resPut = await reqPut.close();
          final corpoPut = await utf8.decoder.bind(resPut).join();
          if (resPut.statusCode >= 200 && resPut.statusCode < 300) {
            final jsonPut = jsonDecode(corpoPut) as Map<String, dynamic>;
            avatarResolvido = RespostaUploadMidiaPerfil.fromJson(
              jsonPut,
            ).avatarUrl;
            await _upsertLinhaPerfisPostgrest(
              client: client,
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
      await resUser.drain<void>();
    } catch (_) {
      // Sincronização em nuvem é best-effort para não bloquear operação offline-first em campo.
    } finally {
      client.close(force: true);
    }
    return avatarResolvido;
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

    await _cryptoService.generateAndStoreKeysIfNeeded();
    await _cryptoService.generateX509Certificate(
      nomeLimpo,
      clubeAssociacao: clubeTextoLocal,
    );

    if (_sincronizadorPerfilRemoto != null) {
      await _sincronizadorPerfilRemoto(nomeLimpo, clubeTextoLocal);
    }

    final sessaoAtual = await obterSessaoAtual();
    if (sessaoAtual == null) {
      return null;
    }

    var avatarFinal = removerAvatar ? null : sessaoAtual.avatarUrl;
    if (_sincronizadorPerfilRemoto == null) {
      avatarFinal = await sincronizarPerfilNoSupabase(
        sessao: sessaoAtual,
        nomeCompleto: nomeLimpo,
        clubeAssociacao: clubeNormalizado,
        bytesAvatarWebp: bytesAvatarWebp,
        removerAvatar: removerAvatar,
      );
    }

    final atualizada = sessaoAtual.copiarCom(
      nomeCompleto: nomeLimpo,
      clubeAssociacao: clubeTextoLocal,
      avatarUrl: avatarFinal,
      limparAvatarUrl: avatarFinal == null,
    );
    await _secureStorage.write(
      key: _chaveSessaoJson,
      value: jsonEncode(atualizada.paraMapa()),
    );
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
      RegistroLogger.instancia.logAviso(
        'Falha ao decodificar sessão OIDC persistida localmente: $e',
      );
      return null;
    }
  }

  /// Obtém o token JWT de atestação de integridade do aplicativo (Firebase App Check).
  Future<String?> obterTokenAppCheck() {
    return _provedorTokenAppCheck();
  }

  /// Encerra a sessão de nuvem mantendo as chaves ECDSA locais intactas.
  Future<void> encerrarSessao() async {
    await _secureStorage.delete(key: _chaveSessaoJson);
  }
}

final autenticacaoNuvemServiceProvider = Provider<AutenticacaoNuvemService>((
  ref,
) {
  final cryptoService = ref.watch(cryptoServiceProvider);
  return AutenticacaoNuvemService(cryptoService: cryptoService);
});
