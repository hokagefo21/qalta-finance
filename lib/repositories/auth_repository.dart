import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/account.dart';
import '../models/app_user.dart';
import '../utils/app_error.dart';
import 'firestore_helpers.dart';

class AuthRepository {
  AuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Firebase сам хранит сессию: после перезапуска поток сразу отдаёт
  /// вошедшего пользователя, а после выхода отдаёт null.
  Stream<AppUser?> get userChanges => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : AppUser(uid: user.uid, email: user.email ?? ''),
  );

  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  Future<void> register(String email, String password) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _createStartData(credential.user!.uid, email.trim());
  });

  Future<void> signOut() => _guard(_auth.signOut);

  /// Новый пользователь получает профиль и два счёта, чтобы первую операцию
  /// можно было записать сразу.
  Future<void> _createStartData(String uid, String email) {
    final user = userDoc(_firestore, uid);
    final batch = _firestore.batch()
      ..set(user, {
        'email': email,
        'displayName': '',
        'monthlyLimit': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    final now = DateTime.now();
    final accounts = [
      Account(
        id: '01-card',
        name: 'Kaspi Gold',
        kind: AccountKind.card,
        balance: 0,
        balanceAt: now,
      ),
      Account(
        id: '02-cash',
        name: '',
        kind: AccountKind.cash,
        balance: 0,
        balanceAt: now,
      ),
    ];
    for (final account in accounts) {
      batch.set(user.collection('accounts').doc(account.id), {
        ...account.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    return commitWrite(batch.commit());
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      throw AppError.from(error);
    }
  }
}
