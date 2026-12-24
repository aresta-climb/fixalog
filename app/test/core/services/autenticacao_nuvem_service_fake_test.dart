// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:io';
import 'dart:typed_data';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../fakes/crypto_service_fake.dart';
import 'autenticacao_nuvem_service_fake.dart';

void main() {
  group('AutenticacaoNuvemServiceFake', () {
    test('Realiza login OIDC Google/Apple vinculando rawNonce da chave pública e atualiza perfil/avatar R2 mantendo chave', () async {
      final crypto = CryptoServiceFake();
      final fake = AutenticacaoNuvemServiceFake(crypto: crypto);

      final sessao = await fake.entrarComProvedorOidc(ProvedorOidc.google);
      expect(sessao.provedor, equals(ProvedorOidc.google));
      expect(sessao.autorIdPublico, equals('x8siJek3FiG3aB'));
      expect(sessao.nomeCompleto, equals('Renato Ferreira'));
      expect(sessao.clubeAssociacao, equals('FEMERJ'));
      expect(
        AutenticacaoNuvemService.validarNonceNoIdToken(
          idTokenOidc: sessao.atestadoOidcJwt,
          rawNonceEsperado: sessao.fingerprintChavePublica,
        ),
        isTrue,
      );
      expect(await crypto.obterAtestadoOidcJwt(), equals(sessao.atestadoOidcJwt));

      final sessaoAtualizada = await fake.atualizarPerfilConta(
        nomeCompleto: 'Renato Silva',
        clubeAssociacao: 'CEC',
        bytesAvatarWebp: Uint8List.fromList([1, 2, 3]),
      );
      expect(sessaoAtualizada?.nomeCompleto, equals('Renato Silva'));
      expect(sessaoAtualizada?.clubeAssociacao, equals('CEC'));
      expect(
        sessaoAtualizada?.avatarUrl,
        startsWith(
          'https://serving.arestaclimb.com/perfil/x8siJek3FiG3aB/avatar.webp?v=',
        ),
      );
      expect(
        sessaoAtualizada?.fingerprintChavePublica,
        equals(sessao.fingerprintChavePublica),
      );

      final semAvatar = await fake.atualizarPerfilConta(
        nomeCompleto: 'Renato Silva',
        clubeAssociacao: 'Não sou associado',
        removerAvatar: true,
      );
      expect(semAvatar?.avatarUrl, isNull);
      expect(semAvatar?.clubeAssociacao, isEmpty);

      final reatestado = await fake.vincularChaveLocalAoProvedorOidc(
        ProvedorOidc.apple,
      );
      expect(reatestado.provedor, equals(ProvedorOidc.apple));
      expect(await fake.obterTokenAppCheck(), equals('app_check_token_valido'));

      await fake.encerrarSessao();
      expect(await fake.obterSessaoAtual(), isNull);
    });

    test('Simula cancelamento voluntário, falhas tipadas OIDC, erro customizado e falha no App Check', () async {
      final crypto = CryptoServiceFake();
      final fakeCancelado = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        deveCancelarLogin: true,
      );
      await expectLater(
        fakeCancelado.entrarComProvedorOidc(ProvedorOidc.apple),
        throwsA(isA<ExcecaoAutenticacaoCancelada>()),
      );

      final fakeErroCustomizado = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        erroCustomizadoLogin: const SocketException('Sem sinal na montanha'),
      );
      await expectLater(
        fakeErroCustomizado.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(isA<SocketException>()),
      );

      final fakeSemConta = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        deveSimularSemCredencialDispositivo: true,
        tokenAppCheckRetornado: null,
      );
      await expectLater(
        fakeSemConta.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having(
                (e) => e.semCredencialDispositivo,
                'semCredencialDispositivo',
                isTrue,
              )
              .having(
                (e) => e.codigoErroNativo,
                'codigoErroNativo',
                'sem_credencial_dispositivo',
              ),
        ),
      );
      expect(await fakeSemConta.obterTokenAppCheck(), isNull);

      final fake = AutenticacaoNuvemServiceFake(
        crypto: crypto,
        deveFalharLogin: true,
        deveFalharAppCheck: true,
      );

      await expectLater(
        fake.entrarComProvedorOidc(ProvedorOidc.google),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having(
                (e) => e.codigoErroServidor,
                'codigoErroServidor',
                'provider_disabled',
              ),
        ),
      );
      await expectLater(fake.obterTokenAppCheck(), throwsException);
      expect(
        await fake.atualizarPerfilConta(
          nomeCompleto: 'Sem Sessao',
          clubeAssociacao: '',
        ),
        isNull,
      );
    });

    test('login em carência expõe sessão bloqueada e impede edição de perfil e sincronização de idioma', () async {
      final fake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
      );

      final sessao = await fake.entrarComProvedorOidc(ProvedorOidc.google);
      expect(sessao.estaEmCarenciaExclusao, isTrue);
      expect(fake.sessaoListenable.value, equals(sessao));
      expect(await fake.carregarSessaoInicial(), equals(sessao));

      await fake.sincronizarIdiomaPreferido(
        'es',
        possuiPreferenciaExplicitaLocal: true,
      );
      expect(fake.idiomasSincronizados, isEmpty);
      await expectLater(
        fake.atualizarPerfilConta(nomeCompleto: 'Novo', clubeAssociacao: ''),
        throwsA(
          isA<ExcecaoAutenticacaoOidc>().having(
            (e) => e.contaEmCarencia,
            'contaEmCarencia',
            isTrue,
          ),
        ),
      );
    });

    test('reconciliarSessaoEPerfil contabiliza chamadas e respeita reconciliacaoOverride', () async {
      final fake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
      );
      final sessao = await fake.entrarComProvedorOidc(ProvedorOidc.google);

      expect(await fake.reconciliarSessaoEPerfil(), equals(sessao));
      expect(fake.chamadasReconciliacao, equals(1));

      final sessaoReativada = sessao.copiarCom(limparExclusaoAgendadaEm: true);
      fake.reconciliacaoOverride = () async => sessaoReativada;
      expect(await fake.reconciliarSessaoEPerfil(), equals(sessaoReativada));
      expect(fake.chamadasReconciliacao, equals(2));
    });

    test('cancelarExclusaoConta ativa contaJaExcluidaListenable quando contaJaExcluida', () async {
      final fake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
        resultadoCancelamentoConfigurado:
            ResultadoCancelamentoExclusao.contaJaExcluida,
      );
      await fake.entrarComProvedorOidc(ProvedorOidc.google);

      expect(
        await fake.cancelarExclusaoConta(),
        equals(ResultadoCancelamentoExclusao.contaJaExcluida),
      );
      expect(fake.contaJaExcluidaListenable.value, isTrue);
    });

    test('cancelarExclusaoConta remove carência e libera sincronização de idioma quando cancelado', () async {
      final fake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
        resultadoCancelamentoConfigurado:
            ResultadoCancelamentoExclusao.cancelado,
      );
      await fake.entrarComProvedorOidc(ProvedorOidc.google);

      expect(
        await fake.cancelarExclusaoConta(),
        equals(ResultadoCancelamentoExclusao.cancelado),
      );
      expect(fake.sessaoListenable.value?.estaEmCarenciaExclusao, isFalse);
      expect(fake.contaJaExcluidaListenable.value, isFalse);

      await fake.sincronizarIdiomaPreferido(
        'fr',
        possuiPreferenciaExplicitaLocal: true,
      );
      expect(fake.idiomasSincronizados.single.codigoIdioma, equals('fr'));
    });

    test('cancelarExclusaoConta mantém sessão em carência no portão quando sessaoRevogada', () async {
      final fake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
        resultadoCancelamentoConfigurado:
            ResultadoCancelamentoExclusao.sessaoRevogada,
      );
      final sessao = await fake.entrarComProvedorOidc(ProvedorOidc.google);

      expect(
        await fake.cancelarExclusaoConta(),
        equals(ResultadoCancelamentoExclusao.sessaoRevogada),
      );
      expect(fake.sessaoListenable.value, equals(sessao));
      expect(fake.sessaoListenable.value?.estaEmCarenciaExclusao, isTrue);
    });

    test('helpers de teste atualizam sessaoListenable e contaJaExcluidaListenable reativamente', () async {
      final fake = AutenticacaoNuvemServiceFake(
        crypto: CryptoServiceFake(),
        exclusaoAgendadaRetornadaOidc: DateTime.utc(2026, 7, 22, 10),
      );
      final sessao = await fake.entrarComProvedorOidc(ProvedorOidc.google);
      await fake.encerrarSessao();

      fake.atualizarSessaoParaTeste(sessao);
      expect(fake.sessaoListenable.value, equals(sessao));

      fake.marcarContaJaExcluidaParaTeste(true);
      expect(fake.contaJaExcluidaListenable.value, isTrue);
    });
  });
}
