import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/app_tab.dart';
import '../repositories/notifications_repository.dart';
import '../utils/app_error.dart';

/// Просьба открыть вкладку. Без Equatable: два нажатия подряд на уведомления
/// об одной вкладке должны считаться разными событиями.
class TabRequest {
  const TabRequest(this.tab);

  final AppTab tab;
}

class NotificationsState extends Equatable {
  const NotificationsState({
    this.isAllowed = false,
    this.token,
    this.tabRequest,
  });

  final bool isAllowed;

  /// Адрес этого телефона в Firebase Cloud Messaging.
  final String? token;
  final TabRequest? tabRequest;

  NotificationsState copyWith({
    bool? isAllowed,
    String? token,
    TabRequest? tabRequest,
  }) => NotificationsState(
    isAllowed: isAllowed ?? this.isAllowed,
    token: token ?? this.token,
    tabRequest: tabRequest ?? this.tabRequest,
  );

  @override
  List<Object?> get props => [isAllowed, token, tabRequest];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository, this._uid)
    : super(const NotificationsState()) {
    _tapsSubscription = _repository.taps.listen(_openTab);
    _tokenSubscription = _repository.tokenChanges.listen(_saveToken);
    _start();
  }

  final NotificationsRepository _repository;
  final String _uid;
  late final StreamSubscription<AppTab> _tapsSubscription;
  late final StreamSubscription<String> _tokenSubscription;

  /// Сбой уведомлений не должен мешать остальному приложению,
  /// поэтому ошибка только оставляет их выключенными.
  Future<void> _start() async {
    try {
      final tab = await _repository.launchTab();
      if (tab != null) _openTab(tab);
      final isAllowed = await _repository.requestPermission();
      if (isClosed) return;
      emit(state.copyWith(isAllowed: isAllowed));
      final token = await _repository.token();
      if (token != null) await _saveToken(token);
    } on AppError {
      return;
    }
  }

  void _openTab(AppTab tab) {
    if (!isClosed) emit(state.copyWith(tabRequest: TabRequest(tab)));
  }

  Future<void> _saveToken(String token) async {
    if (isClosed) return;
    emit(state.copyWith(token: token));
    await errorOf(() => _repository.saveToken(_uid, token));
  }

  /// Перед выходом: чужие уведомления не должны приходить на этот телефон.
  Future<void> forgetDevice() async {
    final token = state.token;
    if (token == null) return;
    await errorOf(() => _repository.removeToken(_uid, token));
  }

  @override
  Future<void> close() {
    _tapsSubscription.cancel();
    _tokenSubscription.cancel();
    return super.close();
  }
}
