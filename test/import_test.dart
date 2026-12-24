import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:finance_tracker/cubit/import_cubit.dart';
import 'package:finance_tracker/models/account.dart';
import 'package:finance_tracker/models/operation.dart';
import 'package:finance_tracker/repositories/accounts_repository.dart';
import 'package:finance_tracker/repositories/operations_repository.dart';
import 'package:finance_tracker/repositories/statement_repository.dart';
import 'package:finance_tracker/services/statement_file_service.dart';
import 'package:finance_tracker/utils/app_error.dart';
import 'package:flutter_test/flutter_test.dart';

/// Вместо выбора файла сразу отдаёт текст.
class _FakeFiles implements StatementFileService {
  const _FakeFiles(this.text);

  final String? text;

  @override
  Future<String?> pickText() async => text;
}

const _text = '''
по Kaspi Gold за период с 01.12.26 по 10.12.26
Доступно на 10.12.26: + 48 350,40 ₸
10.12.26 - 700,00 ₸ Покупка Кафе Образец
10.12.26 - 700,00 ₸ Покупка Кафе Образец
08.12.26 - 15 000,00 ₸ Перевод на свой Kaspi Депозит
07.12.26 - 10 000,00 ₸ Снятие Банкомат Пример
''';

void main() {
  const uid = 'user';
  late AccountsRepository accountsRepository;
  late OperationsRepository operations;
  late List<Account> accounts;

  setUp(() async {
    final firestore = FakeFirebaseFirestore();
    accountsRepository = AccountsRepository(firestore);
    operations = OperationsRepository(firestore);
    for (final (name, kind) in [
      ('Kaspi Gold', AccountKind.card),
      ('Наличные', AccountKind.cash),
      ('Депозит', AccountKind.deposit),
    ]) {
      await accountsRepository.add(
        uid,
        Account(
          id: '',
          name: name,
          kind: kind,
          balance: 0,
          balanceAt: DateTime(2026, 12),
        ),
      );
    }
    accounts = await accountsRepository.watch(uid).first;
  });

  String id(String name) => accounts.firstWhere((a) => a.name == name).id;

  ImportCubit build([String? text = _text]) => ImportCubit(
    StatementRepository(_FakeFiles(text)),
    operations,
    accountsRepository,
    uid,
    accounts,
  )..setAccount(id('Kaspi Gold'));

  Future<List<Operation>> saved() =>
      operations.watchMonth(uid, DateTime(2026, 12)).first;

  Future<Map<String, int>> balances() async => {
    for (final account in await accountsRepository.watch(uid).first)
      account.name: account.balance,
  };

  test('сохраняет отмеченное, остаток берёт из выписки', () async {
    final cubit = build();
    await cubit.pick();
    // Перевод на свой счёт ждёт, пока пользователь укажет, куда он ушёл.
    expect(cubit.state.selected, {0, 1, 3});
    cubit.setOwnAccount(id('Депозит'));
    expect(cubit.state.selected, {0, 1, 2, 3});

    await cubit.save();
    expect(cubit.state.stage, ImportStage.done);
    expect(cubit.state.savedCount, 4);
    expect((await saved()).map((o) => o.type), [
      OperationType.expense,
      OperationType.expense,
      OperationType.transfer,
      OperationType.transfer,
    ]);
    expect(await balances(), {
      'Kaspi Gold': 48350,
      'Наличные': 10000,
      'Депозит': 15000,
    });
    await cubit.close();
  });

  test('повторная загрузка помечает записанное как повторы', () async {
    final first = build();
    await first.pick();
    first.toggle(1); // Одну из двух одинаковых покупок не сохраняем.
    await first.save();
    await first.close();

    final second = build();
    await second.pick();
    // Повтор только один: вторая такая же покупка ещё не записана.
    expect(second.state.duplicates, {0, 3});
    expect(second.state.selected, {1});
    await second.close();
  });

  test('без обновления остатка операции меняют его сами', () async {
    final cubit = build();
    await cubit.pick();
    cubit.setUpdateBalance(false);
    await cubit.save();
    expect((await balances())['Kaspi Gold'], -11400);
    await cubit.close();
  });

  test('чужой файл даёт ошибку, отмена выбора не даёт', () async {
    final wrong = build('Договор аренды');
    await wrong.pick();
    expect(wrong.state.error, AppErrorType.statement);
    expect(wrong.state.stage, ImportStage.start);
    await wrong.close();

    final cancelled = build(null);
    await cancelled.pick();
    expect(cancelled.state.error, isNull);
    expect(cancelled.state.stage, ImportStage.start);
    await cancelled.close();
  });
}
