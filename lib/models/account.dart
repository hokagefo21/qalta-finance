import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:equatable/equatable.dart';

enum AccountKind { card, cash, deposit }

/// Счёт: карта банка, наличные или депозит.
class Account extends Equatable {
  const Account({
    required this.id,
    required this.name,
    required this.kind,
    required this.balance,
    required this.balanceAt,
  });

  factory Account.fromMap(String id, Map<String, dynamic> map) => Account(
    id: id,
    name: map['name'] as String? ?? '',
    kind: AccountKind.values.asNameMap()[map['kind']] ?? AccountKind.card,
    balance: (map['balance'] as num?)?.toInt() ?? 0,
    balanceAt: (map['balanceAt'] as Timestamp).toDate(),
  );

  final String id;

  /// Может быть пустым: тогда показывается переведённое название вида счёта.
  final String name;
  final AccountKind kind;

  /// Остаток в целых тенге. Бывает отрицательным.
  final int balance;

  /// Когда пользователь указал остаток. Более ранние операции в нём учтены.
  final DateTime balanceAt;

  Map<String, dynamic> toMap() => {
    'name': name,
    'kind': kind.name,
    'balance': balance,
    'balanceAt': Timestamp.fromDate(balanceAt),
  };

  @override
  List<Object?> get props => [id, name, kind, balance, balanceAt];
}
