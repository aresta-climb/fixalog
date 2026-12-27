// SPDX-License-Identifier: MPL-2.0
// Copyright (c) 2026 Fixalog Contributors

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Fronteira fina de acesso às notificações locais e Foreground Service nativos.
///
/// Isola apenas os métodos efetivamente consumidos pelo Fixalog para que Fakes
/// de teste implementem o contrato com verificação estática completa (sem `noSuchMethod`).
abstract interface class ClienteNotificacoesLocais {
  /// Inicializa o subsistema nativo de notificações e registra o callback de toque.
  Future<bool?> inicializar({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  });

  /// Cria um canal de notificação no Android (no-op em plataformas sem Android).
  Future<void> criarCanalAndroid(AndroidNotificationChannel channel);

  /// Solicita permissão de notificações no Android (retorna `null` fora do Android).
  Future<bool?> solicitarPermissaoAndroid();

  /// Solicita permissão de notificações no iOS (retorna `null` fora do iOS).
  Future<bool?> solicitarPermissaoIOS({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  });

  /// Inicia ou atualiza o Foreground Service no Android.
  ///
  /// Retorna `true` quando o serviço Android foi acionado e `false` quando a
  /// plataforma atual não expõe implementação Android (ex.: iOS).
  Future<bool> iniciarServicoPrimeiroPlanoAndroid({
    required int id,
    String? title,
    String? body,
    AndroidNotificationDetails? notificationDetails,
    String? payload,
    Set<AndroidServiceForegroundType>? foregroundServiceTypes,
  });

  /// Encerra o Foreground Service no Android (no-op fora do Android).
  Future<void> pararServicoPrimeiroPlanoAndroid();

  /// Exibe ou atualiza uma notificação local padrão.
  Future<void> exibir({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  });

  /// Cancela uma notificação local pelo [id].
  Future<void> cancelar({required int id});
}

/// Implementação de produção de [ClienteNotificacoesLocais] sobre [FlutterLocalNotificationsPlugin].
class ClienteNotificacoesLocaisPlugin implements ClienteNotificacoesLocais {
  final FlutterLocalNotificationsPlugin _plugin;

  /// Cria o adaptador de produção para [FlutterLocalNotificationsPlugin].
  ClienteNotificacoesLocaisPlugin({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  Future<bool?> inicializar({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  }) => _plugin.initialize(
    settings: settings,
    onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
  );

  @override
  Future<void> criarCanalAndroid(AndroidNotificationChannel channel) async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  @override
  Future<bool?> solicitarPermissaoAndroid() async {
    return _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  @override
  Future<bool?> solicitarPermissaoIOS({
    bool alert = false,
    bool badge = false,
    bool sound = false,
  }) async {
    return _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: alert, badge: badge, sound: sound);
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
    final implAndroid = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (implAndroid == null) return false;
    await implAndroid.startForegroundService(
      id: id,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: notificationDetails,
      foregroundServiceTypes: foregroundServiceTypes,
    );
    return true;
  }

  @override
  Future<void> pararServicoPrimeiroPlanoAndroid() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.stopForegroundService();
  }

  @override
  Future<void> exibir({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) => _plugin.show(
    id: id,
    title: title,
    body: body,
    payload: payload,
    notificationDetails: notificationDetails,
  );

  @override
  Future<void> cancelar({required int id}) => _plugin.cancel(id: id);
}

/// Gerenciador de notificações locais *sticky* para o envio de pacotes `.epub`
/// e verificação assíncrona de mídias no servidor Fixalog.
///
/// Mantém uma notificação persistente (`ongoing: true`) com barra de progresso
/// combinada (0–50% envio de blocos + 50–100% verificação de mídias) e, ao
/// concluir (`status_moderacao == 'ativo'`), substitui por uma notificação
/// clicável que reabre o relatório na tela de visualização para compartilhamento.
class GerenciadorNotificacaoUploadLaudo {
  /// Instância compartilhada padrão do gerenciador.
  static final GerenciadorNotificacaoUploadLaudo instancia =
      GerenciadorNotificacaoUploadLaudo._interno();

  ClienteNotificacoesLocais _plugin;
  bool _inicializado = false;
  bool _permissaoSolicitada = false;
  bool _servicoPrimeiroPlanoAtivo = false;
  String? _idSessaoTocadoPendente;

  final StreamController<String> _controladorLaudosSelecionados =
      StreamController<String>.broadcast();
  final StreamController<String> _controladorCancelamentosSolicitados =
      StreamController<String>.broadcast();

  /// Identificador da ação de cancelamento exibida na notificação *sticky* de progresso.
  static const String idAcaoCancelarUpload = 'cancelar_upload';

  /// Callback opcional invocado imediatamente quando o usuário toca na notificação de conclusão.
  void Function(String idSessao)? aoSelecionarLaudoConcluido;

  /// Callback opcional invocado imediatamente quando o usuário toca em "Cancelar envio" na notificação.
  void Function(String idSessao)? aoSolicitarCancelamento;

  /// Canal de eventos emitido sempre que o usuário toca em uma notificação de laudo concluído.
  Stream<String> get streamLaudosSelecionados =>
      _controladorLaudosSelecionados.stream;

  /// Canal de eventos emitido sempre que o usuário toca na ação "Cancelar envio" da notificação *sticky*.
  Stream<String> get streamCancelamentosSolicitados =>
      _controladorCancelamentosSolicitados.stream;

  static const String _idCanalProgresso = 'fixalog_uploads_progresso';
  static const String _nomeCanalProgresso = 'Publicação de Laudos Fixalog';
  static const String _descricaoCanalProgresso =
      'Progresso de envio em blocos e verificação de integridade de laudos periciais';

  static const String _idCanalConclusao = 'fixalog_uploads_concluidos';
  static const String _nomeCanalConclusao = 'Laudos Publicados';
  static const String _descricaoCanalConclusao =
      'Avisos de conclusão da verificação de laudos prontos para compartilhamento';

  GerenciadorNotificacaoUploadLaudo._interno({
    ClienteNotificacoesLocais? plugin,
  }) : _plugin = plugin ?? ClienteNotificacoesLocaisPlugin();

  /// Construtor dedicado para testes com injeção explícita da fronteira de notificações.
  @visibleForTesting
  factory GerenciadorNotificacaoUploadLaudo.paraTestes({
    required ClienteNotificacoesLocais plugin,
  }) {
    return GerenciadorNotificacaoUploadLaudo._interno(plugin: plugin);
  }

  /// Reinicia o estado interno do gerenciador para testes isolados.
  @visibleForTesting
  void reiniciarParaTestes({ClienteNotificacoesLocais? novoPlugin}) {
    if (novoPlugin != null) {
      _plugin = novoPlugin;
    }
    _inicializado = false;
    _permissaoSolicitada = false;
    _servicoPrimeiroPlanoAtivo = false;
    _idSessaoTocadoPendente = null;
    aoSelecionarLaudoConcluido = null;
    aoSolicitarCancelamento = null;
  }

  /// Consome e limpa o `idSessao` da última notificação tocada pelo usuário, se houver.
  String? consumirIdSessaoTocadoPendente() {
    final pendente = _idSessaoTocadoPendente;
    _idSessaoTocadoPendente = null;
    return pendente;
  }

  void _aoReceberToqueNotificacao(NotificationResponse resposta) {
    final payload = resposta.payload?.trim();
    if (payload == null || payload.isEmpty) {
      return;
    }
    if (resposta.actionId == idAcaoCancelarUpload) {
      unawaited(cancelar(payload));
      aoSolicitarCancelamento?.call(payload);
      _controladorCancelamentosSolicitados.add(payload);
      return;
    }
    _idSessaoTocadoPendente = payload;
    aoSelecionarLaudoConcluido?.call(payload);
    _controladorLaudosSelecionados.add(payload);
  }

  /// Inicializa os canais de notificação no Android e registra o handler de clique.
  Future<void> inicializar() async {
    if (_inicializado) return;
    try {
      const configAndroid = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const configIOS = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const configuracoes = InitializationSettings(
        android: configAndroid,
        iOS: configIOS,
      );

      await _plugin.inicializar(
        settings: configuracoes,
        onDidReceiveNotificationResponse: _aoReceberToqueNotificacao,
      );

      await _plugin.criarCanalAndroid(
        const AndroidNotificationChannel(
          _idCanalProgresso,
          _nomeCanalProgresso,
          description: _descricaoCanalProgresso,
          importance: Importance.low,
          playSound: false,
          enableVibration: false,
          showBadge: false,
        ),
      );
      await _plugin.criarCanalAndroid(
        const AndroidNotificationChannel(
          _idCanalConclusao,
          _nomeCanalConclusao,
          description: _descricaoCanalConclusao,
          importance: Importance.defaultImportance,
        ),
      );
      _inicializado = true;
    } catch (_) {
      // Ambiente sem suporte nativo a notificações
    }
  }

  Future<void> _garantirPermissaoSolicitada() async {
    if (_permissaoSolicitada) return;
    _permissaoSolicitada = true;
    try {
      await inicializar();
      await _plugin.solicitarPermissaoAndroid();
      await _plugin.solicitarPermissaoIOS(
        alert: true,
        badge: true,
        sound: false,
      );
    } catch (_) {}
  }

  int _idNotificacaoParaSessao(String idSessao) =>
      (idSessao.hashCode & 0x7fffffff) % 100000 + 2000;

  Future<void> _pararServicoPrimeiroPlanoSeAtivo() async {
    if (!_servicoPrimeiroPlanoAtivo) return;
    _servicoPrimeiroPlanoAtivo = false;
    try {
      await _plugin.pararServicoPrimeiroPlanoAndroid();
    } catch (_) {}
  }

  /// Exibe ou atualiza a notificação *sticky* (`ongoing: true`) com barra de progresso.
  Future<void> exibirProgresso({
    required String idSessao,
    required String tituloLaudo,
    required String etapaDescricao,
    required double progresso,
  }) async {
    try {
      await _garantirPermissaoSolicitada();
      final id = _idNotificacaoParaSessao(idSessao);
      final percentual = (progresso * 100).round().clamp(0, 100);
      final corpo = '$etapaDescricao ($percentual%)';

      final detalhesAndroid = AndroidNotificationDetails(
        _idCanalProgresso,
        _nomeCanalProgresso,
        channelDescription: _descricaoCanalProgresso,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        showProgress: true,
        maxProgress: 100,
        progress: percentual,
        playSound: false,
        enableVibration: false,
        category: AndroidNotificationCategory.progress,
        actions: const <AndroidNotificationAction>[
          AndroidNotificationAction(
            idAcaoCancelarUpload,
            'Cancelar envio',
            showsUserInterface: true,
            cancelNotification: true,
          ),
        ],
      );

      var exibiuEmPrimeiroPlano = false;
      try {
        exibiuEmPrimeiroPlano = await _plugin
            .iniciarServicoPrimeiroPlanoAndroid(
              id: id,
              title: tituloLaudo,
              body: corpo,
              payload: idSessao,
              notificationDetails: detalhesAndroid,
              foregroundServiceTypes: {
                AndroidServiceForegroundType.foregroundServiceTypeDataSync,
              },
            );
        if (exibiuEmPrimeiroPlano) {
          _servicoPrimeiroPlanoAtivo = true;
        }
      } catch (_) {
        exibiuEmPrimeiroPlano = false;
      }

      if (!exibiuEmPrimeiroPlano) {
        const detalhesIOS = DarwinNotificationDetails(
          presentAlert: false,
          presentBadge: false,
          presentSound: false,
        );
        await _plugin.exibir(
          id: id,
          title: tituloLaudo,
          body: corpo,
          payload: idSessao,
          notificationDetails: NotificationDetails(
            android: detalhesAndroid,
            iOS: detalhesIOS,
          ),
        );
      }
    } catch (_) {}
  }

  /// Substitui a notificação *sticky* por uma notificação de conclusão clicável
  /// (`ongoing: false`, `autoCancel: true`) com `payload: idSessao`.
  Future<void> exibirConcluido({
    required String idSessao,
    required String tituloLaudo,
  }) async {
    try {
      await inicializar();
      await _pararServicoPrimeiroPlanoSeAtivo();
      final id = _idNotificacaoParaSessao(idSessao);

      const detalhesAndroid = AndroidNotificationDetails(
        _idCanalConclusao,
        _nomeCanalConclusao,
        channelDescription: _descricaoCanalConclusao,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        ongoing: false,
        autoCancel: true,
      );
      const detalhesIOS = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      );

      await _plugin.exibir(
        id: id,
        title: tituloLaudo,
        body:
            'Verificação concluída! Toque para abrir o laudo e compartilhar o link.',
        payload: idSessao,
        notificationDetails: const NotificationDetails(
          android: detalhesAndroid,
          iOS: detalhesIOS,
        ),
      );
    } catch (_) {}
  }

  /// Substitui a notificação *sticky* por um aviso de falha dispensável (`ongoing: false`).
  Future<void> exibirFalha({
    required String idSessao,
    required String tituloLaudo,
    required String motivo,
  }) async {
    try {
      await inicializar();
      await _pararServicoPrimeiroPlanoSeAtivo();
      final id = _idNotificacaoParaSessao(idSessao);

      const detalhesAndroid = AndroidNotificationDetails(
        _idCanalConclusao,
        _nomeCanalConclusao,
        channelDescription: _descricaoCanalConclusao,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        ongoing: false,
        autoCancel: true,
      );
      const detalhesIOS = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      );

      await _plugin.exibir(
        id: id,
        title: tituloLaudo,
        body: motivo,
        payload: idSessao,
        notificationDetails: const NotificationDetails(
          android: detalhesAndroid,
          iOS: detalhesIOS,
        ),
      );
    } catch (_) {}
  }

  /// Remove a notificação associada a [idSessao] e encerra o Foreground Service se ativo.
  Future<void> cancelar(String idSessao) async {
    try {
      await inicializar();
      await _pararServicoPrimeiroPlanoSeAtivo();
      await _plugin.cancelar(id: _idNotificacaoParaSessao(idSessao));
    } catch (_) {}
  }
}
