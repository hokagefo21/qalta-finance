import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'repositories/accounts_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/operations_repository.dart';
import 'repositories/settings_repository.dart';
import 'screens/setup_error_screen.dart';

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
  runApp(
    FinanceApp(
      auth: AuthRepository(FirebaseAuth.instance, firestore),
      accounts: AccountsRepository(firestore),
      operations: OperationsRepository(firestore),
      settings: settings,
    ),
  );
}
