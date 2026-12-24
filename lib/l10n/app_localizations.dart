import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('kk'),
    Locale('en'),
  ];

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get signUp;

  /// No description provided for @toSignUp.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта? Создать'**
  String get toSignUp;

  /// No description provided for @toSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт? Войти'**
  String get toSignIn;

  /// No description provided for @authHint.
  ///
  /// In ru, this message translates to:
  /// **'Учёт денег в тенге: карты, наличные, переводы'**
  String get authHint;

  /// No description provided for @email.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get password;

  /// No description provided for @passwordRepeat.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get passwordRepeat;

  /// No description provided for @signOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта'**
  String get signOut;

  /// No description provided for @tabOverview.
  ///
  /// In ru, this message translates to:
  /// **'Обзор'**
  String get tabOverview;

  /// No description provided for @tabOperations.
  ///
  /// In ru, this message translates to:
  /// **'Операции'**
  String get tabOperations;

  /// No description provided for @tabProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get tabProfile;

  /// No description provided for @totalBalance.
  ///
  /// In ru, this message translates to:
  /// **'Всего на счетах'**
  String get totalBalance;

  /// No description provided for @spent.
  ///
  /// In ru, this message translates to:
  /// **'Потрачено'**
  String get spent;

  /// No description provided for @earned.
  ///
  /// In ru, this message translates to:
  /// **'Получено'**
  String get earned;

  /// No description provided for @accounts.
  ///
  /// In ru, this message translates to:
  /// **'Счета'**
  String get accounts;

  /// No description provided for @newAccount.
  ///
  /// In ru, this message translates to:
  /// **'Новый счёт'**
  String get newAccount;

  /// No description provided for @editAccount.
  ///
  /// In ru, this message translates to:
  /// **'Изменить счёт'**
  String get editAccount;

  /// No description provided for @accountName.
  ///
  /// In ru, this message translates to:
  /// **'Название счёта'**
  String get accountName;

  /// No description provided for @accountKind.
  ///
  /// In ru, this message translates to:
  /// **'Вид счёта'**
  String get accountKind;

  /// No description provided for @accountBalance.
  ///
  /// In ru, this message translates to:
  /// **'Остаток, ₸'**
  String get accountBalance;

  /// No description provided for @kindCard.
  ///
  /// In ru, this message translates to:
  /// **'Карта'**
  String get kindCard;

  /// No description provided for @kindCash.
  ///
  /// In ru, this message translates to:
  /// **'Наличные'**
  String get kindCash;

  /// No description provided for @kindDeposit.
  ///
  /// In ru, this message translates to:
  /// **'Депозит'**
  String get kindDeposit;

  /// No description provided for @noAccounts.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте карту или наличные, чтобы записывать операции'**
  String get noAccounts;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @filterExpense.
  ///
  /// In ru, this message translates to:
  /// **'Расходы'**
  String get filterExpense;

  /// No description provided for @filterIncome.
  ///
  /// In ru, this message translates to:
  /// **'Доходы'**
  String get filterIncome;

  /// No description provided for @filterTransfer.
  ///
  /// In ru, this message translates to:
  /// **'Переводы'**
  String get filterTransfer;

  /// No description provided for @typeExpense.
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get typeExpense;

  /// No description provided for @typeIncome.
  ///
  /// In ru, this message translates to:
  /// **'Доход'**
  String get typeIncome;

  /// No description provided for @typeTransfer.
  ///
  /// In ru, this message translates to:
  /// **'Перевод'**
  String get typeTransfer;

  /// No description provided for @newOperation.
  ///
  /// In ru, this message translates to:
  /// **'Новая операция'**
  String get newOperation;

  /// No description provided for @editOperation.
  ///
  /// In ru, this message translates to:
  /// **'Изменить операцию'**
  String get editOperation;

  /// No description provided for @noOperations.
  ///
  /// In ru, this message translates to:
  /// **'За этот месяц записей нет'**
  String get noOperations;

  /// No description provided for @noFiltered.
  ///
  /// In ru, this message translates to:
  /// **'С этим фильтром записей нет'**
  String get noFiltered;

  /// No description provided for @add.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get add;

  /// No description provided for @addOperation.
  ///
  /// In ru, this message translates to:
  /// **'Добавить операцию'**
  String get addOperation;

  /// No description provided for @operationDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Операция удалена'**
  String get operationDeleted;

  /// No description provided for @undo.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть'**
  String get undo;

  /// No description provided for @amount.
  ///
  /// In ru, this message translates to:
  /// **'Сумма, ₸'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get category;

  /// No description provided for @account.
  ///
  /// In ru, this message translates to:
  /// **'Счёт'**
  String get account;

  /// No description provided for @fromAccount.
  ///
  /// In ru, this message translates to:
  /// **'Со счёта'**
  String get fromAccount;

  /// No description provided for @toAccount.
  ///
  /// In ru, this message translates to:
  /// **'На счёт'**
  String get toAccount;

  /// No description provided for @date.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get date;

  /// No description provided for @note.
  ///
  /// In ru, this message translates to:
  /// **'Заметка'**
  String get note;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @previousMonth.
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий месяц'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In ru, this message translates to:
  /// **'Следующий месяц'**
  String get nextMonth;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как на телефоне'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @catGroceries.
  ///
  /// In ru, this message translates to:
  /// **'Продукты'**
  String get catGroceries;

  /// No description provided for @catCafe.
  ///
  /// In ru, this message translates to:
  /// **'Кафе и доставка'**
  String get catCafe;

  /// No description provided for @catTransport.
  ///
  /// In ru, this message translates to:
  /// **'Транспорт'**
  String get catTransport;

  /// No description provided for @catUtilities.
  ///
  /// In ru, this message translates to:
  /// **'Коммунальные услуги'**
  String get catUtilities;

  /// No description provided for @catMobile.
  ///
  /// In ru, this message translates to:
  /// **'Связь и интернет'**
  String get catMobile;

  /// No description provided for @catInstallments.
  ///
  /// In ru, this message translates to:
  /// **'Рассрочка и кредиты'**
  String get catInstallments;

  /// No description provided for @catHealth.
  ///
  /// In ru, this message translates to:
  /// **'Здоровье'**
  String get catHealth;

  /// No description provided for @catGifts.
  ///
  /// In ru, this message translates to:
  /// **'Подарки'**
  String get catGifts;

  /// No description provided for @balanceUnchanged.
  ///
  /// In ru, this message translates to:
  /// **'Остаток счёта не изменится: он указан позже этой даты'**
  String get balanceUnchanged;

  /// No description provided for @catStudy.
  ///
  /// In ru, this message translates to:
  /// **'Учёба'**
  String get catStudy;

  /// No description provided for @catOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In ru, this message translates to:
  /// **'Зарплата'**
  String get catSalary;

  /// No description provided for @catScholarship.
  ///
  /// In ru, this message translates to:
  /// **'Стипендия'**
  String get catScholarship;

  /// No description provided for @catOtherIncome.
  ///
  /// In ru, this message translates to:
  /// **'Другой доход'**
  String get catOtherIncome;

  /// No description provided for @tabGoals.
  ///
  /// In ru, this message translates to:
  /// **'Цели'**
  String get tabGoals;

  /// No description provided for @rates.
  ///
  /// In ru, this message translates to:
  /// **'Курсы к тенге'**
  String get rates;

  /// No description provided for @ratesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Сервис не прислал курсы'**
  String get ratesEmpty;

  /// No description provided for @ratesDate.
  ///
  /// In ru, this message translates to:
  /// **'Обновлено {date}'**
  String ratesDate(String date);

  /// No description provided for @limitLeft.
  ///
  /// In ru, this message translates to:
  /// **'До лимита {amount}'**
  String limitLeft(String amount);

  /// No description provided for @limitOver.
  ///
  /// In ru, this message translates to:
  /// **'Лимит превышен на {amount}'**
  String limitOver(String amount);

  /// No description provided for @name.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get name;

  /// No description provided for @nameEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Имя не указано'**
  String get nameEmpty;

  /// No description provided for @monthlyLimit.
  ///
  /// In ru, this message translates to:
  /// **'Лимит трат на месяц, ₸'**
  String get monthlyLimit;

  /// No description provided for @limitHint.
  ///
  /// In ru, this message translates to:
  /// **'0, если лимит не нужен'**
  String get limitHint;

  /// No description provided for @limitNone.
  ///
  /// In ru, this message translates to:
  /// **'Лимит на месяц не задан'**
  String get limitNone;

  /// No description provided for @limitValue.
  ///
  /// In ru, this message translates to:
  /// **'Лимит на месяц: {amount}'**
  String limitValue(String amount);

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Изменить профиль'**
  String get editProfile;

  /// No description provided for @noGoals.
  ///
  /// In ru, this message translates to:
  /// **'Поставьте цель, например на ноутбук или поездку'**
  String get noGoals;

  /// No description provided for @newGoal.
  ///
  /// In ru, this message translates to:
  /// **'Новая цель'**
  String get newGoal;

  /// No description provided for @editGoal.
  ///
  /// In ru, this message translates to:
  /// **'Изменить цель'**
  String get editGoal;

  /// No description provided for @goalTitle.
  ///
  /// In ru, this message translates to:
  /// **'На что копите'**
  String get goalTitle;

  /// No description provided for @goalTarget.
  ///
  /// In ru, this message translates to:
  /// **'Нужная сумма, ₸'**
  String get goalTarget;

  /// No description provided for @goalSaved.
  ///
  /// In ru, this message translates to:
  /// **'Уже накоплено, ₸'**
  String get goalSaved;

  /// No description provided for @goalProgress.
  ///
  /// In ru, this message translates to:
  /// **'{saved} из {target}'**
  String goalProgress(String saved, String target);

  /// No description provided for @goalDone.
  ///
  /// In ru, this message translates to:
  /// **'Цель достигнута'**
  String get goalDone;

  /// No description provided for @goalUntil.
  ///
  /// In ru, this message translates to:
  /// **'До {date}'**
  String goalUntil(String date);

  /// No description provided for @deadline.
  ///
  /// In ru, this message translates to:
  /// **'Срок'**
  String get deadline;

  /// No description provided for @noDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Без срока'**
  String get noDeadline;

  /// No description provided for @clearDeadline.
  ///
  /// In ru, this message translates to:
  /// **'Убрать срок'**
  String get clearDeadline;

  /// No description provided for @topUp.
  ///
  /// In ru, this message translates to:
  /// **'Пополнить'**
  String get topUp;

  /// No description provided for @topUpHint.
  ///
  /// In ru, this message translates to:
  /// **'Остатки счетов не изменятся'**
  String get topUpHint;

  /// No description provided for @deleteGoalQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Удалить цель? Вернуть её не получится'**
  String get deleteGoalQuestion;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @notificationsOn.
  ///
  /// In ru, this message translates to:
  /// **'Включены'**
  String get notificationsOn;

  /// No description provided for @notificationsOff.
  ///
  /// In ru, this message translates to:
  /// **'Выключены. Разрешите их в настройках телефона'**
  String get notificationsOff;

  /// No description provided for @copyToken.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать код для тестового уведомления'**
  String get copyToken;

  /// No description provided for @tokenCopied.
  ///
  /// In ru, this message translates to:
  /// **'Код скопирован'**
  String get tokenCopied;

  /// No description provided for @importTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выписка из банка'**
  String get importTitle;

  /// No description provided for @importHint.
  ///
  /// In ru, this message translates to:
  /// **'Скачайте в приложении Kaspi выписку по Kaspi Gold на русском языке в PDF и выберите её здесь. Файл читается на телефоне, никуда не отправляется и не сохраняется.'**
  String get importHint;

  /// No description provided for @importAccount.
  ///
  /// In ru, this message translates to:
  /// **'Счёт выписки'**
  String get importAccount;

  /// No description provided for @importPick.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать PDF'**
  String get importPick;

  /// No description provided for @importOwnAccount.
  ///
  /// In ru, this message translates to:
  /// **'Куда ушли переводы на свой счёт'**
  String get importOwnAccount;

  /// No description provided for @importOwnTransfer.
  ///
  /// In ru, this message translates to:
  /// **'Перевод на свой счёт'**
  String get importOwnTransfer;

  /// No description provided for @importCashOut.
  ///
  /// In ru, this message translates to:
  /// **'Снятие наличных'**
  String get importCashOut;

  /// No description provided for @importDuplicate.
  ///
  /// In ru, this message translates to:
  /// **'Похоже на повтор'**
  String get importDuplicate;

  /// No description provided for @importBalance.
  ///
  /// In ru, this message translates to:
  /// **'Указать остаток счёта из выписки: {amount}'**
  String importBalance(String amount);

  /// No description provided for @importSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить отмеченные: {count}'**
  String importSave(int count);

  /// No description provided for @importDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово. Сохранено операций: {count}'**
  String importDone(int count);

  /// No description provided for @importClose.
  ///
  /// In ru, this message translates to:
  /// **'К операциям'**
  String get importClose;

  /// No description provided for @errStatement.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось прочитать файл. Нужна выписка Kaspi Gold в PDF на русском языке'**
  String get errStatement;

  /// No description provided for @errServer.
  ///
  /// In ru, this message translates to:
  /// **'Сервис временно не отвечает. Попробуйте позже'**
  String get errServer;

  /// No description provided for @invalidEmail.
  ///
  /// In ru, this message translates to:
  /// **'Введите email в виде name@mail.kz'**
  String get invalidEmail;

  /// No description provided for @passwordShort.
  ///
  /// In ru, this message translates to:
  /// **'Нужно не меньше 6 символов'**
  String get passwordShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get passwordMismatch;

  /// No description provided for @invalidAmount.
  ///
  /// In ru, this message translates to:
  /// **'Введите сумму больше нуля'**
  String get invalidAmount;

  /// No description provided for @invalidBalance.
  ///
  /// In ru, this message translates to:
  /// **'Введите остаток, можно 0'**
  String get invalidBalance;

  /// No description provided for @chooseAccount.
  ///
  /// In ru, this message translates to:
  /// **'Выберите счёт'**
  String get chooseAccount;

  /// No description provided for @sameAccount.
  ///
  /// In ru, this message translates to:
  /// **'Выберите другой счёт'**
  String get sameAccount;

  /// No description provided for @requiredField.
  ///
  /// In ru, this message translates to:
  /// **'Заполните поле'**
  String get requiredField;

  /// No description provided for @errNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером. Проверьте интернет'**
  String get errNetwork;

  /// No description provided for @errCredentials.
  ///
  /// In ru, this message translates to:
  /// **'Неверный email или пароль'**
  String get errCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In ru, this message translates to:
  /// **'Этот email уже зарегистрирован'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль слишком простой'**
  String get errWeakPassword;

  /// No description provided for @errTooMany.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Подождите немного'**
  String get errTooMany;

  /// No description provided for @errDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Этот аккаунт отключён'**
  String get errDisabled;

  /// No description provided for @errPermission.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к данным. Войдите заново'**
  String get errPermission;

  /// No description provided for @errSetup.
  ///
  /// In ru, this message translates to:
  /// **'Firebase не настроен. См. README'**
  String get errSetup;

  /// No description provided for @errUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз'**
  String get errUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
