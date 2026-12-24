// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:convert';
import 'dart:io';
import '../contratos/identidade_perfil.g.dart';
import '../contratos/perfil.g.dart';
import 'autenticacao_nuvem_service.dart';
import 'registro_logger.dart';

/// Dados canônicos lidos em modo *fail-closed* de `public.perfis`.
class DadosPerfilRemoto {
  final bool existeNoServidor;
  final String autorIdPublico;
  final String autorNomePublico;
  final String clubeAssociacao;
  final String? avatarUrl;
  final DateTime? exclusaoAgendadaEm;
  final String? idiomaPreferido;

  const DadosPerfilRemoto({
    required this.existeNoServidor,
    required this.autorIdPublico,
    required this.autorNomePublico,
    required this.clubeAssociacao,
    required this.avatarUrl,
    required this.exclusaoAgendadaEm,
    required this.idiomaPreferido,
  });

  /// Representa ausência de linha em `public.perfis` (`GET []`).
  const DadosPerfilRemoto.vazio()
    : existeNoServidor = false,
      autorIdPublico = '',
      autorNomePublico = '',
      clubeAssociacao = '',
      avatarUrl = null,
      exclusaoAgendadaEm = null,
      idiomaPreferido = null;
}

/// Par de tokens renovado via `POST /auth/v1/token?grant_type=refresh_token`.
class ResultadoRenovacaoSessao {
  final String accessToken;
  final String refreshToken;

  const ResultadoRenovacaoSessao({
    required this.accessToken,
    required this.refreshToken,
  });
}

/// Resposta bruta de `POST /rest/v1/rpc/cancelar_exclusao_minha_conta`.
class RespostaCancelamentoRpc {
  final int statusCode;
  final String? codigoErro;
  final String corpo;

  const RespostaCancelamentoRpc({
    required this.statusCode,
    required this.codigoErro,
    required this.corpo,
  });
}

/// Resultado classificado da tentativa de cancelar o agendamento de exclusão.
enum ResultadoCancelamentoExclusao {
  cancelado,
  contaJaExcluida,
  sessaoRevogada,
  semConexao,
  erroTecnico,
}

/// Coordena as operações HTTP canônicas da PEA-0036 contra Supabase GoTrue/PostgREST:
/// leitura *fail-closed* de `public.perfis`, renovação de `refresh_token`, cancelamento
/// da carência de 7 dias, `logout?scope=local` e upsert *fail-fast* de perfil/idioma.
class CoordenadorCarenciaExclusao {
  static final RegExp _regexFusoExplicito = RegExp(
    r'(?:[Zz]|[+-]\d{2}:?\d{2}|[+-]\d{2})$',
  );

  static const Set<String> _codigosSessaoRevogada = <String>{
    'refresh_token_not_found',
    'refresh_token_already_used',
    'invalid_grant',
    'session_not_found',
    'user_not_found',
    'user_banned',
  };

  final RegistroLogger _logger;
  final HttpClient Function() _criadorHttpClient;

  /// Cria o coordenador permitindo injeção determinística de logger e cliente HTTP.
  CoordenadorCarenciaExclusao({
    RegistroLogger? logger,
    HttpClient Function()? criadorHttpClient,
  }) : _logger = logger ?? RegistroLogger.instancia,
       _criadorHttpClient = criadorHttpClient ?? HttpClient.new;

  /// Converte um timestamp ISO-8601 com fuso horário explícito (`Z` ou `±HH:MM`) para UTC,
  /// falhando com [FormatException] caso o fuso seja omitido ou o texto seja inválido.
  static DateTime parseTimestampUtcObrigatorio(String valor) {
    final limpo = valor.trim();
    if (limpo.isEmpty || !_regexFusoExplicito.hasMatch(limpo)) {
      throw FormatException(
        'Timestamp ISO-8601 sem fuso horário explícito: "$valor".',
      );
    }
    return DateTime.parse(limpo).toUtc();
  }

  /// Indica se [codigoErro] do GoTrue representa revogação definitiva da sessão.
  static bool ehCodigoErroSessaoRevogada(String? codigoErro) {
    if (codigoErro == null) {
      return false;
    }
    return _codigosSessaoRevogada.contains(codigoErro.trim().toLowerCase());
  }

  /// Indica se a resposta HTTP representa bloqueio RLS/trigger por conta em carência.
  static bool ehErroCarenciaExclusao(int statusCode, String corpo) {
    return statusCode == 403 &&
        (corpo.contains(codigoErroContaExclusaoAgendada) ||
            corpo.contains('42501'));
  }

  /// Extrai `error_code`, `code` textual (PostgREST/PostgreSQL) ou `error` de um corpo JSON do Supabase.
  static String? extrairCodigoErroJson(String corpo) {
    if (corpo.trim().isEmpty) {
      return null;
    }
    try {
      final decodificado = jsonDecode(corpo);
      if (decodificado is Map<String, dynamic>) {
        final errorCode = decodificado['error_code'];
        if (errorCode is String && errorCode.trim().isNotEmpty) {
          return errorCode;
        }
        final code = decodificado['code'];
        if (code is String && code.trim().isNotEmpty) {
          return code;
        }
        final error = decodificado['error'];
        if (error is String && error.trim().isNotEmpty) {
          return error;
        }
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  /// Consulta `GET /rest/v1/perfis` em modo estritamente *fail-closed*, validando
  /// timestamp UTC explícito em `exclusao_agendada_em` e BCP-47 canônico via
  /// [normalizarIdiomaPreferido] em `idioma_preferido`.
  Future<DadosPerfilRemoto> consultarPerfilFailClosed({
    required String baseSupabase,
    required String chaveAnonSupabase,
    required String jwtSupabase,
    required String userId,
    HttpClient? clientExistente,
  }) async {
    final client = clientExistente ?? _criadorHttpClient();
    try {
      final uri = Uri.parse(
        '$baseSupabase$rotaConsultarPerfis'
        '?user_id=eq.${Uri.encodeQueryComponent(userId)}'
        '&select=autor_id_publico,autor_nome_publico,avatar_url,'
        'clube_associacao,exclusao_agendada_em,idioma_preferido',
      );
      final req = await client.getUrl(uri);
      req.headers.set('apikey', chaveAnonSupabase);
      req.headers.set('Authorization', 'Bearer $jwtSupabase');
      final res = await req.close();
      final corpo = await utf8.decoder.bind(res).join();

      if (res.statusCode < 200 || res.statusCode >= 300) {
        final codigo = extrairCodigoErroJson(corpo);
        throw ExcecaoAutenticacaoOidc(
          'Falha ao consultar public.perfis (${res.statusCode}): $corpo',
          statusCode: res.statusCode,
          codigoErroServidor: codigo,
          contaEmCarencia: ehErroCarenciaExclusao(res.statusCode, corpo),
          uri: uri,
        );
      }

      final decodificado = jsonDecode(corpo);
      if (decodificado is! List) {
        throw const FormatException(
          'Resposta inesperada em GET /rest/v1/perfis: esperado JSON List.',
        );
      }
      if (decodificado.isEmpty) {
        return const DadosPerfilRemoto.vazio();
      }

      final primeiro = decodificado.first;
      if (primeiro is! Map<String, dynamic>) {
        throw const FormatException(
          'Item inválido em GET /rest/v1/perfis: esperado objeto JSON.',
        );
      }

      final exclusaoBruta = primeiro['exclusao_agendada_em'];
      DateTime? exclusaoAgendadaEm;
      if (exclusaoBruta != null) {
        if (exclusaoBruta is! String) {
          throw const FormatException(
            'Campo exclusao_agendada_em deve ser String ISO-8601 UTC.',
          );
        }
        exclusaoAgendadaEm = parseTimestampUtcObrigatorio(exclusaoBruta);
      }

      final idiomaBruto = primeiro['idioma_preferido'];
      String? idiomaNormalizado;
      if (idiomaBruto != null) {
        if (idiomaBruto is! String) {
          throw const FormatException(
            'Campo idioma_preferido deve ser String BCP-47.',
          );
        }
        try {
          idiomaNormalizado = normalizarIdiomaPreferido(idiomaBruto);
        } on ArgumentError catch (e) {
          throw FormatException('idioma_preferido inválido: ${e.message}');
        }
      }

      final avatarBruto = (primeiro['avatar_url'] as String?)?.trim() ?? '';
      return DadosPerfilRemoto(
        existeNoServidor: true,
        autorIdPublico:
            (primeiro['autor_id_publico'] as String?)?.trim() ?? '',
        autorNomePublico:
            (primeiro['autor_nome_publico'] as String?)?.trim() ?? '',
        clubeAssociacao:
            (primeiro['clube_associacao'] as String?)?.trim() ?? '',
        avatarUrl: avatarBruto.isNotEmpty ? avatarBruto : null,
        exclusaoAgendadaEm: exclusaoAgendadaEm,
        idiomaPreferido: idiomaNormalizado,
      );
    } finally {
      if (clientExistente == null) {
        client.close(force: true);
      }
    }
  }

  /// Renova o JWT do Supabase GoTrue usando `refresh_token`, classificando códigos
  /// definitivos de revogação em [ExcecaoAutenticacaoOidc.sessaoRevogada].
  Future<ResultadoRenovacaoSessao> renovarTokenComRefreshToken({
    required String baseSupabase,
    required String chaveAnonSupabase,
    required String refreshToken,
  }) async {
    final client = _criadorHttpClient();
    try {
      final uri = Uri.parse(
        '$baseSupabase$rotaTrocarTokenAuth?grant_type=refresh_token',
      );
      final req = await client.postUrl(uri);
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('apikey', chaveAnonSupabase);
      req.add(
        utf8.encode(
          jsonEncode(
            RequisicaoRefreshTokenAuth(refreshToken: refreshToken).toJson(),
          ),
        ),
      );
      final res = await req.close();
      final corpo = await utf8.decoder.bind(res).join();

      if (res.statusCode < 200 || res.statusCode >= 300) {
        final codigo = extrairCodigoErroJson(corpo);
        throw ExcecaoAutenticacaoOidc(
          'Falha ao renovar sessão via refresh_token (${res.statusCode}): $corpo',
          statusCode: res.statusCode,
          codigoErroServidor: codigo,
          sessaoRevogada: ehCodigoErroSessaoRevogada(codigo),
          uri: uri,
        );
      }

      final dados = jsonDecode(corpo) as Map<String, dynamic>;
      final resposta = RespostaSessaoAuth.fromJson(dados);
      final accessToken = resposta.accessToken?.trim() ?? '';
      if (accessToken.isEmpty) {
        throw const FormatException(
          'GoTrue retornou access_token vazio na renovação de sessão.',
        );
      }
      final novoRefresh = resposta.refreshToken?.trim();
      return ResultadoRenovacaoSessao(
        accessToken: accessToken,
        refreshToken:
            (novoRefresh != null && novoRefresh.isNotEmpty)
            ? novoRefresh
            : refreshToken,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Invoca `POST /rest/v1/rpc/cancelar_exclusao_minha_conta` e devolve status e código estruturado.
  Future<RespostaCancelamentoRpc> chamarCancelarExclusaoRpc({
    required String baseSupabase,
    required String chaveAnonSupabase,
    required String jwtSupabase,
  }) async {
    final client = _criadorHttpClient();
    try {
      final uri = Uri.parse('$baseSupabase$rotaCancelarExclusaoMinhaConta');
      final req = await client.postUrl(uri);
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('apikey', chaveAnonSupabase);
      req.headers.set('Authorization', 'Bearer $jwtSupabase');
      req.add(utf8.encode('{}'));
      final res = await req.close();
      final corpo = await utf8.decoder.bind(res).join();
      return RespostaCancelamentoRpc(
        statusCode: res.statusCode,
        codigoErro: extrairCodigoErroJson(corpo),
        corpo: corpo,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Revoga o token deste dispositivo via `POST /auth/v1/logout?scope=local` de forma
  /// observável e não bloqueante (`401`/`403`/offline -> `logAviso`; `5xx`/erro -> Sentry).
  Future<void> encerrarSessaoRemotaLocal({
    required String baseSupabase,
    required String chaveAnonSupabase,
    required String jwtSupabase,
  }) async {
    final client = _criadorHttpClient();
    try {
      final uri = Uri.parse('$baseSupabase$rotaEncerrarSessaoAuth?scope=local');
      final req = await client.postUrl(uri);
      req.headers.set('apikey', chaveAnonSupabase);
      req.headers.set('Authorization', 'Bearer $jwtSupabase');
      final res = await req.close();
      final corpo = await utf8.decoder.bind(res).join();
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return;
      }
      if (res.statusCode == 401 || res.statusCode == 403) {
        _logger.logAviso(
          'Logout remoto local retornou HTTP ${res.statusCode} (sessão já encerrada/inválida).',
        );
        return;
      }
      _logger.logError(
        'Falha HTTP ${res.statusCode} ao executar logout remoto local',
        error: ExcecaoAutenticacaoOidc(
          'Logout remoto local falhou (${res.statusCode}): $corpo',
          statusCode: res.statusCode,
          codigoErroServidor: extrairCodigoErroJson(corpo),
          uri: uri,
        ),
        stackTrace: StackTrace.current,
      );
    } catch (e, stackTrace) {
      _logger.logFalhaSyncOuDownload(
        'Falha ao executar logout remoto local',
        error: e,
        stackTrace: stackTrace,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Executa `POST /rest/v1/perfis?on_conflict=user_id` em modo *fail-fast*, validando
  /// resposta 2xx e sinalizando `contaEmCarencia` diante de HTTP 403 por carência.
  Future<void> upsertLinhaPerfisFailFast({
    required String baseSupabase,
    required String chaveAnonSupabase,
    required String jwtSupabase,
    required LinhaPerfilPublico linha,
    HttpClient? clientExistente,
  }) async {
    final client = clientExistente ?? _criadorHttpClient();
    try {
      final uri = Uri.parse('$baseSupabase$rotaUpsertPerfil?on_conflict=user_id');
      final req = await client.postUrl(uri);
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('apikey', chaveAnonSupabase);
      req.headers.set('Authorization', 'Bearer $jwtSupabase');
      req.headers.set('Prefer', 'resolution=merge-duplicates');
      req.add(utf8.encode(jsonEncode(linha.toJson())));
      final res = await req.close();
      final corpo = await utf8.decoder.bind(res).join();
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw ExcecaoAutenticacaoOidc(
          'Falha no upsert de public.perfis (${res.statusCode}): $corpo',
          statusCode: res.statusCode,
          codigoErroServidor: extrairCodigoErroJson(corpo),
          contaEmCarencia: ehErroCarenciaExclusao(res.statusCode, corpo),
          uri: uri,
        );
      }
    } finally {
      if (clientExistente == null) {
        client.close(force: true);
      }
    }
  }
}
