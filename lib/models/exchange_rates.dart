import 'package:equatable/equatable.dart';

/// Курсы валют к тенге: код валюты -> сколько тенге стоит одна единица.
class ExchangeRates extends Equatable {
  const ExchangeRates({required this.tenge, required this.updatedAt});

  final Map<String, double> tenge;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [tenge, updatedAt];
}
