import 'dart:math' as math;

import '../models/bank_statement.dart';
import '../models/operation.dart';

/// Разбирает текст выписки Kaspi Gold на русском языке.
///
/// Строка операции выглядит так:
/// `05.12.26 - 2 450,00 ₸ Покупка Магазин «Пример»`.
/// Возвращает null, если это не похоже на выписку Kaspi Gold.
BankStatement? parseKaspiStatement(String text) {
  if (!text.contains('Kaspi Gold')) return null;
  final rows = [
    for (final line in text.split(RegExp(r'\r?\n')))
      if (_row.firstMatch(line.trim()) case final match?) _parseRow(match),
  ];
  if (rows.isEmpty) return null;
  return BankStatement(rows: rows, closing: _closing(text));
}

const _date = r'(\d\d)\.(\d\d)\.(\d\d)';
const _money = r'([+-]) ?(\d[\d\s]*),(\d\d) ?₸';

final _row = RegExp('^$_date $_money (.+)\$');
final _balance = RegExp('Доступно на $_date:? $_money');

StatementRow _parseRow(RegExpMatch match) {
  final isIncome = match[4] == '+';
  final rest = match[7]!.trim();
  final (label, kind) = _labels.firstWhere(
    (entry) => rest.startsWith(entry.$1),
    orElse: () => ('', StatementRowKind.expense),
  );
  return StatementRow(
    date: _parseDate(match),
    // Операция меньше полтенге округлилась бы до нуля.
    amount: math.max(1, _parseMoney(match).abs()),
    // Знак важнее подписи: возврат в выписке тоже подписан «Покупка».
    kind: isIncome ? StatementRowKind.income : kind,
    details: rest.substring(label.length).trim(),
  );
}

/// Более длинные подписи стоят раньше: «Перевод на свой счет» начинается
/// так же, как «Перевод».
const _labels = [
  // Слово «счет» в выписке переносится на следующую строку.
  ('Перевод на свой', StatementRowKind.ownTransfer),
  ('Перевод', StatementRowKind.expense),
  ('Снятие', StatementRowKind.cashOut),
  ('Покупка', StatementRowKind.expense),
  ('Пополнение', StatementRowKind.income),
  ('Разное', StatementRowKind.expense),
];

/// Остаток указан на начало и на конец периода, нужен самый поздний.
({DateTime date, int balance})? _closing(String text) {
  ({DateTime date, int balance})? latest;
  for (final match in _balance.allMatches(text)) {
    final date = _parseDate(match);
    if (latest == null || date.isAfter(latest.date)) {
      latest = (date: date, balance: _parseMoney(match));
    }
  }
  return latest;
}

DateTime _parseDate(RegExpMatch match) => DateTime(
  2000 + int.parse(match[3]!),
  int.parse(match[2]!),
  int.parse(match[1]!),
);

int _parseMoney(RegExpMatch match) {
  final tenge = int.parse(match[5]!.replaceAll(RegExp(r'\s'), ''));
  final rounded = int.parse(match[6]!) >= 50 ? tenge + 1 : tenge;
  return match[4] == '-' ? -rounded : rounded;
}

/// Угадывает категорию расхода по названию. Ошибку можно исправить в операции.
OperationCategory guessCategory(String details) {
  final text = details.toLowerCase();
  for (final MapEntry(key: category, value: words) in _keywords.entries) {
    if (words.any(text.contains)) return category;
  }
  return OperationCategory.other;
}

const _keywords = {
  OperationCategory.groceries: [
    'magnum',
    'small',
    'супермаркет',
    'продукт',
    'минимаркет',
    'market',
    'anvar',
    'galmart',
    'arbuz',
    'toimart',
  ],
  OperationCategory.cafe: [
    'glovo',
    'wolt',
    'кафе',
    'cafe',
    'coffee',
    'кофе',
    'burger',
    'kfc',
    'pizza',
    'doner',
    'донер',
    'столовая',
    'starbucks',
    'ресторан',
    'restaurant',
    'dodo',
  ],
  OperationCategory.transport: [
    'yandex.go',
    'yandex go',
    'indrive',
    'такси',
    'taxi',
    'onay',
    'avtobys',
    'азс',
    'транспорт',
    'метро',
    'qazaq oil',
    'helios',
    'sinooil',
  ],
  OperationCategory.mobile: [
    'beeline',
    'kcell',
    'activ',
    'tele2',
    'altel',
    'telecom',
    'телеком',
  ],
  OperationCategory.utilities: ['алсеко', 'коммунал', 'энерго', 'ерц'],
  OperationCategory.health: ['аптека', 'pharm', 'клиник', 'медиц', 'стомат'],
  OperationCategory.study: ['универс', 'university', 'книг', 'школ', 'курсы'],
  OperationCategory.installments: ['кредит', 'рассроч'],
};
