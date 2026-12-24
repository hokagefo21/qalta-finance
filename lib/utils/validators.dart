/// Проверки ввода. Возвращают true, если значение подходит.
/// Текст ошибки выбирает экран, поэтому здесь нет переводов.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool email(String value) => _email.hasMatch(value.trim());

  /// 6 символов: минимум, который по умолчанию требует Firebase.
  static bool password(String value) => value.length >= 6;

  static bool amount(String value) => (int.tryParse(value) ?? 0) > 0;

  static bool balance(String value) => int.tryParse(value) != null;
}
