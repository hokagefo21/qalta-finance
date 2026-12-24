import 'package:equatable/equatable.dart';

/// Данные профиля, которые пользователь может менять.
class UserProfile extends Equatable {
  const UserProfile({this.name = '', this.monthlyLimit = 0});

  factory UserProfile.fromMap(Map<String, dynamic>? map) => UserProfile(
    name: map?['displayName'] as String? ?? '',
    monthlyLimit: (map?['monthlyLimit'] as num?)?.toInt() ?? 0,
  );

  final String name;

  /// Лимит трат на месяц в тенге. 0 означает, что лимита нет.
  final int monthlyLimit;

  Map<String, dynamic> toMap() => {
    'displayName': name,
    'monthlyLimit': monthlyLimit,
  };

  @override
  List<Object?> get props => [name, monthlyLimit];
}
