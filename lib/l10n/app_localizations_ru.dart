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
