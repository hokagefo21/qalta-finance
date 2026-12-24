import '../models/exchange_rates.dart';
import '../services/rates_api.dart';
import '../utils/app_error.dart';

class RatesRepository {
  RatesRepository(this._api);

  static const currencies = ['USD', 'EUR', 'RUB'];

  final RatesApi _api;

  Future<ExchangeRates> load() async {
    try {
      final dto = await _api.latest();
      if (dto.result != 'success') throw const AppError(AppErrorType.server);
      final kzt = dto.rates['KZT'];
      return ExchangeRates(
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          dto.timeLastUpdateUnix * 1000,
        ),
        // Сервис считает от доллара, поэтому к тенге приходим через деление.
        tenge: {
          if (kzt != null)
            for (final code in currencies)
              if (dto.rates[code] case final rate? when rate > 0)
                code: kzt / rate,
        },
      );
    } catch (error) {
      throw AppError.from(error);
    }
  }
}
