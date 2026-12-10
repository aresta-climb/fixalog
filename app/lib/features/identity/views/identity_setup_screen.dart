// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/contratos/identidade_perfil.g.dart';
import '../../../core/l10n/resolvedor_idioma.dart';
import '../../../core/services/autenticacao_nuvem_service.dart';
import '../../home/views/home_screen.dart';
import '../../settings/views/tela_configuracoes.dart';
import '../viewmodels/identity_form_view_model.dart';

/// Tela de configuração de identidade em 2 etapas unificada com `public.perfis`:
/// 1. Autenticação OIDC in-app (Google / Apple).
/// 2. Confirmação do Nome Público de Exibição, Avatar (`512x512` WebP no R2 ou avatar padrão)
///    e Clube/Associação do Brasil, geração da chave ECDSA P-256 e permissões nativas.
class IdentitySetupScreen extends ConsumerStatefulWidget {
  final Future<void> Function()? solicitadorPermissoes;

  const IdentitySetupScreen({super.key, this.solicitadorPermissoes});

  @override
  ConsumerState<IdentitySetupScreen> createState() =>
      _IdentitySetupScreenState();
}

class _IdentitySetupScreenState extends ConsumerState<IdentitySetupScreen> {
  final _nomeController = TextEditingController();
  final _clubeController = TextEditingController();
  String _opcaoClubeSelecionada = opcaoNaoAssociado;

  @override
  void initState() {
    super.initState();
    final estadoAtual = ref.read(identityFormViewModelProvider);
    final identidadeAtual = ref.read(currentIdentityProvider).valueOrNull;
    final clubeLocal = identidadeAtual?.clubeAssociacao ?? '';
    _nomeController.text =
        estadoAtual.nomeSugerido ?? identidadeAtual?.nome ?? '';
    final clubeInicial =
        estadoAtual.clubeSugerido ?? (clubeLocal == 'N/A' ? '' : clubeLocal);
    _sincronizarClubeInicial(clubeInicial);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(identityFormViewModelProvider.notifier)
          .carregarSessaoExistente();
    });
  }

  void _sincronizarClubeInicial(String? clubeBruto) {
    final limpo = clubeBruto?.trim() ?? '';
    if (limpo.isEmpty || limpo == opcaoNaoAssociado) {
      _opcaoClubeSelecionada = opcaoNaoAssociado;
      _clubeController.clear();
    } else if (catalogoClubesAssociacoesBrasil.contains(limpo)) {
      _opcaoClubeSelecionada = limpo;
      _clubeController.text = limpo;
    } else {
      _opcaoClubeSelecionada = opcaoOutroClube;
      _clubeController.text = limpo;
    }
  }

  String _obterClubeEfetivoParaSubmissao() {
    if (_opcaoClubeSelecionada == opcaoNaoAssociado) {
      return '';
    }
    if (_opcaoClubeSelecionada == opcaoOutroClube) {
      return _clubeController.text;
    }
    return _opcaoClubeSelecionada;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _clubeController.dispose();
    super.dispose();
  }

  Future<void> _solicitarPermissoesDispositivo() async {
    final solicitador = widget.solicitadorPermissoes;
    if (solicitador != null) {
      await solicitador();
      return;
    }
    await [Permission.camera, Permission.locationWhenInUse].request();
  }

  Future<void> _abrirSeletorClubesPesquisavel(
    BuildContext context, {
    required bool ehPt,
  }) async {
    var termoBusca = '';
    final escolhido = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final termo = termoBusca.trim().toLowerCase();
            final filtrados = termo.isEmpty
                ? catalogoClubesAssociacoesBrasil
                : catalogoClubesAssociacoesBrasil
                      .where((c) => c.toLowerCase().contains(termo))
                      .toList(growable: false);
            final opcoes = <String>[
              opcaoNaoAssociado,
              ...filtrados,
              opcaoOutroClube,
            ];
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 12,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const Key('campo_pesquisar_clube_fixalog'),
                        onChanged: (valor) =>
                            setModalState(() => termoBusca = valor),
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: ehPt
                              ? 'Pesquisar federação, associação ou clube...'
                              : 'Search climbing club or federation...',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Color(0xFFFF6B00),
                          ),
                          filled: true,
                          fillColor: const Color(0xFF282A2C),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: opcoes.length,
                          itemBuilder: (_, indice) {
                            final item = opcoes[indice];
                            final ativo = item == _opcaoClubeSelecionada;
                            return ListTile(
                              dense: true,
                              title: Text(
                                item,
                                style: TextStyle(
                                  color: ativo
                                      ? const Color(0xFFFF6B00)
                                      : Colors.white,
                                  fontWeight: ativo
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 13.5,
                                ),
                              ),
                              trailing: ativo
                                  ? const Icon(
                                      Icons.check,
                                      color: Color(0xFFFF6B00),
                                      size: 18,
                                    )
                                  : null,
                              onTap: () => Navigator.of(sheetCtx).pop(item),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (escolhido != null && mounted) {
      setState(() {
        _opcaoClubeSelecionada = escolhido;
        if (escolhido == opcaoNaoAssociado) {
          _clubeController.clear();
        } else if (escolhido == opcaoOutroClube) {
          if (catalogoClubesAssociacoesBrasil.contains(_clubeController.text)) {
            _clubeController.clear();
          }
        } else {
          _clubeController.text = escolhido;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(identityFormViewModelProvider);
    final locale = ResolvedorIdioma.obterLocaleEfetivo(context, ref);
    final l10n = ResolvedorIdioma.obterTraducoes(locale);
    final ehPt = locale.languageCode == 'pt';
    final exibirBotaoApple = Theme.of(context).platform == TargetPlatform.iOS;

    ref.listen<IdentityFormState>(identityFormViewModelProvider, (
      previous,
      next,
    ) {
      if (next.nomeSugerido != null &&
          next.nomeSugerido!.isNotEmpty &&
          _nomeController.text.trim().isEmpty) {
        _nomeController.text = next.nomeSugerido!;
      }
      if (next.clubeSugerido != null &&
          next.clubeSugerido!.isNotEmpty &&
          _clubeController.text.trim().isEmpty &&
          _opcaoClubeSelecionada == opcaoNaoAssociado) {
        setState(() {
          _sincronizarClubeInicial(next.clubeSugerido);
        });
      }
      if (!(previous?.isSuccess ?? false) && next.isSuccess) {
        ref.invalidate(currentIdentityProvider);
        ref.invalidate(hasIdentityProvider);
        ref.invalidate(sessaoOidcConfigProvider);
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          navigator.pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        }
      }
      if (next.errorMessage != null &&
          (previous?.errorMessage != next.errorMessage)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Theme.of(context).colorScheme.errorContainer,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final podeVoltar = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF2D3328),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2D3328),
              Color(0xFF455A46),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (podeVoltar) ...[
                          IconButton(
                            key: const Key('botao_voltar_identidade'),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 28,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),
                        ],
                        const Icon(
                          Icons.credit_card_outlined,
                          color: Color(0xFFFF6B00),
                          size: 28,
                        ),
                      ],
                    ),
                    Icon(
                      Icons.shield_outlined,
                      color: Colors.white.withValues(alpha: 0.6),
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                Text(
                  'FIXA',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 72,
                    height: 0.9,
                    color: const Color(0xFFFF6B00),
                  ),
                ),
                Text(
                  'LOG',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 72,
                    height: 0.9,
                    color: const Color(0xFFFF6B00),
                  ),
                ),
                const SizedBox(height: 12),
                Container(width: 60, height: 4, color: const Color(0xFFFF6B00)),
                const SizedBox(height: 32),

                if (state.sessaoNuvem == null) ...[
                  Text(
                    ehPt
                        ? 'CONTA DE IDENTIDADE CRIPTOGRÁFICA (OBRIGATÓRIO)'
                        : 'CRYPTOGRAPHIC IDENTITY ACCOUNT (REQUIRED)',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFFFB693),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    exibirBotaoApple
                        ? (ehPt
                              ? 'Entre com sua conta Google ou Apple para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.'
                              : 'Sign in with your Google or Apple account to bind your forensic identity and load your unified Aresta Climb profile.')
                        : (ehPt
                              ? 'Entre com sua conta Google para vincular sua identidade pericial e carregar seu perfil unificado do Aresta Climb.'
                              : 'Sign in with your Google account to bind your forensic identity and load your unified Aresta Climb profile.'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      key: const Key('botao_login_google'),
                      onPressed: () {
                        ref
                            .read(identityFormViewModelProvider.notifier)
                            .autenticarComProvedor(
                              ProvedorOidc.google,
                              locale: locale,
                            );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1F1F1F),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(
                        Icons.g_mobiledata,
                        size: 28,
                        color: Color(0xFF4285F4),
                      ),
                      label: Text(
                        ehPt
                            ? 'Continuar com o Google'
                            : 'Continue with Google',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (exibirBotaoApple) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        key: const Key('botao_login_apple'),
                        onPressed: () {
                          ref
                              .read(identityFormViewModelProvider.notifier)
                              .autenticarComProvedor(
                                ProvedorOidc.apple,
                                locale: locale,
                              );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(
                          Icons.apple,
                          size: 24,
                          color: Colors.white,
                        ),
                        label: Text(
                          ehPt
                              ? 'Continuar com a Apple'
                              : 'Continue with Apple',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ] else ...[
                  Container(
                    key: const Key('badge_sessao_oidc'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1C1E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFAED09F)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified,
                          color: Color(0xFFAED09F),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${state.sessaoNuvem!.provedor.valor.toUpperCase()} • ${state.sessaoNuvem!.email}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          key: const Key('botao_trocar_conta_oidc'),
                          onPressed: () {
                            _nomeController.clear();
                            _clubeController.clear();
                            setState(() {
                              _opcaoClubeSelecionada = opcaoNaoAssociado;
                            });
                            ref
                                .read(identityFormViewModelProvider.notifier)
                                .trocarConta();
                            ref.invalidate(hasIdentityProvider);
                            ref.invalidate(sessaoOidcConfigProvider);
                          },
                          child: Text(
                            ehPt ? 'Trocar' : 'Switch',
                            style: const TextStyle(
                              color: Color(0xFFFF6B00),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Seção de Avatar Unificado (512x512 WebP R2 ou Avatar Padrão)
                  Container(
                    key: const Key('secao_avatar_perfil_fixalog'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1C1E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFF282A2C),
                          backgroundImage: state.novosBytesAvatarWebp != null
                              ? MemoryImage(state.novosBytesAvatarWebp!)
                              : null,
                          child: state.novosBytesAvatarWebp == null
                              ? Icon(
                                  state.possuiAvatarPersonalizado
                                      ? Icons.account_circle
                                      : Icons.terrain_rounded,
                                  color: const Color(0xFFFF6B00),
                                  size: 26,
                                )
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              TextButton.icon(
                                key: const Key('botao_alterar_avatar_fixalog'),
                                onPressed: () => ref
                                    .read(identityFormViewModelProvider.notifier)
                                    .selecionarFotoAvatar(),
                                icon: const Icon(
                                  Icons.photo_camera_outlined,
                                  color: Color(0xFFFF6B00),
                                  size: 18,
                                ),
                                label: Text(
                                  ehPt ? 'Escolher foto' : 'Choose photo',
                                  style: const TextStyle(
                                    color: Color(0xFFFF6B00),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (state.possuiAvatarPersonalizado)
                                TextButton(
                                  key: const Key('botao_avatar_padrao_fixalog'),
                                  onPressed: () => ref
                                      .read(
                                        identityFormViewModelProvider.notifier,
                                      )
                                      .usarAvatarPadraoAresta(),
                                  child: Text(
                                    ehPt
                                        ? 'Usar avatar padrão'
                                        : 'Use default avatar',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.7),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Campo Nome Público Unificado
                  Text(
                    ehPt
                        ? 'NOME PÚBLICO DE EXIBIÇÃO (ARESTA CLIMB & FIXALOG)'
                        : l10n.identidadeLabelNome,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFFFB693),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _nomeController,
                    maxLength: limiteCaracteresNomePublico,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: ehPt
                          ? 'EX: TONICO / ALEX HONNOLD'
                          : l10n.identidadeHintNome,
                      hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      filled: true,
                      fillColor: const Color(0xFF1A1C1E),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Color(0xFFFF6B00),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                    ),
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ehPt
                        ? 'Outros usuários verão este nome público nos laudos assinados, croquis e comentários do ecossistema Aresta Climb.'
                        : 'Other users will see this public display name across signed reports, topos, and community comments in Aresta Climb.',
                    key: const Key('aviso_nome_publico_aresta'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Campo Clube / Associação Pesquisável
                  Text(
                    ehPt
                        ? 'CLUBE / ASSOCIAÇÃO DE ESCALADA (OPCIONAL)'
                        : l10n.identidadeLabelAssociacao,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFFFB693),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    key: const Key('botao_selecionar_clube_fixalog'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () =>
                        _abrirSeletorClubesPesquisavel(context, ehPt: ehPt),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1C1E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _opcaoClubeSelecionada,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: Color(0xFFFF6B00),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_opcaoClubeSelecionada == opcaoOutroClube) ...[
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('campo_clube_outro_fixalog'),
                      controller: _clubeController,
                      maxLength: limiteCaracteresClubeAssociacao,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: ehPt
                            ? 'EX: ACEC-MG'
                            : l10n.identidadeHintAssociacao,
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF1A1C1E),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: Color(0xFFFF6B00),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),
                      ),
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ],

                  const SizedBox(height: 28),

                  // Card de Segurança de Hardware (Chave Criptográfica)
                  Container(
                    key: const Key('card_seguranca_hardware'),
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1C1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              color: Color(0xFFAED09F),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ehPt
                                    ? 'SEGURANÇA DE HARDWARE'
                                    : l10n.identidadeTituloInicial,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: const Color(0xFFAED09F),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          ehPt
                              ? 'Ao prosseguir, uma chave privada ECDSA P-256 será gerada no cofre criptografado deste dispositivo e vinculada ao seu login Google ou Apple (OpenPubkey). Suas manutenções serão assinadas digitalmente com autoria verificável.'
                              : l10n.identidadeSubtituloInicial,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: const Color(0xFFFFB693),
                                fontSize: 14,
                                height: 1.5,
                              ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Card de Permissões do Dispositivo
                  Container(
                    key: const Key('card_permissoes_dispositivo'),
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1C1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.perm_device_information_outlined,
                              color: Color(0xFFAED09F),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ehPt
                                    ? 'PERMISSÕES DO DISPOSITIVO'
                                    : 'DEVICE PERMISSIONS',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: const Color(0xFFAED09F),
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF282A2C),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                ehPt ? 'ACESSO À CÂMERA' : 'CAMERA ACCESS',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: const Color(0xFFFF6B00),
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF282A2C),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                color: Colors.white70,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                ehPt ? 'LOCALIZAÇÃO (GPS)' : 'LOCATION (GPS)',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: const Color(0xFFFF6B00),
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Botão Tátil de Ação
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      key: const Key('botao_gerar_chaves_entrar'),
                      onPressed: () async {
                        FocusScope.of(context).unfocus();
                        await _solicitarPermissoesDispositivo();
                        await ref
                            .read(identityFormViewModelProvider.notifier)
                            .submitIdentity(
                              _nomeController.text,
                              _obterClubeEfetivoParaSubmissao(),
                              exigirAutenticacaoOidc: true,
                              locale: locale,
                            );
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              ehPt
                                  ? 'GERAR CHAVES E ENTRAR'
                                  : l10n.identidadeBotaoGerarChaves,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(Icons.key, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
