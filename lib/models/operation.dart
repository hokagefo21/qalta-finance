import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:equatable/equatable.dart';

import 'account.dart';

enum OperationType { expense, income, transfer }

/// Откуда взялась операция: введена вручную или из выписки банка.
enum OperationSource { manual, statement }

enum OperationCategory {
  groceries(OperationType.expense),
  cafe(OperationType.expense),
  transport(OperationType.expense),
  utilities(OperationType.expense),
  mobile(OperationType.expense),
  study(OperationType.expense),
  installments(OperationType.expense),
  health(OperationType.expense),
  gifts(OperationType.expense),
  other(OperationType.expense),
  scholarship(OperationType.income),
  salary(OperationType.income),
  otherIncome(OperationType.income);

  const OperationCategory(this.type);

  final OperationType type;

  static List<OperationCategory> of(OperationType type) =>
      values.where((c) => c.type == type).toList();
}

/// Основная сущность приложения: расход, доход или перевод между счетами.
class Operation extends Equatable {
  const Operation({
    required this.id,
    required this.type,
    required this.amount,
    required this.accountId,
    required this.date,
    this.toAccountId,
    this.category,
    this.note = '',
    this.source = OperationSource.manual,
  });

  factory Operation.fromMap(String id, Map<String, dynamic> map) => Operation(
    id: id,
    type: OperationType.values.byName(map['type'] as String),
    amount: (map['amount'] as num).toInt(),
    accountId: map['accountId'] as String,
    toAccountId: map['toAccountId'] as String?,
    category: OperationCategory.values.asNameMap()[map['category']],
    date: (map['date'] as Timestamp).toDate(),
    note: map['note'] as String? ?? '',
    source:
        OperationSource.values.asNameMap()[map['source']] ??
        OperationSource.manual,
  );

  /// Пустая строка, пока операция не сохранена.
  final String id;
  final OperationType type;

  /// Целые тенге, всегда больше нуля. Знак определяет [type].
  final int amount;
  final String accountId;

  /// Счёт-получатель, есть только у перевода.
  final String? toAccountId;

  /// У перевода категории нет.
  final OperationCategory? category;
  final DateTime date;
  final String note;
  final OperationSource source;

  /// Как операция меняет остатки: id счёта -> изменение в тенге.
  ///
  /// Пользователь указал остаток на момент balanceAt, и более ранние операции
  /// в нём уже учтены. Поэтому для каждого счёта сравниваем дни:
  /// ручная запись считается с того же дня, строка выписки со следующего.
  Map<String, int> balanceChanges(List<Account> accounts) {
    final all = switch (type) {
      OperationType.expense => {accountId: -amount},
      OperationType.income => {accountId: amount},
      OperationType.transfer => {accountId: -amount, toAccountId!: amount},
    };
    return {
      for (final account in accounts)
        if (all.containsKey(account.id) && _isAfterBalance(account))
          account.id: all[account.id]!,
    };
  }

  bool _isAfterBalance(Account account) {
    final day = DateTime(date.year, date.month, date.day);
    final set = account.balanceAt;
    final setDay = DateTime(set.year, set.month, set.day);
    return source == OperationSource.manual
        ? !day.isBefore(setDay)
        : day.isAfter(setDay);
  }

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'amount': amount,
    'accountId': accountId,
    'toAccountId': toAccountId,
    'category': category?.name,
    'date': Timestamp.fromDate(date),
    'note': note,
    'source': source.name,
  };

  @override
  List<Object?> get props => [
    id,
    type,
    amount,
    accountId,
    toAccountId,
    category,
    date,
    note,
    source,
  ];
}
