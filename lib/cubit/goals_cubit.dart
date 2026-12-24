import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/goal.dart';
import '../repositories/goals_repository.dart';
import '../utils/app_error.dart';
import 'data_status.dart';

class GoalsState extends Equatable {
  const GoalsState({
    this.status = DataStatus.loading,
    this.goals = const [],
    this.error,
  });

  final DataStatus status;
  final List<Goal> goals;
  final AppErrorType? error;

  @override
  List<Object?> get props => [status, goals, error];
}

/// Методы изменения возвращают ошибку или null, если всё сохранилось.
class GoalsCubit extends Cubit<GoalsState> {
  GoalsCubit(this._repository, this._uid) : super(const GoalsState()) {
    load();
  }

  final GoalsRepository _repository;
  final String _uid;
  StreamSubscription<List<Goal>>? _subscription;

  void load() {
    _subscription?.cancel();
    emit(const GoalsState());
    _subscription = _repository
        .watch(_uid)
        .listen(
          (goals) => emit(GoalsState(status: DataStatus.success, goals: goals)),
          onError: (Object error) => emit(
            GoalsState(
              status: DataStatus.failure,
              error: AppError.from(error).type,
            ),
          ),
        );
  }

  Future<AppErrorType?> save(Goal goal) => errorOf(
    () => goal.id.isEmpty
        ? _repository.add(_uid, goal)
        : _repository.update(_uid, goal),
  );

  Future<AppErrorType?> topUp(Goal goal, int amount) =>
      errorOf(() => _repository.topUp(_uid, goal, amount));

  Future<AppErrorType?> delete(Goal goal) =>
      errorOf(() => _repository.delete(_uid, goal));

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
