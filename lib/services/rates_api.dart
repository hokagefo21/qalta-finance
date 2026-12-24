import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/rates_dto.dart';

part 'rates_api.g.dart';

/// Описание запроса. Код, который отправляет его через Dio, создаёт Retrofit.
/// Условия сервиса: https://www.exchangerate-api.com/docs/free
@RestApi(baseUrl: 'https://open.er-api.com/v6/')
abstract class RatesApi {
  factory RatesApi(Dio dio) = _RatesApi;

  @GET('latest/USD')
  Future<RatesDto> latest();
}
