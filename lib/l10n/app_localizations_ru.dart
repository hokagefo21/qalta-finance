// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Создать аккаунт';

  @override
  String get toSignUp => 'Нет аккаунта? Создать';

  @override
  String get toSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get authHint => 'Учёт денег в тенге: карты, наличные, переводы';

  @override
  String get email => 'Email';

  @override
  String get password => 'Пароль';

  @override
  String get passwordRepeat => 'Повторите пароль';

  @override
  String get signOut => 'Выйти из аккаунта';

  @override
  String get tabOverview => 'Обзор';

  @override
  String get tabOperations => 'Операции';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get totalBalance => 'Всего на счетах';

  @override
  String get spent => 'Потрачено';

  @override
  String get earned => 'Получено';

  @override
  String get accounts => 'Счета';

  @override
  String get newAccount => 'Новый счёт';

  @override
  String get editAccount => 'Изменить счёт';

  @override
  String get accountName => 'Название счёта';

  @override
  String get accountKind => 'Вид счёта';

  @override
  String get accountBalance => 'Остаток, ₸';

  @override
  String get kindCard => 'Карта';

  @override
  String get kindCash => 'Наличные';

  @override
  String get kindDeposit => 'Депозит';

  @override
  String get noAccounts =>
      'Добавьте карту или наличные, чтобы записывать операции';

  @override
  String get filterAll => 'Все';

  @override
  String get filterExpense => 'Расходы';

  @override
  String get filterIncome => 'Доходы';

  @override
  String get filterTransfer => 'Переводы';

  @override
  String get typeExpense => 'Расход';

  @override
  String get typeIncome => 'Доход';

  @override
  String get typeTransfer => 'Перевод';

  @override
  String get newOperation => 'Новая операция';

  @override
  String get editOperation => 'Изменить операцию';

  @override
  String get noOperations => 'За этот месяц записей нет';

  @override
  String get noFiltered => 'С этим фильтром записей нет';

  @override
  String get add => 'Добавить';

  @override
  String get addOperation => 'Добавить операцию';

  @override
  String get operationDeleted => 'Операция удалена';

  @override
  String get undo => 'Вернуть';

  @override
  String get amount => 'Сумма, ₸';

  @override
  String get category => 'Категория';

  @override
  String get account => 'Счёт';

  @override
  String get fromAccount => 'Со счёта';

  @override
  String get toAccount => 'На счёт';

  @override
  String get date => 'Дата';

  @override
  String get note => 'Заметка';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get cancel => 'Отмена';

  @override
  String get retry => 'Повторить';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get language => 'Язык';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Как на телефоне';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get catGroceries => 'Продукты';

  @override
  String get catCafe => 'Кафе и доставка';

  @override
  String get catTransport => 'Транспорт';

  @override
  String get catUtilities => 'Коммунальные услуги';

  @override
  String get catMobile => 'Связь и интернет';

  @override
  String get catInstallments => 'Рассрочка и кредиты';

  @override
  String get catHealth => 'Здоровье';

  @override
  String get catGifts => 'Подарки';

  @override
  String get balanceUnchanged =>
      'Остаток счёта не изменится: он указан позже этой даты';

  @override
  String get catStudy => 'Учёба';

  @override
  String get catOther => 'Другое';

  @override
  String get catSalary => 'Зарплата';

  @override
  String get catScholarship => 'Стипендия';

  @override
  String get catOtherIncome => 'Другой доход';

  @override
  String get tabGoals => 'Цели';

  @override
  String get rates => 'Курсы к тенге';

  @override
  String get ratesEmpty => 'Сервис не прислал курсы';

  @override
  String ratesDate(String date) {
    return 'Обновлено $date';
  }

  @override
  String limitLeft(String amount) {
    return 'До лимита $amount';
  }

  @override
  String limitOver(String amount) {
    return 'Лимит превышен на $amount';
  }

  @override
  String get name => 'Имя';

  @override
  String get nameEmpty => 'Имя не указано';

  @override
  String get monthlyLimit => 'Лимит трат на месяц, ₸';

  @override
  String get limitHint => '0, если лимит не нужен';

  @override
  String get limitNone => 'Лимит на месяц не задан';

  @override
  String limitValue(String amount) {
    return 'Лимит на месяц: $amount';
  }

  @override
  String get editProfile => 'Изменить профиль';

  @override
  String get noGoals => 'Поставьте цель, например на ноутбук или поездку';

  @override
  String get newGoal => 'Новая цель';

  @override
  String get editGoal => 'Изменить цель';

  @override
  String get goalTitle => 'На что копите';

  @override
  String get goalTarget => 'Нужная сумма, ₸';

  @override
  String get goalSaved => 'Уже накоплено, ₸';

  @override
  String goalProgress(String saved, String target) {
    return '$saved из $target';
  }

  @override
  String get goalDone => 'Цель достигнута';

  @override
  String goalUntil(String date) {
    return 'До $date';
  }

  @override
  String get deadline => 'Срок';

  @override
  String get noDeadline => 'Без срока';

  @override
  String get clearDeadline => 'Убрать срок';

  @override
  String get topUp => 'Пополнить';

  @override
  String get topUpHint => 'Остатки счетов не изменятся';

  @override
  String get deleteGoalQuestion => 'Удалить цель? Вернуть её не получится';

  @override
  String get notifications => 'Уведомления';

  @override
  String get notificationsOn => 'Включены';

  @override
  String get notificationsOff =>
      'Выключены. Разрешите их в настройках телефона';

  @override
  String get copyToken => 'Скопировать код для тестового уведомления';

  @override
  String get tokenCopied => 'Код скопирован';

  @override
  String get importTitle => 'Выписка из банка';

  @override
  String get importHint =>
      'Скачайте в приложении Kaspi выписку по Kaspi Gold на русском языке в PDF и выберите её здесь. Файл читается на телефоне, никуда не отправляется и не сохраняется.';

  @override
  String get importAccount => 'Счёт выписки';

  @override
  String get importPick => 'Выбрать PDF';

  @override
  String get importOwnAccount => 'Куда ушли переводы на свой счёт';

  @override
  String get importOwnTransfer => 'Перевод на свой счёт';

  @override
  String get importCashOut => 'Снятие наличных';

  @override
  String get importDuplicate => 'Похоже на повтор';

  @override
  String importBalance(String amount) {
    return 'Указать остаток счёта из выписки: $amount';
  }

  @override
  String importSave(int count) {
    return 'Сохранить отмеченные: $count';
  }

  @override
  String importDone(int count) {
    return 'Готово. Сохранено операций: $count';
  }

  @override
  String get importClose => 'К операциям';

  @override
  String get errStatement =>
      'Не удалось прочитать файл. Нужна выписка Kaspi Gold в PDF на русском языке';

  @override
  String get errServer => 'Сервис временно не отвечает. Попробуйте позже';

  @override
  String get invalidEmail => 'Введите email в виде name@mail.kz';

  @override
  String get passwordShort => 'Нужно не меньше 6 символов';

  @override
  String get passwordMismatch => 'Пароли не совпадают';

  @override
  String get invalidAmount => 'Введите сумму больше нуля';

  @override
  String get invalidBalance => 'Введите остаток, можно 0';

  @override
  String get chooseAccount => 'Выберите счёт';

  @override
  String get sameAccount => 'Выберите другой счёт';

  @override
  String get requiredField => 'Заполните поле';

  @override
  String get errNetwork => 'Нет связи с сервером. Проверьте интернет';

  @override
  String get errCredentials => 'Неверный email или пароль';

  @override
  String get errEmailInUse => 'Этот email уже зарегистрирован';

  @override
  String get errWeakPassword => 'Пароль слишком простой';

  @override
  String get errTooMany => 'Слишком много попыток. Подождите немного';

  @override
  String get errDisabled => 'Этот аккаунт отключён';

  @override
  String get errPermission => 'Нет доступа к данным. Войдите заново';

  @override
  String get errSetup => 'Firebase не настроен. См. README';

  @override
  String get errUnknown => 'Что-то пошло не так. Попробуйте ещё раз';
}
