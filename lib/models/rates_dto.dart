import 'package:json_annotation/json_annotation.dart';

part 'rates_dto.g.dart';

/// Ответ open.er-api.com. Разбор JSON создаёт build_runner.
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class RatesDto {
  const RatesDto({
    required this.result,
    this.timeLastUpdateUnix = 0,
    this.rates = const {},
  });

  factory RatesDto.fromJson(Map<String, dynamic> json) =>
      _$RatesDtoFromJson(json);

  /// «success» или «error». При ошибке код HTTP всё равно бывает 200.
  final String result;
  final int timeLastUpdateUnix;

  /// Сколько единиц каждой валюты дают за один доллар.
  final Map<String, double> rates;
}
