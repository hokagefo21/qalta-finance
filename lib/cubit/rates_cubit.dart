import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/exchange_rates.dart';
import '../repositories/rates_repository.dart';
import '../utils/app_error.dart';
import 'data_status.dart';

class RatesState extends Equatable {
  const RatesState({this.status = DataStatus.loading, this.rates, this.error});

  final DataStatus status;
  final ExchangeRates? rates;
  final AppErrorType? error;

  @override
  List<Object?> get props => [status, rates, error];
}

/// Курсы валют. Свои состояния: сбой сервиса не мешает остальному экрану.
class RatesCubit extends Cubit<RatesState> {
  RatesCubit(this._repository) : super(const RatesState()) {
    load();
  }

  final RatesRepository _repository;

  Future<void> load() async {
    emit(const RatesState());
    RatesState result;
    try {
      result = RatesState(
        status: DataStatus.success,
        rates: await _repository.load(),
      );
    } on AppError catch (error) {
      result = RatesState(status: DataStatus.failure, error: error.type);
    }
    if (!isClosed) emit(result);
  }
}
