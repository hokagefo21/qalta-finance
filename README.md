# Қалта: трекер личных финансов

Экзаменационный проект по дисциплине «Разработка приложений для мобильных устройств на Flutter/Dart», тема 11. Название рабочее.

**Авторы:** Ким Данил, Нурмухаммедов Амир, _третий участник: впишите имя_

Приложение помогает вести учёт денег в тенге: карты, наличные и депозиты, расходы, доходы и переводы между своими счетами.

![Экраны первого этапа](docs/screens-stage1.png)

## Функции

Готово:

- регистрация и вход по email и паролю, сохранение сессии, выход;
- счета с остатком;
- операции: создание, просмотр, изменение, удаление с возвратом;
- итоги месяца, фильтр по типу и категории;
- казахский, русский и английский языки, светлая и тёмная тема, смена без перезапуска;
- язык, тема и фильтр сохраняются на телефоне.

Ещё предстоит: цели, лимит месяца и редактирование профиля, курсы валют (Retrofit и Dio), push-уведомления (FCM), загрузка выписки Kaspi Gold, своя иконка.

## Стек

Flutter 3.50, Dart 3.14, flutter_bloc (Cubit), Firebase Authentication, Cloud Firestore, shared_preferences, flutter_localizations и intl. Пакеты dio, retrofit и firebase_messaging подключены для следующих этапов.

## Запуск

1. Установите [Flutter](https://docs.flutter.dev/get-started/install) и Android Studio, проверьте командой `flutter doctor`.
2. Настройте Firebase (ниже).
3. Подключите телефон или запустите эмулятор и выполните:

```
flutter pub get
flutter run
```

### Настройка Firebase

1. В [консоли Firebase](https://console.firebase.google.com) добавьте Android-приложение с пакетом `kz.student.finance_tracker`.
2. Скачайте `google-services.json` и положите в `android/app/`. В репозиторий файл не попадает. Без него приложение покажет «Firebase не настроен».
3. В Authentication включите способ входа Email/Password.
4. Создайте базу Firestore (Standard, `(default)`, Production mode).
5. Вставьте содержимое [firestore.rules](firestore.rules) на вкладку Rules и нажмите Publish.

Для iOS нужен свой `GoogleService-Info.plist`; сборка для iOS не проверялась.

## Архитектура

```
lib/
  screens/       экраны: только показ и ввод
  widgets/       переиспользуемые части экранов
  cubit/         состояние и логика экранов
  repositories/  работа с Firebase и SharedPreferences
  models/        Operation, Account, AppUser
  utils/         тема, ошибки, проверки ввода, формат денег
  l10n/          переводы (app_ru.arb, app_kk.arb, app_en.arb)
```

Путь одного расхода: `OperationFormScreen` собирает `Operation` → `OperationFormCubit` блокирует кнопку и вызывает репозиторий → `OperationsRepository` одним пакетом пишет операцию и новый остаток → Firestore присылает обновлённый список → `OperationsCubit` выдаёт новое состояние → экран перерисовывается.

Решения, о которых могут спросить на защите:

- **Почему Cubit, а не BLoC.** Действия простые (сохранить, удалить, сменить месяц), отдельные классы событий добавили бы код без пользы.
- **Почему суммы `int`.** Дробные числа дают ошибки округления, а тиын в быту не используется.
- **Почему `WriteBatch`.** Операция и остаток записываются вместе или не записываются совсем.
- **Почему `FieldValue.increment`.** Сложение идёт на сервере, записи с двух телефонов не затирают друг друга.
- **Зачем `balanceAt`.** Это момент, когда пользователь указал остаток. Более ранние операции в нём уже учтены и второй раз его не меняют.
- **Ошибки.** Репозитории переводят коды Firebase в `AppError`, экран показывает понятный текст на выбранном языке.

### Данные в Firestore

```
users/{uid}                          email, displayName, monthlyLimit
users/{uid}/accounts/{accountId}     name, kind, balance, balanceAt
users/{uid}/operations/{operationId} type, amount, accountId, toAccountId,
                                     category, date, note, source
```

Читать и менять данные может только их владелец.

## Тесты

```
flutter test                               # модели, кубиты, репозитории, сценарий целиком
cd test/rules && npm install && npm test   # правила Firestore, нужны Node.js и Java 25
```

Тесты приложения работают с подделкой Firebase в памяти, правила проверяются на официальном эмуляторе.

## Известные ограничения

- Суммы только в целых тенге.
- Счёт нельзя удалить.
- Если в один день исправить остаток вручную, а потом изменить операцию этого же дня, остаток нужно сверить.
- Без интернета запись сохраняется на телефоне и отправляется позже; войти и зарегистрироваться без интернета нельзя.
- Казахский перевод должен проверить носитель языка.

## Источники и инструменты

- [Документация Flutter](https://docs.flutter.dev), [документация Firebase](https://firebase.google.com/docs), [документация bloc](https://bloclibrary.dev).
- Шрифт [Onest](https://fonts.google.com/specimen/Onest), лицензия SIL OFL ([текст](assets/fonts/OFL.txt)).
- Claude Code (Anthropic): код, тесты и этот README написаны с его помощью.
