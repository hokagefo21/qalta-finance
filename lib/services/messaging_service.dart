import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/app_tab.dart';

/// Push-уведомления Firebase Cloud Messaging.
///
/// Приложение в фоне или закрыто: уведомление показывает сама система.
/// Приложение открыто: система его не показывает, поэтому это делаем мы
/// через flutter_local_notifications.
class MessagingService {
  MessagingService(this._messaging, this._local);

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final _taps = StreamController<AppTab>.broadcast();

  /// Id канала повторяется в AndroidManifest.xml.
  static const _channel = AndroidNotificationChannel(
    'main',
    'Qalta',
    importance: Importance.high,
  );

  /// Вкладки, которые просят открыть нажатые уведомления.
  Stream<AppTab> get taps => _taps.stream;

  // Токен помечен устаревшим в пользу Firebase Installation ID, но задание
  // требует именно токен, и он по-прежнему работает.
  // ignore: deprecated_member_use
  Stream<String> get tokenChanges => _messaging.onTokenRefresh;

  Future<void> init() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Разрешение спрашивает requestPermission, второй раз не нужно.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _taps.add(AppTab.fromName(response.payload)),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    FirebaseMessaging.onMessage.listen(_showInForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _taps.add(AppTab.fromName(message.data['tab'])),
    );
  }

  /// Вкладка из уведомления, которым запустили закрытое приложение.
  Future<AppTab?> launchTab() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) return AppTab.fromName(message.data['tab']);
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch == null || !launch.didNotificationLaunchApp) return null;
    return AppTab.fromName(launch.notificationResponse?.payload);
  }

  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  // ignore: deprecated_member_use
  Future<String?> token() => _messaging.getToken();

  Future<void> _showInForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    await _local.show(
      id: message.messageId.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      payload: message.data['tab'] as String?,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }
}
