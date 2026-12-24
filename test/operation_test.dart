import 'package:finance_tracker/models/account.dart';
import 'package:finance_tracker/models/operation.dart';
import 'package:flutter_test/flutter_test.dart';

Account _account(String id, DateTime balanceAt) => Account(
  id: id,
  name: id,
  kind: AccountKind.card,
  balance: 0,
  balanceAt: balanceAt,
);

Operation _operation(
  DateTime date, {
  OperationType type = OperationType.expense,
  OperationSource source = OperationSource.manual,
}) => Operation(
  id: '1',
  type: type,
  amount: 500,
  accountId: 'card',
  toAccountId: type == OperationType.transfer ? 'cash' : null,
  date: date,
  source: source,
);

void main() {
  final accounts = [
    _account('card', DateTime(2026, 12, 10, 18)),
    _account('cash', DateTime(2026, 12, 20, 18)),
  ];

  test('ручной расход в день указания остатка уменьшает остаток', () {
    final operation = _operation(DateTime(2026, 12, 10, 9));
    expect(operation.balanceChanges(accounts), {'card': -500});
  });

  test('расход до дня указания остатка уже учтён', () {
    final operation = _operation(DateTime(2026, 12, 9, 23));
    expect(operation.balanceChanges(accounts), isEmpty);
  });

  test('строка выписки за день указания остатка уже учтена', () {
    Operation fromStatement(int day) =>
        _operation(DateTime(2026, 12, day), source: OperationSource.statement);
    expect(fromStatement(10).balanceChanges(accounts), isEmpty);
    expect(fromStatement(11).balanceChanges(accounts), {'card': -500});
  });

  test('перевод проверяет дату остатка у каждого счёта отдельно', () {
    Operation transfer(int day) =>
        _operation(DateTime(2026, 12, day), type: OperationType.transfer);
    expect(transfer(15).balanceChanges(accounts), {'card': -500});
    expect(transfer(21).balanceChanges(accounts), {'card': -500, 'cash': 500});
  });
}
