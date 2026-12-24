import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:finance_tracker/models/app_tab.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fake_messaging.dart';
import 'helpers/test_app.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    auth = MockFirebaseAuth(signedIn: true);
  });

  Future<void> start(WidgetTester tester, FakeMessaging messaging) async {
    await tester.pumpWidget(
      await buildTestApp(
        auth: auth,
        firestore: firestore,
        messaging: messaging,
      ),
    );
    await tester.pumpAndSettle();
  }

  int selected(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  test('неизвестная вкладка в уведомлении открывает «Обзор»', () {
    expect(AppTab.fromName('goals'), AppTab.goals);
    expect(AppTab.fromName('wrong'), AppTab.overview);
    expect(AppTab.fromName(null), AppTab.overview);
  });

  testWidgets('токен сохраняется, обновляется и удаляется при выходе', (
    tester,
  ) async {
    final uid = auth.currentUser!.uid;
    Future<Object?> tokens() async =>
        (await firestore.doc('users/$uid').get()).data()?['fcmTokens'];

    final messaging = FakeMessaging();
    await start(tester, messaging);
    expect(await tokens(), ['token-1']);

    messaging.tokenController.add('token-2');
    await tester.pumpAndSettle();
    expect(await tokens(), ['token-1', 'token-2']);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Выйти из аккаунта'));
    await tester.tap(find.text('Выйти из аккаунта'));
    await tester.pumpAndSettle();
    expect(await tokens(), ['token-1']);
    expect(find.text('Войти'), findsOneWidget);
  });

  testWidgets('уведомление открывает вкладку при запуске и по нажатию', (
    tester,
  ) async {
    final messaging = FakeMessaging(tabAtLaunch: AppTab.goals);
    await start(tester, messaging);
    expect(selected(tester), 3); // «Цели» стоят после кнопки «+».

    messaging.tapController.add(AppTab.operations);
    await tester.pumpAndSettle();
    expect(selected(tester), 1);
  });

  testWidgets('без разрешения профиль объясняет, что делать', (tester) async {
    await start(tester, FakeMessaging(isAllowed: false));
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Выключены'), findsOneWidget);
  });
}
