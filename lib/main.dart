import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/accounts_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/goals_repository.dart';
import 'repositories/notifications_repository.dart';
import 'repositories/operations_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/rates_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/statement_repository.dart';
import 'screens/setup_error_screen.dart';
import 'services/messaging_service.dart';
import 'services/rates_api.dart';
import 'services/statement_file_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsRepository(await SharedPreferences.getInstance());
  try {
    // На Android настройки берутся из android/app/google-services.json.
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint('Firebase не запустился: $error');
    runApp(const SetupErrorScreen());
    return;
  }
  final firestore = FirebaseFirestore.instance;
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  final messaging = MessagingService(
    FirebaseMessaging.instance,
    FlutterLocalNotificationsPlugin(),
  );
  try {
    await messaging.init();
  } catch (error) {
    // Без уведомлений приложение остаётся полезным, поэтому продолжаем.
    debugPrint('Уведомления не запустились: $error');
  }
  runApp(
    FinanceApp(
      auth: AuthRepository(FirebaseAuth.instance, firestore),
      accounts: AccountsRepository(firestore),
      operations: OperationsRepository(firestore),
      goals: GoalsRepository(firestore),
      profile: ProfileRepository(firestore),
      rates: RatesRepository(RatesApi(dio)),
      notifications: NotificationsRepository(messaging, firestore),
      settings: settings,
      statements: const StatementRepository(StatementFileService()),
    ),
  );
}
