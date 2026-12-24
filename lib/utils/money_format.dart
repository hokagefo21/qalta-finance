import 'package:intl/intl.dart';

/// 12400 -> «12 400 ₸». Суммы в приложении всегда целые тенге.
String formatMoney(int amount, String locale) =>
    '${NumberFormat.decimalPattern(locale).format(amount)}\u00A0₸';
