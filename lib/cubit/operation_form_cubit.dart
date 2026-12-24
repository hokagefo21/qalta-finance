import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/account.dart';
import '../models/operation.dart';
import '../repositories/operations_repository.dart';
import '../utils/app_error.dart';

enum FormStatus { editing, saving, saved, deleted }

class OperationFormState extends Equatable {
  const OperationFormState(this.status, [this.error]);

  final FormStatus status;
  final AppErrorType? error;

  @override
  List<Object?> get props => [status, error];
}

/// Сохранение и удаление одной операции.
class OperationFormCubit extends Cubit<OperationFormState> {
  OperationFormCubit(
    this._repository,
    this._uid,
    this._accounts, {
    this.initial,
  }) : super(const OperationFormState(FormStatus.editing));

  final OperationsRepository _repository;
  final String _uid;
  final List<Account> _accounts;

  /// Операция до правки; null, если создаётся новая.
  final Operation? initial;

  Future<void> save(Operation operation) => _run(
    FormStatus.saved,
    () => initial == null
        ? _repository.add(_uid, operation, _accounts)
        : _repository.update(_uid, initial!, operation, _accounts),
  );

  Future<void> delete() => _run(
    FormStatus.deleted,
    () => _repository.delete(_uid, initial!, _accounts),
  );

  Future<void> _run(FormStatus done, Future<void> Function() action) async {
    // Второе нажатие, пока идёт сохранение, не создаёт дубль.
    if (state.status != FormStatus.editing) return;
    emit(const OperationFormState(FormStatus.saving));
    try {
      await action();
      if (!isClosed) emit(OperationFormState(done));
    } on AppError catch (error) {
      if (!isClosed) emit(OperationFormState(FormStatus.editing, error.type));
    }
  }
}
