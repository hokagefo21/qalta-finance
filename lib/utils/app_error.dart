import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';

import '../l10n/app_localizations.dart';

/// Все ошибки, о которых приложение умеет рассказать пользователю.
enum AppErrorType {
  network,
  credentials,
  invalidEmail,
  emailInUse,
  weakPassword,
  tooManyRequests,
  userDisabled,
  permission,
  server,
  statement,
  setup,
  unknown,
}

/// Единая ошибка приложения. Репозитории превращают в неё исключения
/// Firebase, поэтому кубиты и экраны не знают о кодах Firebase.
class AppError implements Exception {
  const AppError(this.type);

  factory AppError.from(Object error) {
    if (error is AppError) return error;
    if (error is TimeoutException) return const AppError(AppErrorType.network);
    if (error is FirebaseException) return AppError(_fromCode(error.code));
    if (error is DioException) {
      // Ответ с кодом ошибки: сеть есть, но сервис не справился.
      final hasAnswer = error.type == DioExceptionType.badResponse;
      return AppError(hasAnswer ? AppErrorType.server : AppErrorType.network);
    }
    return const AppError(AppErrorType.unknown);
  }

  final AppErrorType type;

  @override
  String toString() => 'AppError(${type.name})';

  static AppErrorType _fromCode(String code) => switch (code) {
    'network-request-failed' || 'unavailable' => AppErrorType.network,
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => AppErrorType.credentials,
    'invalid-email' => AppErrorType.invalidEmail,
    'email-already-in-use' => AppErrorType.emailInUse,
    'weak-password' => AppErrorType.weakPassword,
    'too-many-requests' => AppErrorType.tooManyRequests,
    'user-disabled' => AppErrorType.userDisabled,
    'permission-denied' || 'unauthenticated' => AppErrorType.permission,
    'operation-not-allowed' || 'configuration-not-found' => AppErrorType.setup,
    _ => AppErrorType.unknown,
  };
}

extension AppErrorText on AppErrorType {
  String text(AppLocalizations l10n) => switch (this) {
    AppErrorType.network => l10n.errNetwork,
    AppErrorType.credentials => l10n.errCredentials,
    AppErrorType.invalidEmail => l10n.invalidEmail,
    AppErrorType.emailInUse => l10n.errEmailInUse,
    AppErrorType.weakPassword => l10n.errWeakPassword,
    AppErrorType.tooManyRequests => l10n.errTooMany,
    AppErrorType.userDisabled => l10n.errDisabled,
    AppErrorType.permission => l10n.errPermission,
    AppErrorType.server => l10n.errServer,
    AppErrorType.statement => l10n.errStatement,
    AppErrorType.setup => l10n.errSetup,
    AppErrorType.unknown => l10n.errUnknown,
  };
}

/// Выполняет действие и возвращает тип ошибки или null, если её не было.
Future<AppErrorType?> errorOf(Future<void> Function() action) async {
  try {
    await action();
    return null;
  } on AppError catch (error) {
    return error.type;
  }
}
