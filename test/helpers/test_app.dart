import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:finance_tracker/app.dart';
import 'package:finance_tracker/repositories/accounts_repository.dart';
import 'package:finance_tracker/repositories/auth_repository.dart';
import 'package:finance_tracker/repositories/goals_repository.dart';
import 'package:finance_tracker/repositories/notifications_repository.dart';
import 'package:finance_tracker/repositories/operations_repository.dart';
import 'package:finance_tracker/repositories/profile_repository.dart';
import 'package:finance_tracker/repositories/rates_repository.dart';
import 'package:finance_tracker/repositories/settings_repository.dart';
import 'package:finance_tracker/repositories/statement_repository.dart';
import 'package:finance_tracker/services/rates_api.dart';
import 'package:finance_tracker/services/statement_file_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_http.dart';
import 'fake_messaging.dart';

/// Приложение целиком, но вместо Firebase подделки в памяти.
Future<FinanceApp> buildTestApp({
  required FirebaseAuth auth,
  required FakeFirebaseFirestore firestore,
  Map<String, Object> prefs = const {},
  FakeHttp? http,
  FakeMessaging? messaging,
  StatementFileService files = const StatementFileService(),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  return FinanceApp(
    auth: AuthRepository(auth, firestore),
    accounts: AccountsRepository(firestore),
    operations: OperationsRepository(firestore),
    goals: GoalsRepository(firestore),
    profile: ProfileRepository(firestore),
    rates: RatesRepository(RatesApi((http ?? FakeHttp(ratesJson)).dio)),
    notifications: NotificationsRepository(
      messaging ?? FakeMessaging(),
      firestore,
    ),
    statements: StatementRepository(files),
    settings: SettingsRepository(await SharedPreferences.getInstance()),
  );
}
