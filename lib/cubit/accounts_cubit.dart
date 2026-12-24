import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/account.dart';
import '../repositories/accounts_repository.dart';
import '../utils/app_error.dart';
import 'data_status.dart';

class AccountsState extends Equatable {
  const AccountsState({
    this.status = DataStatus.loading,
    this.accounts = const [],
    this.error,
  });

  final DataStatus status;
  final List<Account> accounts;
  final AppErrorType? error;

  int get total => accounts.fold(0, (sum, account) => sum + account.balance);

  Account? byId(String? id) =>
      accounts.where((account) => account.id == id).firstOrNull;

  @override
  List<Object?> get props => [status, accounts, error];
}

class AccountsCubit extends Cubit<AccountsState> {
  AccountsCubit(this._repository, this._uid) : super(const AccountsState()) {
    load();
  }

  final AccountsRepository _repository;
  final String _uid;
  StreamSubscription<List<Account>>? _subscription;

  void load() {
    _subscription?.cancel();
    emit(const AccountsState());
    _subscription = _repository
        .watch(_uid)
        .listen(
          (accounts) => emit(
            AccountsState(status: DataStatus.success, accounts: accounts),
          ),
          onError: (Object error) => emit(
            AccountsState(
              status: DataStatus.failure,
              error: AppError.from(error).type,
            ),
          ),
        );
  }

  /// Создаёт счёт, если у него ещё нет id, иначе изменяет.
  /// Возвращает ошибку или null, если всё сохранилось.
  Future<AppErrorType?> save(Account account) async {
    try {
      await (account.id.isEmpty
          ? _repository.add(_uid, account)
          : _repository.update(_uid, account));
      return null;
    } on AppError catch (error) {
      return error.type;
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
