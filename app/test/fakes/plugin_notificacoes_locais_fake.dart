// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'package:fixalog/core/services/gerenciador_notificacao_upload_laudo.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Registro de uma chamada de exibição ou início de serviço em primeiro plano
/// capturada pelo [PluginNotificacoesLocaisFake].
class RegistroNotificacaoExibidaFake {
  /// Identificador numérico da notificação.
  final int id;

  /// Título exibido na notificação.
  final String? titulo;

  /// Corpo de texto exibido na notificação.
  final String? corpo;

  /// Payload de navegação associado à notificação.
  final String? payload;

  /// Detalhes gerais da notificação (quando exibida via `exibir`).
  final NotificationDetails? detalhes;

  /// Detalhes específicos do Android (quando exibida via `iniciarServicoPrimeiroPlanoAndroid`).
  final AndroidNotificationDetails? detalhesAndroid;

  /// Tipos de serviço em primeiro plano solicitados no Android.
  final Set<AndroidServiceForegroundType>? tiposServicoPrimeiroPlano;

  /// Cria um registro imutável da notificação capturada em memória.
  const RegistroNotificacaoExibidaFake({
    required this.id,
    this.titulo,
    this.corpo,
    this.payload,
    this.detalhes,
    this.detalhesAndroid,
    this.tiposServicoPrimeiroPlano,
  });
}

/// Estado Fake em memória das operações específicas de notificações Android.
class ImplementacaoAndroidNotificacoesFake {
  /// Canais de notificação criados durante o teste.
  final List<AndroidNotificationChannel> canaisCriados = [];

  /// Serviços em primeiro plano iniciados ou atualizados durante o teste.
  final List<RegistroNotificacaoExibidaFake> servicosIniciados = [];

  /// Quantidade de vezes que a permissão de notificações foi solicitada.
  int chamadasSolicitarPermissao = 0;

  /// Quantidade de vezes que `pararServicoPrimeiroPlanoAndroid` foi invocado.
  int chamadasPararServicoPrimeiroPlano = 0;

  /// Resultado configurável para `solicitarPermissaoAndroid`.
  bool? resultadoPermissao = true;

  /// Erro opcional a ser lançado ao criar canal de notificação.
  Object? erroAoCriarCanal;

  /// Erro opcional a ser lançado ao solicitar permissão.
  Object? erroAoSolicitarPermissao;

  /// Erro opcional a ser lançado ao iniciar o serviço em primeiro plano.
  Object? erroAoIniciarServicoPrimeiroPlano;

  /// Erro opcional a ser lançado ao parar o serviço em primeiro plano.
  Object? erroAoPararServicoPrimeiroPlano;

  /// Registra a criação de um canal de notificação Android.
  Future<void> createNotificationChannel(
    AndroidNotificationChannel channel,
  ) async {
    if (erroAoCriarCanal != null) {
      throw erroAoCriarCanal!;
    }
    canaisCriados.add(channel);
  }

  /// Registra a solicitação de permissão de notificações Android.
  Future<bool?> requestNotificationsPermission() async {
    if (erroAoSolicitarPermissao != null) {
      throw erroAoSolicitarPermissao!;
    }
    chamadasSolicitarPermissao++;
    return resultadoPermissao;
  }

  /// Registra a inicialização do Foreground Service Android.
  Future<void> startForegroundService({
    required int id,
    String? title,
    String? body,
    AndroidNotificationDetails? notificationDetails,
    String? payload,
    Set<AndroidServiceForegroundType>? foregroundServiceTypes,
  }) async {
    if (erroAoIniciarServicoPrimeiroPlano != null) {
      throw erroAoIniciarServicoPrimeiroPlano!;
    }
    servicosIniciados.add(
      RegistroNotificacaoExibidaFake(
        id: id,
        titulo: title,
        corpo: body,
        payload: payload,
        detalhesAndroid: notificationDetails,
        tiposServicoPrimeiroPlano: foregroundServiceTypes,
      ),
    );
  }

  /// Registra a interrupção do Foreground Service Android.
  Future<void> stopForegroundService() async {
    if (erroAoPararServicoPrimeiroPlano != null) {
      throw erroAoPararServicoPrimeiroPlano!;
    }
    chamadasPararServicoPrimeiroPlano++;
  }
}

/// Estado Fake em memória das operações específicas de notificações iOS.
class ImplementacaoIOSNotificacoesFake {
  /// Quantidade de vezes que `solicitarPermissaoIOS` foi chamado.
  int chamadasSolicitarPermissao = 0;

  /// Último valor de `alert` recebido em `solicitarPermissaoIOS`.
  bool? ultimoAlertaSolicitado;

  /// Último valor de `badge` recebido em `solicitarPermissaoIOS`.
  bool? ultimoBadgeSolicitado;

  /// Último valor de `sound` recebido em `solicitarPermissaoIOS`.
  bool? ultimoSomSolicitado;

  /// Resultado configurável para `solicitarPermissaoIOS`.
  bool? resultadoPermissao = true;

  /// Erro opcional a ser lançado ao solicitar permissões no iOS.
  Object? erroAoSolicitarPermissao;

  /// Registra a solicitação de permissões no iOS.
  Future<bool?> requestPermissions({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  }) async {
    if (erroAoSolicitarPermissao != null) {
      throw erroAoSolicitarPermissao!;
    }
    chamadasSolicitarPermissao++;
    ultimoAlertaSolicitado = alert;
    ultimoBadgeSolicitado = badge;
    ultimoSomSolicitado = sound;
    return resultadoPermissao;
  }
}

/// Implementação Fake determinística e 100% tipada em memória de [ClienteNotificacoesLocais].
class PluginNotificacoesLocaisFake implements ClienteNotificacoesLocais {
  /// Implementação Android Fake associada (ou `null` quando simulando ausência).
  ImplementacaoAndroidNotificacoesFake? androidFake;

  /// Implementação iOS Fake associada (ou `null` quando simulando ausência).
  ImplementacaoIOSNotificacoesFake? iosFake;

  /// Configurações recebidas na chamada `inicializar`.
  InitializationSettings? configuracoesInicializadas;

  /// Callback registrado em `inicializar` para cliques em notificações.
  DidReceiveNotificationResponseCallback? callbackRespostaNotificacao;

  /// Lista de todas as notificações exibidas via `exibir`.
  final List<RegistroNotificacaoExibidaFake> notificacoesExibidas = [];

  /// Lista de IDs de notificações canceladas via `cancelar`.
  final List<int> idsCancelados = [];

  /// Resultado configurável de `inicializar`.
  bool? resultadoInicializacao = true;

  /// Erro opcional a ser lançado em `inicializar`.
  Object? erroAoInicializar;

  /// Erro opcional a ser lançado em `exibir`.
  Object? erroAoExibir;

  /// Erro opcional a ser lançado em `cancelar`.
  Object? erroAoCancelar;

  /// Cria uma instância Fake com implementações Android e iOS habilitadas por padrão.
  PluginNotificacoesLocaisFake({
    ImplementacaoAndroidNotificacoesFake? android,
    ImplementacaoIOSNotificacoesFake? ios,
    bool habilitarAndroidPorPadrao = true,
    bool habilitarIOSPorPadrao = true,
  }) : androidFake =
           android ??
           (habilitarAndroidPorPadrao
               ? ImplementacaoAndroidNotificacoesFake()
               : null),
       iosFake =
           ios ??
           (habilitarIOSPorPadrao ? ImplementacaoIOSNotificacoesFake() : null);

  @override
  Future<bool?> inicializar({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  }) async {
    if (erroAoInicializar != null) {
      throw erroAoInicializar!;
    }
    configuracoesInicializadas = settings;
    callbackRespostaNotificacao = onDidReceiveNotificationResponse;
    return resultadoInicializacao;
  }

  /// Simula o toque do usuário em uma notificação exibida ou em uma ação da notificação, disparando o callback registrado.
  void simularToqueNotificacao({
    int id = 1,
    String? payload,
    String? actionId,
  }) {
    callbackRespostaNotificacao?.call(
      NotificationResponse(
        notificationResponseType: actionId != null
            ? NotificationResponseType.selectedNotificationAction
            : NotificationResponseType.selectedNotification,
        id: id,
        payload: payload,
        actionId: actionId,
      ),
    );
  }

  @override
  Future<void> criarCanalAndroid(AndroidNotificationChannel channel) async {
    await androidFake?.createNotificationChannel(channel);
  }

  @override
  Future<bool?> solicitarPermissaoAndroid() async {
    return androidFake?.requestNotificationsPermission();
  }

  @override
  Future<bool?> solicitarPermissaoIOS({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  }) async {
    return iosFake?.requestPermissions(
      alert: alert,
      badge: badge,
      sound: sound,
    );
  }

  @override
  Future<bool> iniciarServicoPrimeiroPlanoAndroid({
    required int id,
    String? title,
    String? body,
    AndroidNotificationDetails? notificationDetails,
    String? payload,
    Set<AndroidServiceForegroundType>? foregroundServiceTypes,
  }) async {
    final android = androidFake;
    if (android == null) return false;
    await android.startForegroundService(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload,
      foregroundServiceTypes: foregroundServiceTypes,
    );
    return true;
  }

  @override
  Future<void> pararServicoPrimeiroPlanoAndroid() async {
    await androidFake?.stopForegroundService();
  }

  @override
  Future<void> exibir({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    if (erroAoExibir != null) {
      throw erroAoExibir!;
    }
    notificacoesExibidas.add(
      RegistroNotificacaoExibidaFake(
        id: id,
        titulo: title,
        corpo: body,
        payload: payload,
        detalhes: notificationDetails,
      ),
    );
  }

  @override
  Future<void> cancelar({required int id}) async {
    if (erroAoCancelar != null) {
      throw erroAoCancelar!;
    }
    idsCancelados.add(id);
  }
}
