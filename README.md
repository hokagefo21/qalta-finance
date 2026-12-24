# Қалта: трекер личных финансов

Экзаменационный проект по дисциплине «Разработка приложений для мобильных устройств на Flutter/Dart», тема 11. Название рабочее.

**Авторы:** Ким Данил, Нурмухаммедов Амир, Кайназар Абдурауф

Приложение помогает вести учёт денег в тенге: карты, наличные и депозиты, расходы, доходы и переводы между своими счетами.

![Экраны приложения](docs/screens.png)

## Функции

Готово:

- регистрация и вход по email и паролю, сохранение сессии, выход;
- счета с остатком;
- операции: создание, просмотр, изменение, удаление с возвратом;
- итоги месяца, фильтр по типу и категории;
- цели накопления: создание, пополнение, изменение, удаление;
- профиль: имя и лимит трат на месяц, остаток лимита на «Обзоре»;
- справочные курсы доллара, евро и рубля к тенге;
- казахский, русский и английский языки, светлая и тёмная тема, смена без перезапуска;
- язык, тема и фильтр сохраняются на телефоне.

Ещё предстоит: push-уведомления (FCM) и загрузка выписки Kaspi Gold.

## Стек

Flutter 3.50, Dart 3.14, flutter_bloc (Cubit), Firebase Authentication, Cloud Firestore, Retrofit и Dio, shared_preferences, flutter_localizations и intl. Пакет firebase_messaging подключён для следующего этапа.

## Запуск на Windows с нуля

1. Установите [Android Studio](https://developer.android.com/studio) и [Flutter](https://docs.flutter.dev/get-started/install/windows/mobile). Нужен Flutter 3.50.4 или новее. Если он уже стоит, выполните `flutter upgrade`.
2. В Android Studio откройте Settings → Plugins и установите плагин Flutter.
3. В терминале выполните `flutter doctor`. Если он просит принять лицензии, выполните `flutter doctor --android-licenses`.
4. Скачайте проект: File → New → Project from Version Control, адрес `https://github.com/hokagefo21/qalta-finance`. Выберите папку без кириллицы и пробелов в пути, например `C:\dev\qalta-finance`: иначе сборка Android может не пройти.
5. Положите файл `google-services.json` в папку `android\app`. Имя должно быть точно таким, без « (1)».
6. В Device Manager создайте эмулятор, например Pixel, с образом **Google Play**: без сервисов Google не придут push-уведомления. Запустите его.
7. Откройте терминал в папке проекта и выполните:

```
flutter pub get
flutter run
```

Первая сборка занимает несколько минут. Дальше можно запускать зелёной кнопкой Run, выбрав эмулятор в списке устройств.

Сгенерированный код (`*.g.dart` и переводы) уже лежит в репозитории, отдельно создавать его не нужно.

После изменения `RatesApi` или `RatesDto` пересоздайте файлы `*.g.dart`: `dart run build_runner build`.

### Курсы валют

Запрос `GET https://open.er-api.com/v6/latest/USD`, ключ не нужен. [Условия](https://www.exchangerate-api.com/docs/free) требуют ссылку на источник, она есть в карточке курсов. Данные обновляются раз в сутки.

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
  repositories/  работа с Firebase, курсами и SharedPreferences
  services/      описание запроса курсов (Retrofit)
  models/        Operation, Account, Goal, UserProfile, RatesDto и другие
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
- **Зачем `RatesDto` и `ExchangeRates`.** Первый повторяет ответ сервиса, второй содержит то, что нужно экрану. Если сервис сменится, экран не изменится.
- **Ошибки.** Репозитории переводят ошибки Firebase и Dio в `AppError`, экран показывает понятный текст на выбранном языке.

### Данные в Firestore

```
users/{uid}                          email, displayName, monthlyLimit
users/{uid}/accounts/{accountId}     name, kind, balance, balanceAt
users/{uid}/operations/{operationId} type, amount, accountId, toAccountId,
                                     category, date, note, source
users/{uid}/goals/{goalId}           title, targetAmount, savedAmount, deadline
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
- Пополнение цели не меняет остатки счетов.
- Если в один день исправить остаток вручную, а потом изменить операцию этого же дня, остаток нужно сверить.
- Без интернета запись сохраняется на телефоне и отправляется позже; войти и зарегистрироваться без интернета нельзя.
- Казахский перевод должен проверить носитель языка.

## Источники и инструменты

- [Документация Flutter](https://docs.flutter.dev), [документация Firebase](https://firebase.google.com/docs), [документация bloc](https://bloclibrary.dev).
- Шрифты [Montserrat](https://fonts.google.com/specimen/Montserrat) и [Golos Text](https://fonts.google.com/specimen/Golos+Text), лицензия SIL OFL, тексты лежат в `assets/fonts`.
- Claude Code (Anthropic): код, тесты и этот README написаны с его помощью.
