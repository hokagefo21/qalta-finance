import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import '../utils/app_error.dart';

sealed class AuthState {
  const AuthState();
}

/// Приложение запустилось и ещё не знает, есть ли сохранённая сессия.
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class SignedOut extends AuthState {
  const SignedOut();
}

class SignedIn extends AuthState {
  const SignedIn(this.user);

  final AppUser user;
}

/// Решает, что показать: вход или главный экран.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthUnknown()) {
    _subscription = _repository.userChanges.listen(
      (user) => emit(user == null ? const SignedOut() : SignedIn(user)),
      onError: (Object _) => emit(const SignedOut()),
    );
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  /// Возвращает ошибку, если выйти не получилось.
  Future<AppErrorType?> signOut() async {
    try {
      await _repository.signOut();
      return null;
    } on AppError catch (error) {
      return error.type;
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
