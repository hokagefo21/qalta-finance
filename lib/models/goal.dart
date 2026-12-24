import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:equatable/equatable.dart';

/// Финансовая цель: на что и сколько копим.
class Goal extends Equatable {
  const Goal({
    required this.id,
    required this.title,
    required this.target,
    required this.saved,
    this.deadline,
  });

  factory Goal.fromMap(String id, Map<String, dynamic> map) => Goal(
    id: id,
    title: map['title'] as String? ?? '',
    target: (map['targetAmount'] as num).toInt(),
    saved: (map['savedAmount'] as num?)?.toInt() ?? 0,
    deadline: (map['deadline'] as Timestamp?)?.toDate(),
  );

  /// Пустая строка, пока цель не сохранена.
  final String id;
  final String title;
  final int target;
  final int saved;
  final DateTime? deadline;

  bool get isReached => saved >= target;

  /// Доля от 0 до 1 для шкалы.
  double get progress => (saved / target).clamp(0, 1).toDouble();

  Map<String, dynamic> toMap() => {
    'title': title,
    'targetAmount': target,
    'savedAmount': saved,
    'deadline': deadline == null ? null : Timestamp.fromDate(deadline!),
  };

  @override
  List<Object?> get props => [id, title, target, saved, deadline];
}
