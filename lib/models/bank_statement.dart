import 'package:equatable/equatable.dart';

/// Что означает строка выписки.
enum StatementRowKind {
  expense,
  income,

  /// Перевод на свой другой счёт: это не расход.
  ownTransfer,

  /// Снятие наличных: деньги остаются у пользователя.
  cashOut,
}

/// Одна операция из выписки банка.
class StatementRow extends Equatable {
  const StatementRow({
    required this.date,
    required this.amount,
    required this.kind,
    required this.details,
  });

  final DateTime date;

  /// Целые тенге, больше нуля: тиыны округляются.
  final int amount;
  final StatementRowKind kind;

  /// Магазин или получатель, как в выписке.
  final String details;

  @override
  List<Object?> get props => [date, amount, kind, details];
}

/// Разобранная выписка.
class BankStatement extends Equatable {
  const BankStatement({required this.rows, this.closing});

  final List<StatementRow> rows;

  /// Остаток на последний день выписки, если он в ней указан.
  final ({DateTime date, int balance})? closing;

  @override
  List<Object?> get props => [rows, closing];
}
