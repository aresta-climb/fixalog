// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/contratos/identidade_perfil.g.dart';
import '../../../core/l10n/resolvedor_idioma.dart';
import '../../../core/models/local/identity_record.dart';
import '../../../core/services/autenticacao_nuvem_service.dart';
import '../../../core/services/crypto_service.dart';
import '../../../core/services/providers.dart';
import '../../../core/services/registro_logger.dart';
import '../../../core/services/servico_telemetria.dart';
import '../repositories/identity_repository.dart';

class IdentityFormState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;
  final SessaoUsuarioNuvem? sessaoNuvem;
  final String? nomeSugerido;
  final String? clubeSugerido;
  final String? avatarUrlSugerida;
  final Uint8List? novosBytesAvatarWebp;
  final bool removerAvatar;

  IdentityFormState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
    this.sessaoNuvem,
    this.nomeSugerido,
    this.clubeSugerido,
    this.avatarUrlSugerida,
    this.novosBytesAvatarWebp,
    this.removerAvatar = false,
  });

  bool get possuiAvatarPersonalizado =>
      !removerAvatar &&
      ((novosBytesAvatarWebp != null && novosBytesAvatarWebp!.isNotEmpty) ||
          (avatarUrlSugerida != null && avatarUrlSugerida!.trim().isNotEmpty));

  IdentityFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
    SessaoUsuarioNuvem? sessaoNuvem,
    String? nomeSugerido,
    String? clubeSugerido,
    String? avatarUrlSugerida,
    Uint8List? novosBytesAvatarWebp,
    bool? removerAvatar,
    bool limparAvatar = false,
  }) {
    return IdentityFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
      sessaoNuvem: sessaoNuvem ?? this.sessaoNuvem,
      nomeSugerido: nomeSugerido ?? this.nomeSugerido,
      clubeSugerido: clubeSugerido ?? this.clubeSugerido,
      avatarUrlSugerida: limparAvatar
          ? null
          : (avatarUrlSugerida ?? this.avatarUrlSugerida),
      novosBytesAvatarWebp: limparAvatar
          ? null
          : (novosBytesAvatarWebp ?? this.novosBytesAvatarWebp),
      removerAvatar: removerAvatar ?? this.removerAvatar,
    );
  }
}

class IdentityFormViewModel extends StateNotifier<IdentityFormState> {
  final IdentityRepository _repository;
  final CryptoService _cryptoService;
  final AutenticacaoNuvemService _autenticacaoService;
  final RegistroLogger _logger;
  final Future<Uint8List?> Function() _seletorBytesFoto;

  IdentityFormViewModel(
    this._repository,
    this._cryptoService, [
    AutenticacaoNuvemService? autenticacaoService,
    RegistroLogger? logger,
    Future<Uint8List?> Function()? seletorBytesFoto,
  ])  : _autenticacaoService =
            autenticacaoService ??
            AutenticacaoNuvemService(cryptoService: _cryptoService),
        _logger = logger ?? RegistroLogger.instancia,
        _seletorBytesFoto = seletorBytesFoto ?? _selecionarFotoGaleriaPadrao,
        super(IdentityFormState()) {
    _autenticacaoService.sessaoListenable.addListener(_aoAlterarSessaoNuvem);
  }

  void _aoAlterarSessaoNuvem() {
    if (!mounted) {
      return;
    }
    if (_autenticacaoService.sessaoListenable.value == null &&
        state.sessaoNuvem != null) {
      state = IdentityFormState();
    }
  }

  @override
  void dispose() {
    _autenticacaoService.sessaoListenable.removeListener(_aoAlterarSessaoNuvem);
    super.dispose();
  }

  static Future<Uint8List?> _selecionarFotoGaleriaPadrao() async {
    final arquivo = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (arquivo == null) return null;
    final bytes = await arquivo.readAsBytes();
    if (bytes.isEmpty) return null;
    return AutenticacaoNuvemService.converterImagemParaAvatarWebp(bytes);
  }

  /// Carrega uma sessão OIDC já existente e a identidade local persistida quando a tela é aberta.
  Future<void> carregarSessaoExistente() async {
    final sessao = await _autenticacaoService.obterSessaoAtual();
    final identidadeLocal = await _repository.getCurrentIdentity();
    final nomeSessao = sessao?.nomeCompleto.trim() ?? '';
    final clubeSessao = sessao?.clubeAssociacao.trim() ?? '';
    final clubeLocal = identidadeLocal?.clubeAssociacao ?? '';
    state = state.copyWith(
      isSuccess: false,
      errorMessage: null,
      sessaoNuvem: sessao,
      nomeSugerido: nomeSessao.isNotEmpty ? nomeSessao : identidadeLocal?.nome,
      clubeSugerido: clubeSessao.isNotEmpty
          ? clubeSessao
          : (clubeLocal == 'N/A' ? '' : clubeLocal),
      avatarUrlSugerida: sessao?.avatarUrl,
    );
  }

  /// Seleciona uma nova imagem da galeria e converte para `512x512` WebP (`q=80`).
  Future<void> selecionarFotoAvatar({
    Locale locale = ResolvedorIdioma.localeFallback,
  }) async {
    try {
      final bytes = await _seletorBytesFoto();
      if (bytes != null && bytes.isNotEmpty) {
        final webp =
            await AutenticacaoNuvemService.converterImagemParaAvatarWebp(bytes);
        state = state.copyWith(
          novosBytesAvatarWebp: webp,
          removerAvatar: false,
          errorMessage: null,
        );
      }
    } catch (e) {
      final tIdentidade = ResolvedorIdioma.obterTraducoes(locale).identidade;
      _logger.logAviso('Falha ao selecionar ou converter foto de avatar: $e');
      state = state.copyWith(errorMessage: tIdentidade.erroProcessarAvatar);
    }
  }

  /// Remove a foto personalizada atual e adota o avatar padrão do ecossistema Aresta.
  void usarAvatarPadraoAresta() {
    state = state.copyWith(limparAvatar: true, removerAvatar: true);
  }

  /// Encerra a sessão OIDC atual e retorna o formulário para a Etapa 1 (escolha de conta Google/Apple).
  Future<void> trocarConta() async {
    await _autenticacaoService.encerrarSessao();
    unawaited(
      ServicoTelemetria.instancia.registrarAcaoConfiguracoes('logout_oidc'),
    );
    state = IdentityFormState();
  }

  /// Autentica com Google ou Apple vinculando o `nonce` OpenPubkey da chave
  /// pública ECDSA local ao `id_token` OIDC e carregando `public.perfis`.
  Future<void> autenticarComProvedor(
    ProvedorOidc provedor, {
    Locale locale = ResolvedorIdioma.localeFallback,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final sessao = await _autenticacaoService.entrarComProvedorOidc(provedor);
      unawaited(
        ServicoTelemetria.instancia.registrarAcaoConfiguracoes(
          'login_oidc',
          detalhe: provedor.valor,
        ),
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        sessaoNuvem: sessao,
        nomeSugerido: sessao.nomeCompleto,
        clubeSugerido: sessao.clubeAssociacao,
        avatarUrlSugerida: sessao.avatarUrl,
      );
    } on ExcecaoAutenticacaoCancelada {
      state = state.copyWith(isLoading: false, errorMessage: null);
    } catch (e, stackTrace) {
      final tIdentidade = ResolvedorIdioma.obterTraducoes(locale).identidade;
      final semContaDispositivo =
          e is ExcecaoAutenticacaoOidc && e.semCredencialDispositivo;
      final semRede =
          !semContaDispositivo && RegistroLogger.isFalhaConexaoOuTimeout(e);
      if (semContaDispositivo) {
        _logger.logAviso(
          'Nenhuma credencial cadastrada no dispositivo durante autenticação OIDC (${provedor.valor}): $e',
        );
      } else if (semRede) {
        _logger.logAviso(
          'Falha de conexão durante autenticação OIDC (${provedor.valor}): $e',
        );
      } else {
        _logger.logError(
          'Falha na autenticação OIDC (${provedor.valor})',
          error: e,
          stackTrace: stackTrace,
        );
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: semContaDispositivo
            ? tIdentidade.erroSemContaDispositivoOidc
            : (semRede
                  ? tIdentidade.erroSemConexaoOidc
                  : tIdentidade.erroLoginOidc),
      );
    }
  }

  /// Salva a identidade local, sincroniza Nome, Clube e Avatar unificadamente com `public.perfis` / R2
  /// e atualiza o certificado X.509 mantendo o mesmo par de chaves ECDSA.
  Future<void> submitIdentity(
    String nome,
    String clube, {
    bool exigirAutenticacaoOidc = false,
    Locale locale = ResolvedorIdioma.localeFallback,
  }) async {
    final tIdentidade = ResolvedorIdioma.obterTraducoes(locale).identidade;
    final nomeTratado = nome.trim();
    if (nomeTratado.isEmpty) {
      state = state.copyWith(errorMessage: tIdentidade.erroNomeVazio);
      return;
    }

    if (exigirAutenticacaoOidc && state.sessaoNuvem == null) {
      final sessaoSalva = await _autenticacaoService.obterSessaoAtual();
      if (sessaoSalva == null) {
        state = state.copyWith(
          errorMessage: tIdentidade.erroAutenticacaoObrigatoria,
        );
        return;
      }
      state = state.copyWith(sessaoNuvem: sessaoSalva);
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await _cryptoService.generateAndStoreKeysIfNeeded();

      final nomeTruncado = nomeTratado.length > limiteCaracteresNomePublico
          ? nomeTratado.substring(0, limiteCaracteresNomePublico)
          : nomeTratado;
      final clubeNormalizado = normalizarClubeAssociacao(clube) ?? '';

      await _autenticacaoService.atualizarPerfilConta(
        nomeCompleto: nomeTruncado,
        clubeAssociacao: clubeNormalizado,
        bytesAvatarWebp: state.novosBytesAvatarWebp,
        removerAvatar: state.removerAvatar,
      );

      final identity = IdentityRecord()
        ..id = 1
        ..nome = nomeTruncado
        ..clubeAssociacao = clubeNormalizado.isEmpty ? 'N/A' : clubeNormalizado
        ..dataRegistro = DateTime.now();

      await _repository.saveIdentity(identity);
      unawaited(
        ServicoTelemetria.instancia.registrarSalvarIdentidade(
          possuiClube: clubeNormalizado.isNotEmpty,
        ),
      );

      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e, stackTrace) {
      _logger.logError(
        'Falha ao registrar identidade local e certificado X.509',
        error: e,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: tIdentidade.erroSalvarGenerico,
      );
    }
  }
}

final identityFormViewModelProvider =
    StateNotifierProvider<IdentityFormViewModel, IdentityFormState>((ref) {
      final repository = ref.watch(identityRepositoryProvider);
      final cryptoService = ref.watch(cryptoServiceProvider);
      final autenticacaoService = ref.watch(autenticacaoNuvemServiceProvider);
      return IdentityFormViewModel(
        repository,
        cryptoService,
        autenticacaoService,
      );
    });

final hasIdentityProvider = FutureProvider<bool>((ref) async {
  final repository = ref.watch(identityRepositoryProvider);
  final autenticacaoService = ref.watch(autenticacaoNuvemServiceProvider);
  final possuiLocal = await repository.hasIdentity();
  final sessaoOidc = await autenticacaoService.obterSessaoAtual();
  final estavaAutenticado = sessaoOidc != null;
  void aoAlterarSessao() {
    final autenticadoAgora = autenticacaoService.sessaoListenable.value != null;
    if (autenticadoAgora != estavaAutenticado) {
      ref.invalidateSelf();
    }
  }

  autenticacaoService.sessaoListenable.addListener(aoAlterarSessao);
  ref.onDispose(
    () => autenticacaoService.sessaoListenable.removeListener(aoAlterarSessao),
  );
  return possuiLocal && estavaAutenticado;
});

final currentIdentityProvider = FutureProvider<IdentityRecord?>((ref) async {
  final repository = ref.watch(identityRepositoryProvider);
  return await repository.getCurrentIdentity();
});
