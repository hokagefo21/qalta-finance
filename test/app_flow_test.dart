import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('регистрация, операция, правка, удаление, выход', (tester) async {
    final firestore = FakeFirebaseFirestore();
    await tester.pumpWidget(
      await buildTestApp(auth: MockFirebaseAuth(), firestore: firestore),
    );
    await tester.pumpAndSettle();

    // Регистрация: сначала ошибка проверки, потом успех.
    await tester.tap(find.text('Нет аккаунта? Создать'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Email'), 'student@mail.kz');
    await tester.enterText(_field('Пароль'), 'secret1');
    await tester.enterText(_field('Повторите пароль'), 'secret2');
    await tester.tap(find.widgetWithText(FilledButton, 'Создать аккаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Пароли не совпадают'), findsOneWidget);
    await tester.enterText(_field('Повторите пароль'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Создать аккаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Kaspi Gold'), findsOneWidget);

    // Создание расхода.
    await tester.tap(find.text('Операции'));
    await tester.pumpAndSettle();
    expect(find.text('За этот месяц записей нет'), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите сумму больше нуля'), findsOneWidget);
    await tester.enterText(_field('Сумма, ₸'), '2500');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('−2\u00A0500\u00A0₸'), findsOneWidget);

    // Правка.
    await tester.tap(find.text('−2\u00A0500\u00A0₸'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Сумма, ₸'), '3000');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('−3\u00A0000\u00A0₸'), findsOneWidget);

    // Удаление и возврат.
    await tester.tap(find.text('−3\u00A0000\u00A0₸'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Удалить'));
    await tester.pumpAndSettle();
    expect(find.text('За этот месяц записей нет'), findsOneWidget);
    await tester.tap(find.text('Вернуть'));
    await tester.pumpAndSettle();
    expect(find.text('−3\u00A0000\u00A0₸'), findsOneWidget);

    // Смена языка без перезапуска и выход.
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.text('student@mail.kz'), findsOneWidget);
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Қазақша').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Аккаунттан шығу'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Кіру'), findsOneWidget);
  });

  testWidgets('язык и тема восстанавливаются при запуске', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(
        auth: MockFirebaseAuth(),
        firestore: FakeFirebaseFirestore(),
        prefs: {'locale': 'en', 'themeMode': 'dark'},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    final context = tester.element(find.byType(Form));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
