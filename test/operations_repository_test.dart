import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:finance_tracker/models/account.dart';
import 'package:finance_tracker/models/operation.dart';
import 'package:finance_tracker/repositories/accounts_repository.dart';
import 'package:finance_tracker/repositories/operations_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const uid = 'user';
  late AccountsRepository accountsRepository;
  late OperationsRepository repository;
  late List<Account> accounts;
  late String card;
  late String cash;

  Future<Map<String, int>> balances() async => {
    for (final account in await accountsRepository.watch(uid).first)
      account.name: account.balance,
  };

  Future<List<Operation>> december() =>
      repository.watchMonth(uid, DateTime(2026, 12)).first;

  Operation expense(int amount, {DateTime? date}) => Operation(
    id: '',
    type: OperationType.expense,
    amount: amount,
    accountId: card,
    category: OperationCategory.groceries,
    date: date ?? DateTime(2026, 12, 5),
  );

  setUp(() async {
    final firestore = FakeFirebaseFirestore();
    accountsRepository = AccountsRepository(firestore);
    repository = OperationsRepository(firestore);
    for (final name in ['card', 'cash']) {
      await accountsRepository.add(
        uid,
        Account(
          id: '',
          name: name,
          kind: AccountKind.card,
          balance: 10000,
          balanceAt: DateTime(2026, 12),
        ),
      );
    }
    accounts = await accountsRepository.watch(uid).first;
    card = accounts.firstWhere((a) => a.name == 'card').id;
    cash = accounts.firstWhere((a) => a.name == 'cash').id;
  });

  test('создание, правка и удаление держат остаток верным', () async {
    await repository.add(uid, expense(3000), accounts);
    expect(await balances(), {'card': 7000, 'cash': 10000});

    // Меняем сумму и счёт сразу.
    final saved = (await december()).single;
    final moved = Operation(
      id: saved.id,
      type: saved.type,
      amount: 4000,
      accountId: cash,
      category: saved.category,
      date: saved.date,
    );
    await repository.update(uid, saved, moved, accounts);
    expect(await balances(), {'card': 10000, 'cash': 6000});
    expect((await december()).single, moved);

    await repository.delete(uid, moved, accounts);
    expect(await balances(), {'card': 10000, 'cash': 10000});
    expect(await december(), isEmpty);
  });

  test('перевод меняет два счёта, общая сумма прежняя', () async {
    await repository.add(
      uid,
      Operation(
        id: '',
        type: OperationType.transfer,
        amount: 2500,
        accountId: card,
        toAccountId: cash,
        date: DateTime(2026, 12, 5),
      ),
      accounts,
    );
    expect(await balances(), {'card': 7500, 'cash': 12500});
  });

  test('в месяц попадают только его операции, новые сверху', () async {
    for (final date in [
      DateTime(2026, 11, 30, 23, 59),
      DateTime(2026, 12),
      DateTime(2026, 12, 31, 23, 59),
      DateTime(2027),
    ]) {
      await repository.add(uid, expense(100, date: date), accounts);
    }
    expect((await december()).map((o) => o.date), [
      DateTime(2026, 12, 31, 23, 59),
      DateTime(2026, 12),
    ]);
  });

  test('данные другого пользователя не видны', () async {
    await repository.add(uid, expense(100), accounts);
    final other = await repository
        .watchMonth('other', DateTime(2026, 12))
        .first;
    expect(other, isEmpty);
  });
}
