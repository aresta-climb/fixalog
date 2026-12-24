// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:fixalog/core/services/autenticacao_nuvem_service.dart';
import 'package:fixalog/core/services/coordenador_carencia_exclusao.dart';
import 'package:fixalog/features/identity/viewmodels/conta_exclusao_agendada_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../core/services/autenticacao_nuvem_service_fake.dart';
import '../../../fakes/crypto_service_fake.dart';

void main() {
  late CryptoServiceFake crypto;
  late AutenticacaoNuvemServiceFake authFake;

  setUp(() {
    crypto = CryptoServiceFake();
    authFake = AutenticacaoNuvemServiceFake(
      crypto: crypto,
      sessaoArmazenada: SessaoUsuarioNuvem(
        userId: 'usr-1',
        autorIdPublico: 'aB12cD34eF56gH',
        email: 'renato@arestaclimb.com',
        provedor: ProvedorOidc.google,
        nomeCompleto: 'Renato',
        clubeAssociacao: 'FEMERJ',
        jwtSupabase: 'jwt-1',
        refreshToken: 'rt-1',
        atestadoOidcJwt: 'oidc-1',
        fingerprintChavePublica: 'fp-1',
        exclusaoAgendadaEm: DateTime.utc(2026, 7, 22, 10),
      ),
    );
  });

  group('ContaExclusaoAgendadaViewModel', () {
    test('cancelarExclusao retorna true e retoma monitoramento da fila de sincronização em 204', () async {
      var retomouSync = 0;
      final vm = ContaExclusaoAgendadaViewModel(
        authFake,
        aoRetomarSincronizacao: () async {
          retomouSync++;
        },
      );
      addTearDown(vm.dispose);

      final sucesso = await vm.cancelarExclusao();

      expect(sucesso, isTrue);
      expect(retomouSync, equals(1));
      expect(vm.state.cancelando, isFalse);
      expect(vm.state.tipoErro, isNull);
    });

    test('cancelarExclusao marca contaJaExcluida e bloqueia novo cancelamento em PT404', () async {
      authFake.resultadoCancelamentoConfigurado =
          ResultadoCancelamentoExclusao.contaJaExcluida;
      final vm = ContaExclusaoAgendadaViewModel(authFake);
      addTearDown(vm.dispose);

      final sucesso = await vm.cancelarExclusao();

      expect(sucesso, isFalse);
      expect(vm.state.contaJaExcluida, isTrue);
      expect(vm.state.podeCancelar, isFalse);
      expect(vm.state.podeSair, isTrue);
    });

    test('cancelarExclusao mapeia semConexao para TipoErroCancelamentoExclusao.semConexao', () async {
      authFake.resultadoCancelamentoConfigurado =
          ResultadoCancelamentoExclusao.semConexao;
      final vm = ContaExclusaoAgendadaViewModel(authFake);
      addTearDown(vm.dispose);

      final sucesso = await vm.cancelarExclusao();

      expect(sucesso, isFalse);
      expect(vm.state.tipoErro, equals(TipoErroCancelamentoExclusao.semConexao));
    });

    test('cancelarExclusao mapeia sessaoRevogada para TipoErroCancelamentoExclusao.sessaoExpirada', () async {
      authFake.resultadoCancelamentoConfigurado =
          ResultadoCancelamentoExclusao.sessaoRevogada;
      final vm = ContaExclusaoAgendadaViewModel(authFake);
      addTearDown(vm.dispose);

      final sucesso = await vm.cancelarExclusao();

      expect(sucesso, isFalse);
      expect(
        vm.state.tipoErro,
        equals(TipoErroCancelamentoExclusao.sessaoExpirada),
      );
    });

    test('cancelarExclusao mapeia erroTecnico para TipoErroCancelamentoExclusao.generico', () async {
      authFake.resultadoCancelamentoConfigurado =
          ResultadoCancelamentoExclusao.erroTecnico;
      final vm = ContaExclusaoAgendadaViewModel(authFake);
      addTearDown(vm.dispose);

      final sucesso = await vm.cancelarExclusao();

      expect(sucesso, isFalse);
      expect(vm.state.tipoErro, equals(TipoErroCancelamentoExclusao.generico));
    });

    test('podeSair permanece habilitado mesmo enquanto cancelarExclusao está em voo', () async {
      final bloqueadorCancelamento = Completer<ResultadoCancelamentoExclusao>();
      authFake.cancelamentoEmVooOverride = () => bloqueadorCancelamento.future;
      final vm = ContaExclusaoAgendadaViewModel(authFake);
      addTearDown(vm.dispose);

      final futuroCancelar = vm.cancelarExclusao();
      await Future<void>.value();

      expect(vm.state.cancelando, isTrue);
      expect(vm.state.podeCancelar, isFalse);
      expect(vm.state.podeSair, isTrue);

      await vm.sairDaConta();
      expect(await authFake.obterSessaoAtual(), isNull);

      bloqueadorCancelamento.complete(ResultadoCancelamentoExclusao.cancelado);
      await futuroCancelar;
      expect(vm.state.saindo, isFalse);
    });

    test('atualiza contaJaExcluida reativamente quando contaJaExcluidaListenable muda para true', () {
      final vm = ContaExclusaoAgendadaViewModel(authFake);
      addTearDown(vm.dispose);

      expect(vm.state.contaJaExcluida, isFalse);
      authFake.marcarContaJaExcluidaParaTeste(true);
      expect(vm.state.contaJaExcluida, isTrue);
      expect(vm.state.podeCancelar, isFalse);
    });

    test('cancelarExclusao conclui sem lançar erro se o ViewModel for descartado com requisição em voo', () async {
      final completer = Completer<ResultadoCancelamentoExclusao>();
      authFake.cancelamentoEmVooOverride = () => completer.future;
      final vm = ContaExclusaoAgendadaViewModel(authFake);

      final futuro = vm.cancelarExclusao();
      vm.dispose();
      completer.complete(ResultadoCancelamentoExclusao.cancelado);

      expect(await futuro, isTrue);
    });
  });
}
