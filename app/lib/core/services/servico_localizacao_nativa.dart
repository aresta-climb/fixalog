// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Par de coordenadas geográficas capturadas pelo receptor GPS do dispositivo.
class CoordenadasLocalizacao {
  /// Latitude em graus decimais (WGS84).
  final double latitude;

  /// Longitude em graus decimais (WGS84).
  final double longitude;

  /// Cria um par imutável de coordenadas geográficas.
  const CoordenadasLocalizacao({
    required this.latitude,
    required this.longitude,
  });
}

/// Fronteira fina de acesso ao hardware de geolocalização do dispositivo.
///
/// Isola a superfície do plugin `geolocator` para testes com Fakes tipados sem
/// `extends Fake` nem mutação global de `GeolocatorPlatform.instance`.
abstract interface class ServicoLocalizacaoNativa {
  /// Indica se o serviço de localização (GPS) do sistema operacional está habilitado.
  Future<bool> servicoHabilitado();

  /// Consulta o estado atual da permissão de localização do aplicativo.
  Future<LocationPermission> verificarPermissao();

  /// Solicita permissão de localização ao usuário no sistema operacional.
  Future<LocationPermission> solicitarPermissao();

  /// Obtém a posição geográfica atual em alta precisão.
  Future<CoordenadasLocalizacao> obterPosicaoAtual();
}

/// Implementação de produção de [ServicoLocalizacaoNativa] sobre [Geolocator].
class ServicoLocalizacaoGeolocator implements ServicoLocalizacaoNativa {
  /// Cria a implementação padrão delegando para o plugin `geolocator`.
  const ServicoLocalizacaoGeolocator();

  @override
  Future<bool> servicoHabilitado() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermission> verificarPermissao() =>
      Geolocator.checkPermission();

  @override
  Future<LocationPermission> solicitarPermissao() =>
      Geolocator.requestPermission();

  @override
  Future<CoordenadasLocalizacao> obterPosicaoAtual() async {
    final posicao = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return CoordenadasLocalizacao(
      latitude: posicao.latitude,
      longitude: posicao.longitude,
    );
  }
}

/// Provider Riverpod da fronteira nativa de geolocalização.
final servicoLocalizacaoNativaProvider = Provider<ServicoLocalizacaoNativa>((
  ref,
) {
  return const ServicoLocalizacaoGeolocator();
});
