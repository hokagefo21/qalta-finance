import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repositories/auth_repository.dart';
import '../utils/app_error.dart';

class AuthFormState extends Equatable {
  const AuthFormState({
    this.isRegistration = false,
    this.isSubmitting = false,
    this.error,
  });

  final bool isRegistration;
  final bool isSubmitting;
  final AppErrorType? error;

  @override
  List<Object?> get props => [isRegistration, isSubmitting, error];
}

/// Отправка формы входа или регистрации.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repository) : super(const AuthFormState());

  final AuthRepository _repository;

  void toggleMode() =>
      emit(AuthFormState(isRegistration: !state.isRegistration));

  Future<void> submit(String email, String password) async {
    if (state.isSubmitting) return;
    final isRegistration = state.isRegistration;
    emit(AuthFormState(isRegistration: isRegistration, isSubmitting: true));
    AppErrorType? error;
    try {
      await (isRegistration
          ? _repository.register(email, password)
          : _repository.signIn(email, password));
    } on AppError catch (e) {
      error = e.type;
    }
    // После успешного входа экран уже закрыт вместе с кубитом.
    if (isClosed) return;
    emit(AuthFormState(isRegistration: isRegistration, error: error));
  }
}
