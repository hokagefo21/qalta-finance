import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:finance_tracker/repositories/auth_repository.dart';
import 'package:finance_tracker/screens/splash_screen.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fake_http.dart';
import 'helpers/test_app.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

/// Зелёная составляющая цвета в левом верхнем углу экрана, от 0 до 255.
Future<int> _cornerGreen(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final bytes = await tester.runAsync(() async {
    final image = await layer.toImage(const Rect.fromLTWH(0, 0, 1, 1));
    return image.toByteData();
  });
  return bytes!.getUint8(1);
}

void main() {
  setUpAll(() async {
    // Настоящий шрифт: у тестового другая ширина букв.
    final font = File('assets/fonts/GolosText.ttf').readAsBytesSync();
    final loader = FontLoader('Golos Text')
      ..addFont(Future.value(ByteData.sublistView(font)));
    await loader.load();
  });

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
    await tester.tap(find.text('Добавить'));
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

    // Цель: создание и пополнение.
    await tester.tap(find.text('Цели'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Новая цель'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('На что копите'), 'Ноутбук');
    await tester.enterText(_field('Нужная сумма, ₸'), '300000');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пополнить'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Сумма, ₸'), '50000');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(
      find.text('50\u00A0000\u00A0₸ из 300\u00A0000\u00A0₸'),
      findsOneWidget,
    );

    // Профиль: имя и лимит, лимит виден в «Обзоре».
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Изменить профиль'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Имя'), 'Айгерим');
    await tester.enterText(_field('Лимит трат на месяц, ₸'), '10000');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Айгерим'), findsOneWidget);
    await tester.tap(find.text('Обзор'));
    await tester.pumpAndSettle();
    expect(find.text('До лимита 7\u00A0000\u00A0₸'), findsOneWidget);

    // Смена языка без перезапуска и выход.
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.textContaining('student@mail.kz'), findsOneWidget);
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Қазақша').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Аккаунттан шығу'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Кіру'), findsOneWidget);
  });

  testWidgets('сбой курсов не прячет счета, повтор загружает', (tester) async {
    final auth = MockFirebaseAuth();
    final firestore = FakeFirebaseFirestore();
    final http = FakeHttp('{}', status: 503);
    await tester.pumpWidget(
      await buildTestApp(auth: auth, firestore: firestore, http: http),
    );
    await AuthRepository(auth, firestore).register('a@b.kz', 'secret1');
    await tester.pumpAndSettle();
    expect(find.text('Kaspi Gold'), findsOneWidget);

    http
      ..body = ratesJson
      ..status = 200;
    await tester.scrollUntilVisible(find.text('Повторить'), 200);
    await tester.ensureVisible(find.text('Повторить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('500,00'), findsOneWidget);
  });

  testWidgets('анимация логотипа идёт один раз перед входом', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(
        auth: MockFirebaseAuth(),
        firestore: FakeFirebaseFirestore(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Войти'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Войти'), findsOneWidget);
  });

  testWidgets('вошедший пользователь после анимации видит «Обзор»', (
    tester,
  ) async {
    await tester.pumpWidget(
      await buildTestApp(
        auth: MockFirebaseAuth(signedIn: true),
        firestore: FakeFirebaseFirestore(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('после анимации в тёмной теме нет чёрного кадра', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(
        auth: MockFirebaseAuth(signedIn: true),
        firestore: FakeFirebaseFirestore(),
        prefs: {'themeMode': 'dark'},
      ),
    );
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pump();

    // Зелёная составляющая угла экрана на каждом шаге перехода.
    final greens = <int>[];
    for (var step = 0; step < 9; step++) {
      greens.add(await _cornerGreen(tester));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();
    final last = await _cornerGreen(tester);
    expect(greens.first, greaterThan(last));
    expect(greens, everyElement(greaterThanOrEqualTo(last)));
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

  testWidgets('подписи вкладок помещаются в одну строку на узком экране', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 760)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final locale in ['kk', 'ru', 'en']) {
      await tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(locale),
          child: await buildTestApp(
            auth: MockFirebaseAuth(signedIn: true),
            firestore: FakeFirebaseFirestore(),
            prefs: {'locale': locale},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final labels = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(RichText),
      );
      for (final element in labels.evaluate()) {
        final text = element.renderObject! as RenderParagraph;
        // Значки тоже рисуются текстом, но они не переносятся.
        final length = text.text.toPlainText().length;
        if (length < 2) continue;
        final lines = text.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: length),
        );
        expect(
          lines.map((box) => box.top).toSet(),
          hasLength(1),
          reason: '$locale: ${text.text.toPlainText()}',
        );
      }
    }
  });
}
