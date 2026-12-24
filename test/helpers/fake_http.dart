import 'dart:typed_data';

import 'package:dio/dio.dart';

/// 1 доллар = 500 ₸ = 0,8 евро = 100 рублей.
const ratesJson =
    '{"result":"success","base_code":"USD","time_last_update_unix":1798070551,'
    '"rates":{"USD":1,"KZT":500,"EUR":0.8,"RUB":100}}';

/// Dio без сети: отдаёт заданный ответ или ошибку соединения.
class FakeHttp implements HttpClientAdapter {
  FakeHttp(this.body, {this.status = 200, this.isOffline = false});

  String body;
  int status;
  bool isOffline;

  late final Dio dio = Dio()..httpClientAdapter = this;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (isOffline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'нет сети',
      );
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
