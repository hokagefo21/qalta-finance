import 'package:finance_tracker/utils/money_format.dart';
import 'package:finance_tracker/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email', () {
    expect(Validators.email(' name@mail.kz '), isTrue);
    expect(Validators.email('name@mail'), isFalse);
    expect(Validators.email(''), isFalse);
  });

  test('сумма больше нуля', () {
    expect(Validators.amount('1500'), isTrue);
    expect(Validators.amount('0'), isFalse);
    expect(Validators.amount(''), isFalse);
  });

  test('остаток может быть нулевым и отрицательным', () {
    expect(Validators.balance('0'), isTrue);
    expect(Validators.balance('-200'), isTrue);
    expect(Validators.balance('2-0'), isFalse);
  });

  test('деньги показываются с пробелом и знаком тенге', () {
    expect(formatMoney(12400, 'ru'), '12\u00A0400\u00A0₸');
  });
}
