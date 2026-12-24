import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/account.dart';
import '../models/bank_statement.dart';
import '../models/operation.dart';
import '../repositories/accounts_repository.dart';
import '../repositories/operations_repository.dart';
import '../repositories/statement_repository.dart';
import '../utils/app_error.dart';
import '../utils/kaspi_statement_parser.dart';

enum ImportStage { start, reading, review, saving, done }

class ImportState extends Equatable {
  const ImportState({
    required this.accountId,
    this.stage = ImportStage.start,
    this.statement,
    this.duplicates = const {},
    this.selected = const {},
    this.ownAccountId,
    this.updateBalance = false,
    this.savedCount = 0,
    this.error,
  });

  final ImportStage stage;

  /// Счёт, к которому относится выписка.
  final String accountId;
  final BankStatement? statement;

  /// Номера строк, похожих на уже записанные операции.
  final Set<int> duplicates;

  /// Номера строк, отмеченных галочкой.
  final Set<int> selected;

  /// Куда ушли переводы на свой счёт. Пока не выбран, их нельзя отметить.
  final String? ownAccountId;

  /// Записать в счёт остаток из выписки.
  final bool updateBalance;
  final int savedCount;
  final AppErrorType? error;

  List<StatementRow> get rows => statement?.rows ?? const [];

  bool canSelect(int index) =>
      rows[index].kind != StatementRowKind.ownTransfer || ownAccountId != null;

  ImportState copyWith({
    ImportStage? stage,
    String? accountId,
    BankStatement? statement,
    Set<int>? duplicates,
    Set<int>? selected,
    String? ownAccountId,
    bool? updateBalance,
    int? savedCount,
    // Ошибка не переносится в следующее состояние сама.
    AppErrorType? error,
  }) => ImportState(
    stage: stage ?? this.stage,
    accountId: accountId ?? this.accountId,
    statement: statement ?? this.statement,
    duplicates: duplicates ?? this.duplicates,
    selected: selected ?? this.selected,
    ownAccountId: ownAccountId ?? this.ownAccountId,
    updateBalance: updateBalance ?? this.updateBalance,
    savedCount: savedCount ?? this.savedCount,
    error: error,
  );

  @override
  List<Object?> get props => [
    stage,
    accountId,
    statement,
    duplicates,
    selected,
    ownAccountId,
    updateBalance,
    savedCount,
    error,
  ];
}

/// Загрузка выписки: файл -> проверка пользователем -> сохранение.
class ImportCubit extends Cubit<ImportState> {
  ImportCubit(
    this._statements,
    this._operations,
    this._accountsRepository,
    this._uid,
    this._accounts,
  ) : super(ImportState(accountId: _accounts.first.id));

  final StatementRepository _statements;
  final OperationsRepository _operations;
  final AccountsRepository _accountsRepository;
  final String _uid;
  final List<Account> _accounts;

  Account get _account =>
      _accounts.firstWhere((account) => account.id == state.accountId);

  void setAccount(String accountId) =>
      emit(state.copyWith(accountId: accountId));

  Future<void> pick() async {
    emit(state.copyWith(stage: ImportStage.reading));
    try {
      final statement = await _statements.pick();
      if (isClosed) return;
      if (statement == null) {
        emit(state.copyWith(stage: ImportStage.start));
        return;
      }
      final duplicates = await _findDuplicates(statement.rows);
      if (isClosed) return;
      final reviewed = state.copyWith(
        stage: ImportStage.review,
        statement: statement,
        duplicates: duplicates,
      );
      emit(
        reviewed.copyWith(
          updateBalance: canUpdateBalance(statement),
          selected: {
            for (var i = 0; i < statement.rows.length; i++)
              if (!duplicates.contains(i) && reviewed.canSelect(i)) i,
          },
        ),
      );
    } on AppError catch (error) {
      if (isClosed) return;
      emit(state.copyWith(stage: ImportStage.start, error: error.type));
    }
  }

  /// Остаток из выписки годится, только если он не старее указанного в счёте.
  bool canUpdateBalance(BankStatement statement) {
    final closing = statement.closing;
    if (closing == null) return false;
    final set = _account.balanceAt;
    return !closing.date.isBefore(DateTime(set.year, set.month, set.day));
  }

  void toggle(int index) {
    if (!state.canSelect(index)) return;
    final selected = {...state.selected};
    if (!selected.remove(index)) selected.add(index);
    emit(state.copyWith(selected: selected));
  }

  /// После выбора счёта отмечает переводы, которые раньше отметить было нельзя.
  void setOwnAccount(String accountId) => emit(
    state.copyWith(
      ownAccountId: accountId,
      selected: {
        ...state.selected,
        for (final (index, row) in state.rows.indexed)
          if (row.kind == StatementRowKind.ownTransfer &&
              !state.duplicates.contains(index))
            index,
      },
    ),
  );

  void setUpdateBalance(bool value) =>
      emit(state.copyWith(updateBalance: value));

  Future<void> save() async {
    if (state.stage != ImportStage.review) return;
    emit(state.copyWith(stage: ImportStage.saving));
    try {
      final operations = [
        for (final index in state.selected.toList()..sort())
          _toOperation(index, state.rows[index]),
      ];
      final closing = state.statement!.closing;
      var accounts = _accounts;
      if (state.updateBalance && closing != null) {
        final account = _account;
        final updated = Account(
          id: account.id,
          name: account.name,
          kind: account.kind,
          balance: closing.balance,
          balanceAt: closing.date,
        );
        await _accountsRepository.update(_uid, updated);
        // Строки выписки уже учтены в новом остатке, второй раз не вычитаем.
        accounts = [
          for (final item in _accounts) item.id == updated.id ? updated : item,
        ];
      }
      await _operations.addAll(_uid, operations, accounts);
      if (isClosed) return;
      emit(
        state.copyWith(stage: ImportStage.done, savedCount: operations.length),
      );
    } on AppError catch (error) {
      if (isClosed) return;
      emit(state.copyWith(stage: ImportStage.review, error: error.type));
    }
  }

  Operation _toOperation(int index, StatementRow row) {
    final cash = _accounts
        .where((a) => a.kind == AccountKind.cash && a.id != state.accountId)
        .firstOrNull;
    final toAccountId = switch (row.kind) {
      StatementRowKind.ownTransfer => state.ownAccountId,
      StatementRowKind.cashOut => cash?.id,
      _ => null,
    };
    final type = toAccountId != null
        ? OperationType.transfer
        : row.kind == StatementRowKind.income
        ? OperationType.income
        : OperationType.expense;
    final details = row.details;
    return Operation(
      id: '',
      type: type,
      amount: row.amount,
      accountId: state.accountId,
      toAccountId: toAccountId,
      category: switch (type) {
        OperationType.expense => guessCategory(details),
        OperationType.income => OperationCategory.otherIncome,
        OperationType.transfer => null,
      },
      // Времени в выписке нет. Полдень минус номер строки сохраняет порядок.
      date: DateTime(
        row.date.year,
        row.date.month,
        row.date.day,
        12,
      ).subtract(Duration(seconds: index)),
      note: details.length > 80 ? details.substring(0, 80) : details,
      source: OperationSource.statement,
    );
  }

  /// Повтор: совпали счёт, день, сумма и направление. Одинаковые покупки
  /// бывают, поэтому помечаем столько строк, сколько операций уже записано.
  Future<Set<int>> _findDuplicates(List<StatementRow> rows) async {
    final days = rows.map((row) => row.date).toList()..sort();
    final saved = await _operations.between(
      _uid,
      days.first,
      days.last.add(const Duration(days: 1)),
    );
    final counts = <(int, int, int, int, bool), int>{};
    for (final operation in saved) {
      if (operation.accountId != state.accountId) continue;
      final key = _key(
        operation.date,
        operation.amount,
        operation.type == OperationType.income,
      );
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final duplicates = <int>{};
    for (final (index, row) in rows.indexed) {
      final key = _key(
        row.date,
        row.amount,
        row.kind == StatementRowKind.income,
      );
      final left = counts[key] ?? 0;
      if (left == 0) continue;
      counts[key] = left - 1;
      duplicates.add(index);
    }
    return duplicates;
  }

  (int, int, int, int, bool) _key(DateTime date, int amount, bool isIncome) =>
      (date.year, date.month, date.day, amount, isIncome);
}
