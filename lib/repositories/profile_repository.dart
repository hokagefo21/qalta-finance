import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import 'firestore_helpers.dart';

class ProfileRepository {
  ProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Stream<UserProfile> watch(String uid) => withAppErrors(
    userDoc(
      _firestore,
      uid,
    ).snapshots().map((snapshot) => UserProfile.fromMap(snapshot.data())),
  );

  /// merge сохраняет остальные поля документа: email и дату регистрации.
  Future<void> save(String uid, UserProfile profile) => commitWrite(
    userDoc(_firestore, uid).set({
      ...profile.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)),
  );
}
