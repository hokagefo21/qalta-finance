import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/goal.dart';
import 'firestore_helpers.dart';

class GoalsRepository {
  GoalsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _goals(String uid) =>
      userDoc(_firestore, uid).collection('goals');

  Stream<List<Goal>> watch(String uid) => withAppErrors(
    _goals(uid).snapshots().map(
      (snapshot) =>
          [for (final doc in snapshot.docs) Goal.fromMap(doc.id, doc.data())]
            ..sort((a, b) => a.title.compareTo(b.title)),
    ),
  );

  Future<void> add(String uid, Goal goal) => commitWrite(
    _goals(uid).doc().set({
      ...goal.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> update(String uid, Goal goal) => commitWrite(
    _goals(uid)
        .doc(goal.id)
        .update({...goal.toMap(), 'updatedAt': FieldValue.serverTimestamp()}),
  );

  Future<void> topUp(String uid, Goal goal, int amount) => commitWrite(
    _goals(uid).doc(goal.id).update({
      'savedAmount': FieldValue.increment(amount),
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> delete(String uid, Goal goal) =>
      commitWrite(_goals(uid).doc(goal.id).delete());
}
