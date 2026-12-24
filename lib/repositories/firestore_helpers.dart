import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_error.dart';

/// Без интернета Firestore сразу сохраняет запись на телефоне, но Future
/// завершается только после ответа сервера. Поэтому ждём ответ недолго:
/// если его нет, считаем запись сохранённой, Firestore отправит её сам.
Future<void> commitWrite(
  Future<void> write, {
  Duration wait = const Duration(seconds: 4),
}) async {
  try {
    await write.timeout(wait, onTimeout: () {});
  } catch (error) {
    throw AppError.from(error);
  }
}

/// Поток, в котором ошибки Firebase заменены на [AppError].
Stream<T> withAppErrors<T>(Stream<T> source) =>
    source.handleError((Object error) => throw AppError.from(error));

/// Ссылка на документ пользователя, внутри которого лежат все его данные.
DocumentReference<Map<String, dynamic>> userDoc(
  FirebaseFirestore firestore,
  String uid,
) => firestore.collection('users').doc(uid);
