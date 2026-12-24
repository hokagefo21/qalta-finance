import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_tab.dart';
import '../services/messaging_service.dart';
import '../utils/app_error.dart';
import 'firestore_helpers.dart';

/// Разрешение, токен устройства и нажатия на уведомления.
class NotificationsRepository {
  NotificationsRepository(this._service, this._firestore);

  final MessagingService _service;
  final FirebaseFirestore _firestore;

  Stream<AppTab> get taps => _service.taps;
  Stream<String> get tokenChanges => _service.tokenChanges;

  Future<AppTab?> launchTab() => _guard(_service.launchTab);
  Future<bool> requestPermission() => _guard(_service.requestPermission);
  Future<String?> token() => _guard(_service.token);

  /// У одного пользователя может быть несколько телефонов, поэтому токены
  /// лежат списком. arrayUnion не добавляет повторы.
  Future<void> saveToken(String uid, String token) =>
      _changeTokens(uid, FieldValue.arrayUnion([token]));

  Future<void> removeToken(String uid, String token) =>
      _changeTokens(uid, FieldValue.arrayRemove([token]));

  Future<void> _changeTokens(String uid, FieldValue change) => commitWrite(
    userDoc(
      _firestore,
      uid,
    ).set({'fcmTokens': change}, SetOptions(merge: true)),
  );

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw AppError.from(error);
    }
  }
}
