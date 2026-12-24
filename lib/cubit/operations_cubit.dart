import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/account.dart';
import '../models/operation.dart';
import '../repositories/operations_repository.dart';
import '../repositories/settings_repository.dart';
import '../utils/app_error.dart';
import 'data_status.dart';

class OperationsState extends Equatable {
  const OperationsState({
    required this.month,
    this.status = DataStatus.loading,
    this.operations = const [],
    this.filter = allFilter,
    this.error,
  });

  static const allFilter = 'all';

  /// Первый день показанного месяца.
  final DateTime month;
  final DataStatus status;

  /// Все операции месяца, без учёта фильтра.
  final List<Operation> operations;

  /// [allFilter], тип операции или категория, например «income» или «cafe».
  final String filter;
  final AppErrorType? error;

  List<Operation> get visible => filter == allFilter
      ? operations
      : operations
            .where((o) => o.type.name == filter || o.category?.name == filter)
            .toList();

  int get spent => _sum(OperationType.expense);
  int get earned => _sum(OperationType.income);

  int _sum(OperationType type) => operations
      .where((o) => o.type == type)
      .fold(0, (sum, o) => sum + o.amount);

  @override
  List<Object?> get props => [month, status, operations, filter, error];
}

class OperationsCubit extends Cubit<OperationsState> {
  OperationsCubit(
    this._repository,
    this._settings,
    this._uid, {
    DateTime? month,
  }) : super(OperationsState(month: _firstDay(month ?? DateTime.now()))) {
    showMonth(state.month);
  }

  final OperationsRepository _repository;
  final SettingsRepository _settings;
  final String _uid;
  StreamSubscription<List<Operation>>? _subscription;

  static DateTime _firstDay(DateTime date) => DateTime(date.year, date.month);

  void showMonth(DateTime month) {
    _subscription?.cancel();
    final first = _firstDay(month);
    emit(OperationsState(month: first, filter: _savedFilter));
    _subscription = _repository
        .watchMonth(_uid, first)
        .listen(
          (operations) => emit(
            OperationsState(
              month: first,
              filter: state.filter,
              status: DataStatus.success,
              operations: operations,
            ),
          ),
          onError: (Object error) => emit(
            OperationsState(
              month: first,
              filter: state.filter,
              status: DataStatus.failure,
              error: AppError.from(error).type,
            ),
          ),
        );
  }

  void shiftMonth(int months) =>
      showMonth(DateTime(state.month.year, state.month.month + months));

  void retry() => showMonth(state.month);

  void setFilter(String filter) {
    _settings.saveOperationFilter(filter);
    emit(
      OperationsState(
        month: state.month,
        filter: filter,
        status: state.status,
        operations: state.operations,
        error: state.error,
      ),
    );
  }

  /// Возвращает только что удалённую операцию на место.
  Future<AppErrorType?> restore(
    Operation operation,
    List<Account> accounts,
  ) async {
    try {
      await _repository.add(_uid, operation, accounts);
      return null;
    } on AppError catch (error) {
      return error.type;
    }
  }

  String get _savedFilter =>
      _settings.operationFilter ?? OperationsState.allFilter;

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
