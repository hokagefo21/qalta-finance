import 'dart:async';

import 'package:finance_tracker/models/app_tab.dart';
import 'package:finance_tracker/services/messaging_service.dart';

/// Уведомления без Firebase: нажатие и новый токен задаёт сам тест.
class FakeMessaging implements MessagingService {
  FakeMessaging({this.tabAtLaunch, this.isAllowed = true});

  final AppTab? tabAtLaunch;
  final bool isAllowed;
  final tapController = StreamController<AppTab>.broadcast();
  final tokenController = StreamController<String>.broadcast();

  @override
  Stream<AppTab> get taps => tapController.stream;

  @override
  Stream<String> get tokenChanges => tokenController.stream;

  @override
  Future<void> init() async {}

  @override
  Future<AppTab?> launchTab() async => tabAtLaunch;

  @override
  Future<bool> requestPermission() async => isAllowed;

  @override
  Future<String?> token() async => 'token-1';
}
