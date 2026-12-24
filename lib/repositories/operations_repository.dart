import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/account.dart';
import '../models/operation.dart';
import '../utils/app_error.dart';
import 'firestore_helpers.dart';

/// Операции пользователя. Операция и остатки счетов меняются одним пакетом
/// (WriteBatch): либо запишется всё, либо ничего, и остаток не разойдётся
/// с историей.
class OperationsRepository {
  OperationsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _operations(String uid) =>
      userDoc(_firestore, uid).collection('operations');

  Stream<List<Operation>> watchMonth(String uid, DateTime month) {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return withAppErrors(
      _operations(uid)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .orderBy('date', descending: true)
          .snapshots()
          .map(
            (snapshot) => [
              for (final doc in snapshot.docs)
                Operation.fromMap(doc.id, doc.data()),
            ],
          ),
    );
  }

  /// Операции с [start] до [end], не включая [end]. Читаются один раз.
  Future<List<Operation>> between(
    String uid,
    DateTime start,
    DateTime end,
  ) async {
    try {
      final snapshot = await _operations(uid)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .get();
      return [
        for (final doc in snapshot.docs) Operation.fromMap(doc.id, doc.data()),
      ];
    } catch (error) {
      throw AppError.from(error);
    }
  }

  /// Сохраняет много операций сразу. В одном пакете Firestore допускается
  /// до 500 записей, поэтому список делится на части.
  Future<void> addAll(
    String uid,
    List<Operation> operations,
    List<Account> accounts,
  ) async {
    const size = 400;
    for (var start = 0; start < operations.length; start += size) {
      final batch = _firestore.batch();
      final changes = <String, int>{};
      for (final operation in operations.skip(start).take(size)) {
        batch.set(_operations(uid).doc(), {
          ...operation.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        operation.balanceChanges(accounts).forEach((accountId, change) {
          changes[accountId] = (changes[accountId] ?? 0) + change;
        });
      }
      _changeBalances(batch, uid, changes);
      await commitWrite(batch.commit());
    }
  }

  /// Создаёт операцию. Если id уже есть (возврат удалённой), использует его.
  Future<void> add(String uid, Operation operation, List<Account> accounts) {
    final id = operation.id.isEmpty ? null : operation.id;
    final batch = _firestore.batch()
      ..set(_operations(uid).doc(id), {
        ...operation.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    _changeBalances(batch, uid, operation.balanceChanges(accounts));
    return commitWrite(batch.commit());
  }

  /// [before] нужен, чтобы отменить влияние прежней версии на остатки.
  Future<void> update(
    String uid,
    Operation before,
    Operation after,
    List<Account> accounts,
  ) {
    final batch = _firestore.batch()
      ..update(_operations(uid).doc(before.id), {
        ...after.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    final changes = after.balanceChanges(accounts);
    before.balanceChanges(accounts).forEach((accountId, change) {
      changes[accountId] = (changes[accountId] ?? 0) - change;
    });
    _changeBalances(batch, uid, changes);
    return commitWrite(batch.commit());
  }

  Future<void> delete(String uid, Operation operation, List<Account> accounts) {
    final batch = _firestore.batch()
      ..delete(_operations(uid).doc(operation.id));
    _changeBalances(batch, uid, {
      for (final entry in operation.balanceChanges(accounts).entries)
        entry.key: -entry.value,
    });
    return commitWrite(batch.commit());
  }

  /// FieldValue.increment складывает на сервере, поэтому записи с двух
  /// телефонов не затирают друг друга.
  void _changeBalances(WriteBatch batch, String uid, Map<String, int> changes) {
    changes.forEach((accountId, change) {
      if (change == 0) return;
      batch.update(
        userDoc(_firestore, uid).collection('accounts').doc(accountId),
        {
          'balance': FieldValue.increment(change),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
    });
  }
}
