// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rates_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatesDto _$RatesDtoFromJson(Map<String, dynamic> json) => RatesDto(
  result: json['result'] as String,
  timeLastUpdateUnix: (json['time_last_update_unix'] as num?)?.toInt() ?? 0,
  rates:
      (json['rates'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ) ??
      const {},
);
