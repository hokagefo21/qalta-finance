// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get toSignUp => 'No account? Create one';

  @override
  String get toSignIn => 'Have an account? Sign in';

  @override
  String get authHint => 'Track your money in tenge: cards, cash, transfers';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get passwordRepeat => 'Repeat password';

  @override
  String get signOut => 'Sign out';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabOperations => 'Operations';

  @override
  String get tabProfile => 'Profile';

  @override
  String get totalBalance => 'Total balance';

  @override
  String get spent => 'Spent';

  @override
  String get earned => 'Received';

  @override
  String get accounts => 'Accounts';

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get accountName => 'Account name';

  @override
  String get accountKind => 'Account type';

  @override
  String get accountBalance => 'Balance, ₸';

  @override
  String get kindCard => 'Card';

  @override
  String get kindCash => 'Cash';

  @override
  String get kindDeposit => 'Deposit';

  @override
  String get noAccounts => 'Add a card or cash to start recording operations';

  @override
  String get filterAll => 'All';

  @override
  String get filterExpense => 'Expenses';

  @override
  String get filterIncome => 'Income';

  @override
  String get filterTransfer => 'Transfers';

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeIncome => 'Income';

  @override
  String get typeTransfer => 'Transfer';

  @override
  String get newOperation => 'New operation';

  @override
  String get editOperation => 'Edit operation';

  @override
  String get noOperations => 'Nothing recorded this month';

  @override
  String get noFiltered => 'Nothing matches this filter';

  @override
  String get addOperation => 'Add operation';

  @override
  String get operationDeleted => 'Operation deleted';

  @override
  String get undo => 'Undo';

  @override
  String get amount => 'Amount, ₸';

  @override
  String get category => 'Category';

  @override
  String get account => 'Account';

  @override
  String get fromAccount => 'From account';

  @override
  String get toAccount => 'To account';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Try again';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catCafe => 'Cafes and delivery';

  @override
  String get catTransport => 'Transport';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get catMobile => 'Phone and internet';

  @override
  String get catInstallments => 'Installments and loans';

  @override
  String get catHealth => 'Health';

  @override
  String get catGifts => 'Gifts';

  @override
  String get balanceUnchanged =>
      'The balance will not change: it was entered after this date';

  @override
  String get catStudy => 'Study';

  @override
  String get catOther => 'Other';

  @override
  String get catSalary => 'Salary';

  @override
  String get catScholarship => 'Scholarship';

  @override
  String get catOtherIncome => 'Other income';

  @override
  String get invalidEmail => 'Enter an email like name@mail.kz';

  @override
  String get passwordShort => 'Use at least 6 characters';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get invalidAmount => 'Enter an amount above zero';

  @override
  String get invalidBalance => 'Enter a balance, 0 is fine';

  @override
  String get chooseAccount => 'Choose an account';

  @override
  String get sameAccount => 'Choose a different account';

  @override
  String get requiredField => 'Fill in this field';

  @override
  String get errNetwork => 'Cannot reach the server. Check your connection';

  @override
  String get errCredentials => 'Wrong email or password';

  @override
  String get errEmailInUse => 'This email is already registered';

  @override
  String get errWeakPassword => 'This password is too weak';

  @override
  String get errTooMany => 'Too many attempts. Wait a little';

  @override
  String get errDisabled => 'This account is disabled';

  @override
  String get errPermission => 'No access to the data. Sign in again';

  @override
  String get errSetup => 'Firebase is not set up. See README';

  @override
  String get errUnknown => 'Something went wrong. Try again';
}
