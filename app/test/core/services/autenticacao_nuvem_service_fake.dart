// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:fixalog/core/contratos/identidade_perfil.g.dart';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:fixalog/core/services/crypto_service.dart';

/// Implementação Fake determinística em memória de [AutenticacaoNuvemService]
/// para testes de autenticação OIDC (Google e Apple), OpenPubkey `nonce`, carência de exclusão
/// de 7 dias, `public.perfis`, `idioma_preferido` e avatares R2.
class AutenticacaoNuvemServiceFake extends AutenticacaoNuvemService {
  final CryptoService crypto;
  bool deveFalharLogin;
  bool deveCancelarLogin;
  bool deveSimularSemCredencialDispositivo;
  Object? erroCustomizadoLogin;
  bool deveFalharAppCheck;
  String autorIdPublicoRetornadoOidc;
  String nomeRetornadoOidc;
  String clubeRetornadoOidc;
  String? avatarUrlRetornadaOidc;
  String emailRetornadoOidc;
  String userIdRetornadoOidc;
  String? tokenAppCheckRetornado;
  DateTime? exclusaoAgendadaRetornadaOidc;
  SessaoUsuarioNuvem? sessaoArmazenada;
  ResultadoCancelamentoExclusao resultadoCancelamentoConfigurado;
  Future<ResultadoCancelamentoExclusao> Function()? cancelamentoEmVooOverride;
  Future<SessaoUsuarioNuvem?> Function()? reconciliacaoOverride;

  int chamadasReconciliacao = 0;
  int chamadasCancelamento = 0;
  int chamadasEncerrarSessao = 0;
  final List<ProvedorOidc> loginsRealizados = [];
  final List<({String nome, String clube, String? avatarUrl})>
      perfisAtualizados = [];
  final List<({String codigoIdioma, bool explicito})> idiomasSincronizados = [];

  AutenticacaoNuvemServiceFake({
    required this.crypto,
    this.deveFalharLogin = false,
    this.deveCancelarLogin = false,
    this.deveSimularSemCredencialDispositivo = false,
    this.erroCustomizadoLogin,
    this.deveFalharAppCheck = false,
    this.autorIdPublicoRetornadoOidc = 'x8siJek3FiG3aB',
    this.nomeRetornadoOidc = 'Renato Ferreira',
    this.clubeRetornadoOidc = 'FEMERJ',
    this.avatarUrlRetornadaOidc,
    this.emailRetornadoOidc = 'renato@arestaclimb.com',
    this.userIdRetornadoOidc = 'usr_aresta_123',
    this.tokenAppCheckRetornado = 'app_check_token_valido',
    this.exclusaoAgendadaRetornadaOidc,
    this.sessaoArmazenada,
    this.resultadoCancelamentoConfigurado =
        ResultadoCancelamentoExclusao.cancelado,
    this.cancelamentoEmVooOverride,
    this.reconciliacaoOverride,
  }) : super(cryptoService: crypto) {
    publicarSessaoReativa(sessaoArmazenada);
  }

  /// Atualiza a sessão em memória e notifica [sessaoListenable] em testes de widget/integração.
  void atualizarSessaoParaTeste(SessaoUsuarioNuvem? novaSessao) {
    sessaoArmazenada = novaSessao;
    publicarSessaoReativa(novaSessao);
  }

  /// Atualiza [contaJaExcluidaListenable] em memória para testes de conta já purgada.
  void marcarContaJaExcluidaParaTeste(bool jaExcluida) {
    publicarContaJaExcluida(jaExcluida);
  }

  /// Constrói exclusivamente para testes um JWT OIDC determinístico contendo
  /// o claim `nonce = sha256(rawNonce)` exigido pelo contrato OpenPubkey.
  static String construirIdTokenOidcComNonce({
    required ProvedorOidc provedor,
    required String sub,
    required String email,
    required String nomeCompleto,
    required String rawNonce,
  }) {
    final nonceHash = sha256.convert(utf8.encode(rawNonce)).toString();
    final header = base64Url
        .encode(utf8.encode(jsonEncode({'alg': 'RS256', 'typ': 'JWT'})))
        .replaceAll('=', '');
    final iss = provedor == ProvedorOidc.apple
        ? 'https://appleid.apple.com'
        : 'https://accounts.google.com';
    final payload = base64Url
        .encode(
          utf8.encode(
            jsonEncode({
              'iss': iss,
              'sub': sub,
              'email': email,
              'name': nomeCompleto,
              'nonce': nonceHash,
              'iat': 1762000000,
              'exp': 2077360000,
            }),
          ),
        )
        .replaceAll('=', '');
    return '$header.$payload.assinatura_oidc_${provedor.valor}';
  }

  @override
  Future<SessaoUsuarioNuvem?> carregarSessaoInicial() async {
    publicarSessaoReativa(sessaoArmazenada);
    return sessaoArmazenada;
  }

  @override
  Future<SessaoUsuarioNuvem> entrarComProvedorOidc(
    ProvedorOidc provedor,
  ) async {
    if (deveCancelarLogin) {
      throw const ExcecaoAutenticacaoCancelada();
    }
    if (deveSimularSemCredencialDispositivo) {
      throw const ExcecaoAutenticacaoOidc(
        'Falha no canal nativo OIDC (google) [sem_credencial_dispositivo: No credentials available]',
        codigoErroNativo: 'sem_credencial_dispositivo',
        semCredencialDispositivo: true,
      );
    }
    if (erroCustomizadoLogin != null) {
      throw erroCustomizadoLogin!;
    }
    if (deveFalharLogin) {
      throw const ExcecaoAutenticacaoOidc(
        'Falha simulada na autenticação OIDC.',
        statusCode: 400,
        codigoErroServidor: 'provider_disabled',
      );
    }
    loginsRealizados.add(provedor);
    final rawNonce = await crypto.calcularRawNonceChavePublica();
    final idToken = construirIdTokenOidcComNonce(
      provedor: provedor,
      sub: 'sub_${provedor.valor}_$userIdRetornadoOidc',
      email: emailRetornadoOidc,
      nomeCompleto: nomeRetornadoOidc,
      rawNonce: rawNonce,
    );
    await crypto.salvarAtestadoOidcJwt(idToken);
    if (nomeRetornadoOidc.trim().isNotEmpty) {
      await crypto.generateX509Certificate(
        nomeRetornadoOidc,
        clubeAssociacao: clubeRetornadoOidc,
      );
    }

    publicarContaJaExcluida(false);
    sessaoArmazenada = SessaoUsuarioNuvem(
      userId: userIdRetornadoOidc,
      autorIdPublico: autorIdPublicoRetornadoOidc,
      email: emailRetornadoOidc,
      provedor: provedor,
      nomeCompleto: nomeRetornadoOidc,
      clubeAssociacao: clubeRetornadoOidc,
      avatarUrl: avatarUrlRetornadaOidc,
      jwtSupabase: 'jwt_supabase_$userIdRetornadoOidc',
      refreshToken: 'refresh_token_$userIdRetornadoOidc',
      atestadoOidcJwt: idToken,
      fingerprintChavePublica: rawNonce,
      exclusaoAgendadaEm: exclusaoAgendadaRetornadaOidc,
    );
    publicarSessaoReativa(sessaoArmazenada);
    return sessaoArmazenada!;
  }

  @override
  Future<SessaoUsuarioNuvem> vincularChaveLocalAoProvedorOidc(
    ProvedorOidc provedor,
  ) {
    return entrarComProvedorOidc(provedor);
  }

  @override
  Future<SessaoUsuarioNuvem?> reconciliarSessaoEPerfil({
    bool forcarRenovacaoToken = false,
  }) async {
    chamadasReconciliacao++;
    if (reconciliacaoOverride != null) {
      final resultado = await reconciliacaoOverride!();
      sessaoArmazenada = resultado;
      publicarSessaoReativa(resultado);
      return resultado;
    }
    publicarSessaoReativa(sessaoArmazenada);
    return sessaoArmazenada;
  }

  @override
  Future<ResultadoCancelamentoExclusao> cancelarExclusaoConta() async {
    chamadasCancelamento++;
    final resultado = cancelamentoEmVooOverride != null
        ? await cancelamentoEmVooOverride!()
        : resultadoCancelamentoConfigurado;

    if (resultado == ResultadoCancelamentoExclusao.cancelado &&
        sessaoArmazenada != null) {
      sessaoArmazenada = sessaoArmazenada!.copiarCom(
        limparExclusaoAgendadaEm: true,
      );
      publicarContaJaExcluida(false);
      publicarSessaoReativa(sessaoArmazenada);
    } else if (resultado == ResultadoCancelamentoExclusao.contaJaExcluida) {
      publicarContaJaExcluida(true);
    }
    return resultado;
  }

  @override
  Future<void> sincronizarIdiomaPreferido(
    String codigoIdioma, {
    required bool possuiPreferenciaExplicitaLocal,
  }) async {
    if (sessaoArmazenada == null || sessaoArmazenada!.estaEmCarenciaExclusao) {
      return;
    }
    idiomasSincronizados.add((
      codigoIdioma: codigoIdioma,
      explicito: possuiPreferenciaExplicitaLocal,
    ));
  }

  @override
  Future<SessaoUsuarioNuvem?> atualizarPerfilConta({
    required String nomeCompleto,
    required String clubeAssociacao,
    Uint8List? bytesAvatarWebp,
    bool removerAvatar = false,
  }) async {
    if (sessaoArmazenada != null && sessaoArmazenada!.estaEmCarenciaExclusao) {
      throw const ExcecaoAutenticacaoOidc(
        'Conta agendada para exclusão.',
        statusCode: 403,
        codigoErroServidor: codigoErroContaExclusaoAgendada,
        contaEmCarencia: true,
      );
    }

    final nomeLimpo = nomeCompleto.trim();
    final clubeNormalizado = normalizarClubeAssociacao(clubeAssociacao) ?? '';

    if (nomeLimpo.isNotEmpty) {
      await crypto.generateAndStoreKeysIfNeeded();
      await crypto.generateX509Certificate(
        nomeLimpo,
        clubeAssociacao: clubeNormalizado,
      );
    }

    String? avatarResolvido = sessaoArmazenada?.avatarUrl;
    if (removerAvatar) {
      avatarResolvido = null;
    } else if (bytesAvatarWebp != null && bytesAvatarWebp.isNotEmpty) {
      final hashHex = sha256.convert(bytesAvatarWebp).toString();
      avatarResolvido = construirUrlPublicaMidiaPerfil(
        sessaoArmazenada?.autorIdPublico ?? autorIdPublicoRetornadoOidc,
        hashHex,
      );
    }

    perfisAtualizados.add((
      nome: nomeLimpo,
      clube: clubeNormalizado,
      avatarUrl: avatarResolvido,
    ));

    if (sessaoArmazenada == null) {
      return null;
    }
    sessaoArmazenada = sessaoArmazenada!.copiarCom(
      nomeCompleto: nomeLimpo,
      clubeAssociacao: clubeNormalizado,
      avatarUrl: avatarResolvido,
      limparAvatarUrl: avatarResolvido == null,
    );
    publicarSessaoReativa(sessaoArmazenada);
    return sessaoArmazenada;
  }

  @override
  Future<SessaoUsuarioNuvem?> obterSessaoAtual() async => sessaoArmazenada;

  @override
  Future<String?> obterTokenAppCheck() async {
    if (deveFalharAppCheck) {
      throw Exception('Falha simulada no Firebase App Check.');
    }
    return tokenAppCheckRetornado;
  }

  @override
  Future<void> encerrarSessao() async {
    chamadasEncerrarSessao++;
    sessaoArmazenada = null;
    publicarContaJaExcluida(false);
    publicarSessaoReativa(null);
  }
}
