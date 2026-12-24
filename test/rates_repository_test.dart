import 'package:finance_tracker/repositories/rates_repository.dart';
import 'package:finance_tracker/services/rates_api.dart';
import 'package:finance_tracker/utils/app_error.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_http.dart';

void main() {
  RatesRepository repository(FakeHttp http) =>
      RatesRepository(RatesApi(http.dio));

  Matcher throwsType(AppErrorType type) =>
      throwsA(isA<AppError>().having((e) => e.type, 'type', type));

  test('курсы пересчитываются к тенге', () async {
    final rates = await repository(FakeHttp(ratesJson)).load();
    expect(rates.tenge, {'USD': 500, 'EUR': 625, 'RUB': 5});
  });

  test('ответ без курсов даёт пустой список', () async {
    final rates = await repository(FakeHttp('{"result":"success"}')).load();
    expect(rates.tenge, isEmpty);
  });

  test('ошибка в теле ответа с кодом 200 распознаётся', () {
    final load = repository(FakeHttp('{"result":"error"}')).load();
    expect(load, throwsType(AppErrorType.server));
  });

  test('сбой сервиса и отсутствие сети различаются', () {
    expect(
      repository(FakeHttp('{}', status: 500)).load(),
      throwsType(AppErrorType.server),
    );
    expect(
      repository(FakeHttp('', isOffline: true)).load(),
      throwsType(AppErrorType.network),
    );
  });
}
