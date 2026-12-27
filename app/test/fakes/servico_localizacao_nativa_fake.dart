// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:fixalog/core/services/servico_localizacao_nativa.dart';
import 'package:geolocator/geolocator.dart' show LocationPermission;

/// Fake determinístico em memória de [ServicoLocalizacaoNativa] para testes de
/// captura de GPS sem `extends Fake` nem mutação de `GeolocatorPlatform.instance`.
class ServicoLocalizacaoNativaFake implements ServicoLocalizacaoNativa {
  /// Indica se o serviço de GPS do dispositivo está ativado.
  bool gpsAtivado;

  /// Permissão retornada por [verificarPermissao].
  LocationPermission permissaoAtual;

  /// Permissão retornada por [solicitarPermissao].
  LocationPermission permissaoAposSolicitacao;

  /// Coordenadas retornadas por [obterPosicaoAtual].
  CoordenadasLocalizacao coordenadasRetornadas;

  /// Quantidade de vezes que [solicitarPermissao] foi invocado.
  int chamadasSolicitarPermissao = 0;

  /// Cria uma instância configurável de [ServicoLocalizacaoNativaFake].
  ServicoLocalizacaoNativaFake({
    this.gpsAtivado = true,
    this.permissaoAtual = LocationPermission.whileInUse,
    this.permissaoAposSolicitacao = LocationPermission.whileInUse,
    this.coordenadasRetornadas = const CoordenadasLocalizacao(
      latitude: -22.4955,
      longitude: -43.0011,
    ),
  });

  @override
  Future<bool> servicoHabilitado() async => gpsAtivado;

  @override
  Future<LocationPermission> verificarPermissao() async => permissaoAtual;

  @override
  Future<LocationPermission> solicitarPermissao() async {
    chamadasSolicitarPermissao++;
    permissaoAtual = permissaoAposSolicitacao;
    return permissaoAposSolicitacao;
  }

  @override
  Future<CoordenadasLocalizacao> obterPosicaoAtual() async =>
      coordenadasRetornadas;
}
