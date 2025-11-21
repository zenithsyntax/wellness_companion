import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

@freezed
abstract class UserEntity with _$UserEntity {
  const factory UserEntity({
    int? id,
    required String name,
    required DateTime dateOfBirth,
    required String gender,
    required double height,
    required double weight,
    required String primaryRole,
    DateTime? createdAt,
  }) = _UserEntity;

  const UserEntity._();

  int get age {
    final today = DateTime.now();
    int age = today.year - dateOfBirth.year;
    if (today.month < dateOfBirth.month ||
        (today.month == dateOfBirth.month && today.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }
}