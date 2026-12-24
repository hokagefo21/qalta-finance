// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get signIn => 'Кіру';

  @override
  String get signUp => 'Аккаунт ашу';

  @override
  String get toSignUp => 'Аккаунт жоқ па? Ашу';

  @override
  String get toSignIn => 'Аккаунт бар ма? Кіру';

  @override
  String get authHint =>
      'Теңгедегі ақша есебі: карталар, қолма-қол ақша, аударымдар';

  @override
  String get email => 'Email';

  @override
  String get password => 'Құпиясөз';

  @override
  String get passwordRepeat => 'Құпиясөзді қайталаңыз';

  @override
  String get signOut => 'Аккаунттан шығу';

  @override
  String get tabOverview => 'Шолу';

  @override
  String get tabOperations => 'Операциялар';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get totalBalance => 'Шоттардағы барлық ақша';

  @override
  String get spent => 'Жұмсалды';

  @override
  String get earned => 'Түсті';

  @override
  String get accounts => 'Шоттар';

  @override
  String get newAccount => 'Жаңа шот';

  @override
  String get editAccount => 'Шотты өзгерту';

  @override
  String get accountName => 'Шот атауы';

  @override
  String get accountKind => 'Шот түрі';

  @override
  String get accountBalance => 'Қалдық, ₸';

  @override
  String get kindCard => 'Карта';

  @override
  String get kindCash => 'Қолма-қол ақша';

  @override
  String get kindDeposit => 'Депозит';

  @override
  String get noAccounts =>
      'Операцияларды жазу үшін карта немесе қолма-қол ақша қосыңыз';

  @override
  String get filterAll => 'Барлығы';

  @override
  String get filterExpense => 'Шығыстар';

  @override
  String get filterIncome => 'Кірістер';

  @override
  String get filterTransfer => 'Аударымдар';

  @override
  String get typeExpense => 'Шығыс';

  @override
  String get typeIncome => 'Кіріс';

  @override
  String get typeTransfer => 'Аударым';

  @override
  String get newOperation => 'Жаңа операция';

  @override
  String get editOperation => 'Операцияны өзгерту';

  @override
  String get noOperations => 'Бұл айда жазба жоқ';

  @override
  String get noFiltered => 'Бұл сүзгі бойынша жазба жоқ';

  @override
  String get add => 'Қосу';

  @override
  String get addOperation => 'Операция қосу';

  @override
  String get operationDeleted => 'Операция жойылды';

  @override
  String get undo => 'Қайтару';

  @override
  String get amount => 'Сома, ₸';

  @override
  String get category => 'Санат';

  @override
  String get account => 'Шот';

  @override
  String get fromAccount => 'Қай шоттан';

  @override
  String get toAccount => 'Қай шотқа';

  @override
  String get date => 'Күні';

  @override
  String get note => 'Ескертпе';

  @override
  String get save => 'Сақтау';

  @override
  String get delete => 'Жою';

  @override
  String get cancel => 'Бас тарту';

  @override
  String get retry => 'Қайталау';

  @override
  String get previousMonth => 'Алдыңғы ай';

  @override
  String get nextMonth => 'Келесі ай';

  @override
  String get language => 'Тіл';

  @override
  String get theme => 'Көрініс';

  @override
  String get themeSystem => 'Телефондағыдай';

  @override
  String get themeLight => 'Жарық';

  @override
  String get themeDark => 'Қараңғы';

  @override
  String get catGroceries => 'Азық-түлік';

  @override
  String get catCafe => 'Кафе және жеткізу';

  @override
  String get catTransport => 'Көлік';

  @override
  String get catUtilities => 'Коммуналдық қызметтер';

  @override
  String get catMobile => 'Байланыс және интернет';

  @override
  String get catInstallments => 'Бөліп төлеу және несие';

  @override
  String get catHealth => 'Денсаулық';

  @override
  String get catGifts => 'Сыйлықтар';

  @override
  String get balanceUnchanged =>
      'Шот қалдығы өзгермейді: ол осы күннен кейін көрсетілген';

  @override
  String get catStudy => 'Оқу';

  @override
  String get catOther => 'Басқа';

  @override
  String get catSalary => 'Жалақы';

  @override
  String get catScholarship => 'Шәкіртақы';

  @override
  String get catOtherIncome => 'Басқа кіріс';

  @override
  String get tabGoals => 'Мақсаттар';

  @override
  String get rates => 'Теңгеге бағам';

  @override
  String get ratesEmpty => 'Сервис бағам жібермеді';

  @override
  String ratesDate(String date) {
    return 'Жаңартылды: $date';
  }

  @override
  String limitLeft(String amount) {
    return 'Лимитке дейін $amount';
  }

  @override
  String limitOver(String amount) {
    return 'Лимиттен $amount асып кетті';
  }

  @override
  String get name => 'Аты';

  @override
  String get nameEmpty => 'Аты көрсетілмеген';

  @override
  String get monthlyLimit => 'Айлық шығын лимиті, ₸';

  @override
  String get limitHint => 'Лимит қажет болмаса, 0';

  @override
  String get limitNone => 'Айлық лимит қойылмаған';

  @override
  String limitValue(String amount) {
    return 'Айлық лимит: $amount';
  }

  @override
  String get editProfile => 'Профильді өзгерту';

  @override
  String get noGoals => 'Мақсат қойыңыз, мысалы ноутбукке немесе сапарға';

  @override
  String get newGoal => 'Жаңа мақсат';

  @override
  String get editGoal => 'Мақсатты өзгерту';

  @override
  String get goalTitle => 'Не үшін жинайсыз';

  @override
  String get goalTarget => 'Қажетті сома, ₸';

  @override
  String get goalSaved => 'Жиналғаны, ₸';

  @override
  String goalProgress(String saved, String target) {
    return '$target ішінен $saved';
  }

  @override
  String get goalDone => 'Мақсатқа жеттіңіз';

  @override
  String goalUntil(String date) {
    return '$date дейін';
  }

  @override
  String get deadline => 'Мерзімі';

  @override
  String get noDeadline => 'Мерзімсіз';

  @override
  String get clearDeadline => 'Мерзімді алып тастау';

  @override
  String get topUp => 'Толықтыру';

  @override
  String get topUpHint => 'Шот қалдықтары өзгермейді';

  @override
  String get deleteGoalQuestion => 'Мақсатты жою керек пе? Қайтару мүмкін емес';

  @override
  String get notifications => 'Хабарландырулар';

  @override
  String get notificationsOn => 'Қосулы';

  @override
  String get notificationsOff =>
      'Өшірулі. Телефон баптауларында рұқсат беріңіз';

  @override
  String get copyToken => 'Сынақ хабарландыруының кодын көшіру';

  @override
  String get tokenCopied => 'Код көшірілді';

  @override
  String get importTitle => 'Банк үзіндісі';

  @override
  String get importHint =>
      'Kaspi қолданбасынан Kaspi Gold үзіндісін орыс тілінде PDF түрінде жүктеп, осы жерден таңдаңыз. Файл телефонда оқылады, ешқайда жіберілмейді және сақталмайды.';

  @override
  String get importAccount => 'Үзінді шоты';

  @override
  String get importPick => 'PDF таңдау';

  @override
  String get importOwnAccount => 'Өз шотыңызға аударымдар қайда түсті';

  @override
  String get importOwnTransfer => 'Өз шотыма аударым';

  @override
  String get importCashOut => 'Қолма-қол ақша алу';

  @override
  String get importDuplicate => 'Қайталанған сияқты';

  @override
  String importBalance(String amount) {
    return 'Шот қалдығын үзіндіден алу: $amount';
  }

  @override
  String importSave(int count) {
    return 'Белгіленгендерді сақтау: $count';
  }

  @override
  String importDone(int count) {
    return 'Дайын. Сақталған операциялар: $count';
  }

  @override
  String get importClose => 'Операцияларға';

  @override
  String get errStatement =>
      'Файлды оқу мүмкін болмады. Орыс тіліндегі Kaspi Gold PDF үзіндісі қажет';

  @override
  String get errServer => 'Сервис уақытша жауап бермейді. Кейінірек көріңіз';

  @override
  String get invalidEmail => 'Email-ді name@mail.kz түрінде енгізіңіз';

  @override
  String get passwordShort => 'Кемінде 6 таңба қажет';

  @override
  String get passwordMismatch => 'Құпиясөздер сәйкес емес';

  @override
  String get invalidAmount => 'Нөлден үлкен сома енгізіңіз';

  @override
  String get invalidBalance => 'Қалдықты енгізіңіз, 0 болады';

  @override
  String get chooseAccount => 'Шотты таңдаңыз';

  @override
  String get sameAccount => 'Басқа шотты таңдаңыз';

  @override
  String get requiredField => 'Өрісті толтырыңыз';

  @override
  String get errNetwork => 'Сервермен байланыс жоқ. Интернетті тексеріңіз';

  @override
  String get errCredentials => 'Email немесе құпиясөз қате';

  @override
  String get errEmailInUse => 'Бұл email тіркелген';

  @override
  String get errWeakPassword => 'Құпиясөз тым қарапайым';

  @override
  String get errTooMany => 'Әрекет тым көп. Сәл күте тұрыңыз';

  @override
  String get errDisabled => 'Бұл аккаунт өшірілген';

  @override
  String get errPermission => 'Деректерге рұқсат жоқ. Қайта кіріңіз';

  @override
  String get errSetup => 'Firebase бапталмаған. README қараңыз';

  @override
  String get errUnknown => 'Бірдеңе дұрыс болмады. Қайталап көріңіз';
}
