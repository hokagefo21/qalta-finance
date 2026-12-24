import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/account.dart';
import 'firestore_helpers.dart';

class AccountsRepository {
  AccountsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _accounts(String uid) =>
      userDoc(_firestore, uid).collection('accounts');

  Stream<List<Account>> watch(String uid) => withAppErrors(
    _accounts(uid).snapshots().map((snapshot) {
      final accounts = [
        for (final doc in snapshot.docs) Account.fromMap(doc.id, doc.data()),
      ];
      // Сортируем здесь: у только что созданного счёта без интернета ещё нет
      // серверного времени createdAt.
      return accounts..sort((a, b) => a.id.compareTo(b.id));
    }),
  );

  Future<void> add(String uid, Account account) => commitWrite(
    // Не add(): он возвращает ссылку на документ, а нам нужен Future<void>.
    _accounts(uid).doc().set({
      ...account.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> update(String uid, Account account) => commitWrite(
    _accounts(uid).doc(account.id).update({
      ...account.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );
}
