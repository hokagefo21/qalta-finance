import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:finance_tracker/app.dart';
import 'package:finance_tracker/repositories/accounts_repository.dart';
import 'package:finance_tracker/repositories/auth_repository.dart';
import 'package:finance_tracker/repositories/operations_repository.dart';
import 'package:finance_tracker/repositories/settings_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Приложение целиком, но вместо Firebase подделки в памяти.
Future<FinanceApp> buildTestApp({
  required FirebaseAuth auth,
  required FakeFirebaseFirestore firestore,
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  return FinanceApp(
    auth: AuthRepository(auth, firestore),
    accounts: AccountsRepository(firestore),
    operations: OperationsRepository(firestore),
    settings: SettingsRepository(await SharedPreferences.getInstance()),
  );
}
