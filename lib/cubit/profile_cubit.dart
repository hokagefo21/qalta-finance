import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/user_profile.dart';
import '../repositories/profile_repository.dart';
import '../utils/app_error.dart';
import 'data_status.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.status = DataStatus.loading,
    this.profile = const UserProfile(),
    this.error,
  });

  final DataStatus status;
  final UserProfile profile;
  final AppErrorType? error;

  @override
  List<Object?> get props => [status, profile, error];
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository, this._uid) : super(const ProfileState()) {
    load();
  }

  final ProfileRepository _repository;
  final String _uid;
  StreamSubscription<UserProfile>? _subscription;

  void load() {
    _subscription?.cancel();
    emit(const ProfileState());
    _subscription = _repository
        .watch(_uid)
        .listen(
          (profile) =>
              emit(ProfileState(status: DataStatus.success, profile: profile)),
          onError: (Object error) => emit(
            ProfileState(
              status: DataStatus.failure,
              error: AppError.from(error).type,
            ),
          ),
        );
  }

  /// Возвращает ошибку или null, если профиль сохранился.
  Future<AppErrorType?> save(UserProfile profile) =>
      errorOf(() => _repository.save(_uid, profile));

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
